/// عميل `/api/mobile/v1` الواحد (§100) — كل HTTP يمر من هنا، لا نداء في widget.
///
/// يضمن بنيوياً:
///  • ترويسات العقد (§30): Authorization، منصة/إصدار/بناء/تنصيب، سياق
///    الشركة/العميل، X-Request-Id، Idempotency-Key، If-Match.
///  • غلاف `{data|error, code, details, request_id}` وأخطاء مكتوبة تفرّع على
///    `code` (§31) — الرسالة العربية للعرض فقط.
///  • 401 انتهاء وصول ⇒ تدوير واحد متسلسل عبر [SessionManager] ثم إعادة
///    المحاولة مرة؛ `SESSION_REVOKED` ينهي الجلسة فوراً (§38).
///  • إعادة محاولة محدودة بجذر أُسي وارتعاش للعابر الآمن فقط (§59): GET أو
///    طلب يحمل Idempotency-Key؛ ولا إعادة أبداً لفشل تحقق/منع/تعارض.
///  • ETag/If-None-Match مع 304 (§44).
///  • لا رمز في رابط، ولا سر في سجل (عبر RedactingLogger).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../auth/installation_id.dart';
import '../auth/session_manager.dart';
import '../config/app_env.dart';
import '../errors/api_exception.dart';
import '../security/redacting_logger.dart';
import '../telemetry/app_info.dart';
import 'api_envelope.dart';
import 'view_context.dart';

enum AuthMode {
  /// نقطة عامة (login/refresh/app-config/health) — لا Authorization.
  none,

  /// نقطة مصادقة — Bearer إلزامي مع تدوير عند الانتهاء.
  required,
}

class ApiRequest {
  ApiRequest(
    this.method,
    this.path, {
    this.query = const {},
    this.jsonBody,
    this.bodyBytes,
    this.contentType,
    this.auth = AuthMode.required,
    this.idempotencyKey,
    this.ifMatchVersion,
    this.ifNoneMatch,
    this.headers = const {},
    this.timeout = const Duration(seconds: 30),
    bool? retriable,
  }) : retriable = retriable ?? (method == 'GET' || idempotencyKey != null);

  final String method;

  /// نسبي على `/api/mobile/v1` (بلا شرطة أولى).
  final String path;
  final Map<String, String> query;
  final Map<String, dynamic>? jsonBody;

  /// جسم خام (رفع قطعة ملف).
  final List<int>? bodyBytes;
  final String? contentType;
  final AuthMode auth;

  /// المفتاح **ثابت للعملية المنطقية الواحدة** عبر كل إعادة محاولة (§58) —
  /// ينشئه المستدعي لكل فعل مستخدم جديد.
  final String? idempotencyKey;

  /// نسخة القفل التفاؤلي — تُبث `If-Match: "<n>"` (§57).
  final int? ifMatchVersion;
  final String? ifNoneMatch;
  final Map<String, String> headers;
  final Duration timeout;
  final bool retriable;
}

class ApiRawResponse {
  const ApiRawResponse({
    required this.status,
    required this.headers,
    this.json,
    this.bodyBytes,
  });

  final int status;
  final Map<String, String> headers;
  final Object? json;
  final List<int>? bodyBytes;

  bool get notModified => status == 304;
  String? get etag => headers['etag'];
  String? get requestId => headers['x-request-id'];

  Map<String, dynamic> get dataMap {
    final j = json;
    if (j is! Map) return const {};
    if (j['data'] is Map) return (j['data'] as Map).cast<String, dynamic>();
    // نقاط ترد بلا غلاف `data` خلاف المواصفة: `tracking/*` و`identity/resolve`.
    return j.containsKey('data') ? const {} : j.cast<String, dynamic>();
  }

  List<dynamic> get dataList {
    final j = json;
    if (j is Map && j['data'] is List) return j['data'] as List;
    return const [];
  }

  Map<String, dynamic> get envelope =>
      json is Map ? (json as Map).cast<String, dynamic>() : const {};
}

/// حدث بث وسيط: اسمه وحمولته.
typedef ApiEventSink = void Function(String event, Map<String, dynamic> data);

/// رمز المحاولة: يُجدَّد إن قارب انتهاءه، أو يُدوَّر لأنه رُفض، أو الحالي كما هو.
enum _Bearer { fresh, renewed, current }

typedef _View = ({String? company, String? client});

class ApiClient {
  ApiClient({
    required this.env,
    required http.Client httpClient,
    required this.session,
    required this.viewContext,
    required this.installation,
    AppInfo? clientInfo,
    RedactingLogger? log,
    Random? random,
    this.sleep = _defaultSleep,
  }) : _transport = httpClient,
       _appInfo = clientInfo,
       _log = log ?? RedactingLogger(),
       _random = random ?? Random();

  final AppEnv env;
  final http.Client _transport;
  final SessionManager session;
  final ViewContext viewContext;
  final InstallationId installation;
  AppInfo? _appInfo;
  final RedactingLogger _log;
  final Random _random;

  /// قابل للحقن في الاختبار (لا انتظار حقيقياً).
  final Future<void> Function(Duration) sleep;

  static Future<void> _defaultSleep(Duration d) => Future.delayed(d);

  static const _maxAttempts = 3;

  set appInfo(AppInfo info) => _appInfo = info;
  AppInfo? get appInfo => _appInfo;

  Uri _uri(ApiRequest r) {
    final base = env.mobileApiBase;
    return base.replace(
      path: '${base.path}/${r.path.replaceAll(RegExp(r'^/+'), '')}',
      queryParameters: r.query.isEmpty ? null : r.query,
    );
  }

  Future<Map<String, String>> _headers(
    ApiRequest r, {
    required _Bearer bearer,
    required _View view,
  }) async {
    final h = <String, String>{
      'Accept': 'application/json',
      'X-Request-Id': const Uuid().v4(),
      'X-Lynomia-Installation-Id': await installation.ensure(),
      ...r.headers,
    };
    final info = _appInfo;
    if (info != null) {
      h['X-Lynomia-App-Platform'] = info.platform;
      h['X-Lynomia-App-Version'] = info.version;
      h['X-Lynomia-App-Build'] = info.build;
    }
    if (view.company case final id?) h['X-Lynomia-Company'] = id;
    if (view.client case final id?) h['X-Lynomia-Client'] = id;
    if (r.idempotencyKey != null) h['Idempotency-Key'] = r.idempotencyKey!;
    if (r.ifMatchVersion != null) h['If-Match'] = '"${r.ifMatchVersion}"';
    if (r.ifNoneMatch != null) h['If-None-Match'] = r.ifNoneMatch!;
    if (r.jsonBody != null) h['Content-Type'] = 'application/json';
    if (r.contentType != null) h['Content-Type'] = r.contentType!;
    if (r.auth == AuthMode.required) {
      // متسلسل — الكل ينتظر التدوير نفسه (§36)
      if (bearer == _Bearer.renewed) await session.refreshNow();
      final token = bearer == _Bearer.fresh
          ? await session.freshAccessToken()
          : session.accessToken;
      if (token == null) {
        throw ApiException(
          code: ApiErrorCode.unauthenticated,
          httpStatus: 401,
          message: 'لا جلسة',
        );
      }
      h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  /// الإرسال الكامل: محاولات محدودة + تدوير عند 401 + أخطاء مكتوبة.
  ///
  /// مع [onEvent] يُقرأ الرد بثاً (SSE): كل حدث وسيط يُسلَّم فور وصوله، و`done`
  /// أو `error` يعود رداً عادياً — المصادقة والأخطاء بمسار واحد للنوعين.
  /// والمهلة حينها لانقطاع البث لا لطوله.
  Future<ApiRawResponse> send(ApiRequest r, {ApiEventSink? onEvent}) async {
    // الطلب لجلسته: لا يحمل رمز من دخل بعد صاحبها، ولا يصله رده.
    final epoch = session.epoch;
    // وللشركة التي بدأ فيها، ولو بُدّلت قبل أن يُعاد.
    final view = (company: viewContext.companyId, client: viewContext.clientId);
    bool orphan() => r.auth == AuthMode.required && session.epoch != epoch;
    var renewed = false, bearer = _Bearer.fresh;
    var attempt = 0;
    final writes = r.method != 'GET', key = r.idempotencyKey;
    // كتابة قد تكون نُفذت ولم يعد ردها، ولو في ضغطة سبقت بالمفتاح نفسه.
    var lost = key != null && _lost.contains(key);
    String? usedIn, lostIn; // جلستها: مفتاحها لا يعرفه الخادم في غيرها
    void lose() {
      if (!writes) return;
      lost = true;
      lostIn ??= usedIn;
      if (key != null) _lost.add(key);
    }

    while (true) {
      attempt++;
      final http.Response resp;
      String? used; // رمز المحاولة، و`null` ما لم تخرج
      var over = false;
      final stop = Completer<void>();
      try {
        final run = _execute(
          r,
          bearer: bearer,
          view: view,
          stop: stop.future,
          leave: (token) {
            if (orphan()) throw ApiException.sessionGone();
            if (over) throw TimeoutException('انقضت مهلة المحاولة');
            // دُوّر الرمز بعدها فلن يعرفها الخادم: إعادتها تنفيذ ثان.
            if (lostIn != null && lostIn != session.sessionId) {
              throw NetworkException('ضاع الرد ودُوّر الرمز');
            }
            used = token ?? '';
            usedIn = session.sessionId;
          },
          onEvent: onEvent == null
              ? null
              : (event, data) => orphan() ? null : onEvent(event, data),
        );
        resp = await (onEvent == null ? run.timeout(r.timeout) : run);
      } on NetworkException catch (e) {
        // من التدوير لا من الطلب: ما يُقال عن مصيره ما عُرف عنه هو.
        throw NetworkException(e.message, cause: e, maybeDone: lost);
      } on ApiException catch (e) {
        // ورفض التدوير كذلك: لا يقول شيئاً عن كتابة ضاع ردها قبله.
        throw lost ? e.afterLost() : e;
      } on TimeoutException catch (e) {
        over = true;
        // يُقطع اتصالها: لا تصل نسختها المتأخرة بعد إعادتها.
        stop.complete();
        if (orphan()) throw ApiException.sessionGone();
        if (used != null) lose();
        if (r.retriable && attempt < _maxAttempts) {
          await _backoff(attempt);
          continue;
        }
        throw NetworkException('مهلة الطلب', cause: e, maybeDone: lost);
      } on http.ClientException catch (e) {
        if (orphan()) throw ApiException.sessionGone();
        if (_left(e)) lose();
        if (r.retriable && attempt < _maxAttempts) {
          await _backoff(attempt);
          continue;
        }
        throw NetworkException('تعذر الاتصال', cause: e, maybeDone: lost);
      }

      if (orphan()) throw ApiException.sessionGone();
      if (resp.statusCode == 304) {
        return ApiRawResponse(status: 304, headers: resp.headers);
      }
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final json = _decode(resp);
        _lost.remove(key);
        // غلاف خطأ على 2xx (مثل APPROVAL_REQUIRED على 202: «صُفَّ طلبك») —
        // يُرمى مكتوباً كي يتفرع المستدعي على `code` لا على شكل الحمولة (§31).
        // والرد المحفوظ بعد تغير الحساب يحمل `code` بلا `error`: لم يُنفذ كذلك.
        if (json is Map &&
            json.containsKey('code') &&
            (json.containsKey('error') ||
                ApiErrorCode.parse('${json['code']}') ==
                    ApiErrorCode.approvalRequired)) {
          throw _asException(resp);
        }
        return ApiRawResponse(
          status: resp.statusCode,
          headers: resp.headers,
          json: json,
          bodyBytes: resp.bodyBytes,
        );
      }

      final error = _asException(resp, maybeDone: lost);
      if (error.code == ApiErrorCode.validationFailed) _lost.remove(key);

      if (r.auth == AuthMode.required &&
          (error.code == ApiErrorCode.unauthenticated ||
              error.code == ApiErrorCode.sessionRevoked)) {
        // التدوير يُبطل الرمز السابق فوراً: طلب خرج به قبله يُعاد بالجديد، ولا
        // يُنهي الجلسة ولا يدوّرها ثانية.
        await session.settled;
        if (used != 'Bearer ${session.accessToken}') {
          bearer = _Bearer.current;
          continue;
        }
      }
      // انتهاء وصول على نقطة مصادقة ⇒ تدوير واحد ثم إعادة المرة الوحيدة.
      if (error.code == ApiErrorCode.unauthenticated &&
          r.auth == AuthMode.required &&
          !renewed) {
        renewed = true;
        bearer = _Bearer.renewed;
        continue;
      }
      if (error.code == ApiErrorCode.sessionRevoked) {
        await session.end(SessionEndReason.revoked); // §38 — فورية
        throw error;
      }
      if (error.code == ApiErrorCode.rateLimited &&
          r.retriable &&
          attempt < _maxAttempts) {
        final retryAfter =
            int.tryParse(resp.headers['retry-after'] ?? '') ?? (attempt * 2);
        await sleep(Duration(seconds: retryAfter.clamp(1, 30)));
        continue;
      }
      if (resp.statusCode >= 500 &&
          error.code != ApiErrorCode.maintenance &&
          error.code != ApiErrorCode.lockdown &&
          r.retriable &&
          attempt < _maxAttempts) {
        lose();
        await _backoff(attempt);
        continue;
      }
      throw error;
    }
  }

  Future<http.Response> _execute(
    ApiRequest r, {
    required _Bearer bearer,
    required _View view,
    required Future<void> stop,
    required void Function(String? token) leave,
    ApiEventSink? onEvent,
  }) async {
    final headers = await _headers(r, bearer: bearer, view: view);
    leave(headers['Authorization']);
    final uri = _uri(r);
    _log.info('${r.method} ${uri.path}');
    final req = http.AbortableRequest(r.method, uri, abortTrigger: stop)
      ..headers.addAll(headers);
    if (r.jsonBody != null) req.body = jsonEncode(r.jsonBody);
    if (r.bodyBytes != null) req.bodyBytes = r.bodyBytes!;
    if (onEvent == null) {
      return http.Response.fromStream(await _transport.send(req));
    }
    final live = await _transport.send(req).timeout(r.timeout);
    final type = live.headers['content-type'] ?? '';
    // رفض قبل فتح البث (تحقق/صلاحية/خنق) يعود JSON عادياً.
    if (live.statusCode != 200 || !type.startsWith('text/event-stream')) {
      return http.Response.fromStream(live).timeout(r.timeout);
    }
    return _readEvents(live, r.timeout, onEvent);
  }

  /// يقرأ `event:`/`data:` حتى الحدث الختامي. بث انقطع قبله خطأ شبكة، لا نجاح ناقص.
  Future<http.Response> _readEvents(
    http.StreamedResponse live,
    Duration idle,
    ApiEventSink onEvent,
  ) async {
    http.Response end(Map<String, dynamic> body) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      200,
      headers: {...live.headers, 'content-type': 'application/json'},
    );
    final result = Completer<http.Response>();
    var event = 'message';
    final data = <String>[];

    void dispatch() {
      final Object? json = jsonDecode(data.join('\n'));
      final body = json is Map
          ? json.cast<String, dynamic>()
          : const <String, dynamic>{};
      switch (event) {
        case 'done':
          result.complete(end(body));
        case 'error':
          result.complete(
            end({...body, 'error': body['text'], 'code': body['code']}),
          );
        default:
          onEvent(event, body);
      }
    }

    final sub = live.stream
        .timeout(idle)
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(null);
    sub
      ..onData((line) {
        if (result.isCompleted) return;
        if (line.startsWith('event:')) {
          event = line.substring(6).trim();
        } else if (line.startsWith('data:')) {
          data.add(line.substring(5).trimLeft());
        } else if (line.isEmpty) {
          try {
            if (data.isNotEmpty) dispatch();
          } on FormatException {
            result.completeError(http.ClientException('حدث بث غير مقروء'));
          }
          event = 'message';
          data.clear();
        }
      })
      ..onError((Object e, StackTrace s) {
        if (!result.isCompleted) result.completeError(e, s);
      })
      ..onDone(() {
        if (!result.isCompleted) {
          result.completeError(http.ClientException('انقطع البث قبل اكتماله'));
        }
      });
    return result.future.whenComplete(() => unawaited(sub.cancel()));
  }

  Object? _decode(http.Response resp) {
    final type = resp.headers['content-type'] ?? '';
    if (!type.contains('json')) return null;
    if (resp.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(resp.bodyBytes));
    } on FormatException {
      return null;
    }
  }

  /// خرج الطلب من الجهاز؟ ما لم يُفتح اتصاله لم يصل يقيناً.
  static bool _left(http.ClientException e) =>
      !RegExp('^(Failed host lookup|Connection failed|Connection refused)')
          .hasMatch(e.message);

  ApiException _asException(http.Response resp, {bool maybeDone = false}) {
    final body = _decode(resp);
    final map = body is Map
        ? body.cast<String, dynamic>()
        : const <String, dynamic>{};
    // بعض النقاط تضع رمزاً آلياً في `error` (`no_employee_profile`) ونصها في
    // `message`: الرمز للتفريع ولا يُعرض.
    final error = map['error']?.toString();
    final isToken =
        error != null && RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(error);
    final rawCode =
        (map['code'] ??
                resp.headers['x-error-code'] ??
                (isToken ? error : null))
            ?.toString();
    final code = ApiErrorCode.parse(rawCode);
    // رفض الحقول لا يقع إلا على ما لم يُنفذ، ولو سبقته محاولة ضاع ردها.
    final open = maybeDone && code != ApiErrorCode.validationFailed;
    return ApiException(
      code: code,
      maybeDone: open,
      rawCode: rawCode,
      httpStatus: resp.statusCode,
      message: (isToken ? null : error) ?? map['message']?.toString() ?? '',
      details: map['details'] is Map
          ? (map['details'] as Map).cast<String, dynamic>()
          : const {},
      requestId: (map['request_id'] ?? resp.headers['x-request-id'])
          ?.toString(),
    );
  }

  Future<void> _backoff(int attempt) => sleep(
    Duration(milliseconds: (1 << attempt) * 250 + _random.nextInt(250)),
  ); // أُسي + ارتعاش

  // ── مختصرات مريحة ────────────────────────────────────────────────────────

  /// GET يعيد كائن `data`.
  Future<Map<String, dynamic>> getData(
    String path, {
    Map<String, String> query = const {},
    AuthMode auth = AuthMode.required,
  }) async =>
      (await send(ApiRequest('GET', path, query: query, auth: auth))).dataMap;

  /// كتابات انقطعت قبل ردها: قد تكون نُفذت، فإعادتها نفسها تحمل مفتاحها نفسه.
  final Map<String, ({String key, DateTime at})> _unsettled = {};
  static const _unsettledFor = Duration(minutes: 15);

  /// مفاتيحها: رد لا يقول مصير الأولى (خنق مثلاً) لا يجعلها كأن لم تكن.
  final Set<String> _lost = {};

  /// كتابة بمفتاح idempotency يخص **الفعل** لا المحاولة (§58): ضغط الزر ثانية
  /// بعد مهلة لا يدفع مرتين ولا يرسل الرسالة مرتين. ومتى عُرف المصير سقط المفتاح.
  ///
  /// [oneByOne] لما له كلفة: ما دام مصير كتابة مجهولاً تحمل كل كتابة إلى [path]
  /// مفتاحها ولو تغير محتواها، فإن كانت قد نُفذت رُدت الثانية ولم تُدفع مرتين.
  Future<Map<String, dynamic>> sendOnce(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
    bool oneByOne = false,
  }) async {
    if (idempotencyKey != null) {
      return sendData(method, path, body: body, idempotencyKey: idempotencyKey);
    }
    final now = DateTime.now();
    _unsettled.removeWhere((_, v) => now.difference(v.at) > _unsettledFor);
    final where = '${session.epoch} ${viewContext.cacheKey} $method $path ';
    final what = oneByOne ? '$where*' : '$where${jsonEncode(body)}';
    final key = _unsettled[what]?.key ?? const Uuid().v4();
    _unsettled[what] = (key: key, at: now);
    try {
      final data = await sendData(
        method,
        path,
        body: body,
        idempotencyKey: key,
      );
      _unsettled.remove(what);
      // حال كُتبت بعد التي ضاع ردها: العودة إليها فعل جديد لا إعادة، وإلا رُد
      // نجاح الأولى والسجل كما هو. ولا كذلك الدفع والرسالة.
      if (method != 'POST' || path.contains('/actions/')) {
        _unsettled.removeWhere((k, _) => k.startsWith(where));
      }
      return data;
    } on ApiException catch (e) {
      // والمفتاح المعاد بمحتوى آخر: الأولى وصلت وهذه رُدّت، فعُرف المصيران.
      if (e.settled || e.code == ApiErrorCode.idempotencyKeyReused) {
        _unsettled.remove(what);
      }
      rethrow;
    }
  }

  /// POST/PUT يعيد كائن `data`.
  Future<Map<String, dynamic>> sendData(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
    int? ifMatchVersion,
    AuthMode auth = AuthMode.required,
  }) async => (await send(
    ApiRequest(
      method,
      path,
      jsonBody: body,
      idempotencyKey: idempotencyKey,
      ifMatchVersion: ifMatchVersion,
      auth: auth,
    ),
  )).dataMap;

  /// ملف وحقوله في طلب واحد. المفتاح يملكه من اختار الملف: إعادة الإرسال بعد
  /// رد ضائع لا ترفعه مرتين.
  Future<Map<String, dynamic>> uploadFile(
    String path, {
    required String name,
    required List<int> bytes,
    String? idempotencyKey,
    String field = 'file',
    Map<String, String> fields = const {},
    Map<String, String> headers = const {},
  }) async {
    final form = http.MultipartRequest('POST', _uri(ApiRequest('POST', path)))
      ..fields.addAll(fields)
      ..files.add(http.MultipartFile.fromBytes(field, bytes, filename: name));
    final body = await form.finalize().toBytes();
    return (await send(
      ApiRequest(
        'POST',
        path,
        bodyBytes: body,
        contentType: form.headers['content-type'],
        headers: headers,
        idempotencyKey: idempotencyKey,
        timeout: const Duration(minutes: 5),
      ),
    )).dataMap;
  }

  /// قائمة مرقمة قياسية.
  Future<ListPage<T>> getList<T>(
    String path,
    T Function(Map<String, dynamic>) itemOf, {
    Map<String, String> query = const {},
  }) async {
    final resp = await send(ApiRequest('GET', path, query: query));
    return ListPage.fromJson(resp.envelope, itemOf);
  }
}
