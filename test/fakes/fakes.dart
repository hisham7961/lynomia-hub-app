/// أدوات الاختبار المشتركة (§103) — لا اختبار يلمس خدمة حقيقية:
/// ناقل HTTP مبرمج يسجل كل طلب، ومخزن آمن في الذاكرة، وبناء حاوية اختبار.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/push/messaging_adapter.dart';
import 'package:lynomia_hub_app/core/push/push_message.dart';
import 'package:lynomia_hub_app/core/push/push_registrar.dart';
import 'package:lynomia_hub_app/core/security/biometric_gate.dart';
import 'package:lynomia_hub_app/core/storage/secure_store.dart';
import 'package:lynomia_hub_app/core/telemetry/app_info.dart';
import 'package:lynomia_hub_app/features/files/file_source.dart';
import 'package:lynomia_hub_app/features/tracking/location_source.dart';

/// مخزن آمن في الذاكرة — بديل Keychain/Keystore للاختبار.
class InMemorySecureStore implements SecureStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<void> deleteAll(Iterable<String> keys) async =>
      keys.forEach(values.remove);
}

typedef ScriptHandler = http.Response Function(RecordedRequest req);

class RecordedRequest {
  RecordedRequest(this.method, this.url, this.headers, this.bodyBytes);

  final String method;
  final Uri url;
  final Map<String, String> headers;
  final List<int> bodyBytes;

  String get body => utf8.decode(bodyBytes);
  Map<String, dynamic> get jsonBody =>
      (jsonDecode(body) as Map).cast<String, dynamic>();

  /// أجزاء `multipart/form-data` باسم حقلها، كما يقرؤها الخادم.
  Map<String, List<int>> get formParts {
    final type = headers['Content-Type'] ?? headers['content-type'] ?? '';
    final edge = RegExp('boundary="?([^";]+)').firstMatch(type)?.group(1);
    if (!type.startsWith('multipart/form-data') || edge == null) {
      throw StateError('ليس multipart: $type');
    }
    return {
      for (final p in latin1.decode(bodyBytes).split('--$edge'))
        ?RegExp('name="([^"]+)"').firstMatch(p)?.group(1): latin1.encode(
          p.substring(max(0, p.indexOf('\r\n\r\n') + 4), max(0, p.length - 2)),
        ),
    };
  }

  /// المسار بعد `/api/mobile/v1/`.
  String get apiPath {
    const prefix = '/api/mobile/v1/';
    final p = url.path;
    return p.startsWith(prefix) ? p.substring(prefix.length) : p;
  }

  String get key => '$method $apiPath';
}

/// ناقل مبرمج: قواعد `'METHOD path'` (المسار بعد /api/mobile/v1/)، مع مسجل
/// طلبات كامل للتوكيد على الترويسات والأجسام.
class ScriptedHttpClient extends http.BaseClient {
  final Map<String, ScriptHandler> routes = {};
  final List<RecordedRequest> requests = [];
  ScriptHandler? fallback;

  /// أعطال شبكة مبرمجة: المفتاح يستهلك مرة ثم يمر الطلب.
  final Set<String> failOnce = {};

  /// ما قُطع اتصاله بعد خروجه.
  final List<String> aborted = [];

  /// ردود بث (SSE): الاختبار يملك التيار فيدفع أحداثه متى شاء.
  final Map<String, Stream<List<int>> Function()> streams = {};

  void on(String key, ScriptHandler handler) => routes[key] = handler;

  void onStream(String key, Stream<List<int>> Function() body) =>
      streams[key] = body;

  /// اختصار: رد نجاح ثابت بغلاف {data, request_id}.
  void onData(String key, Map<String, dynamic> data) =>
      on(key, (_) => okData(data));

  List<RecordedRequest> sent(String key) =>
      requests.where((r) => r.key == key).toList();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final bytes = await request.finalize().toBytes();
    final rec = RecordedRequest(
      // كما يوجهه الخادم.
      request.headers['X-HTTP-Method-Override'] ?? request.method,
      request.url,
      Map.of(request.headers),
      bytes,
    );
    requests.add(rec);
    if (request case http.Abortable(:final abortTrigger?)) {
      unawaited(abortTrigger.then((_) => aborted.add(rec.key)));
    }
    if (failOnce.remove(rec.key)) {
      throw http.ClientException('فشل شبكة مبرمج', request.url);
    }
    if (streams[rec.key] case final body?) {
      return http.StreamedResponse(
        body(),
        200,
        headers: {'content-type': 'text/event-stream; charset=UTF-8'},
      );
    }
    final handler = routes[rec.key] ?? fallback;
    if (handler == null) {
      throw StateError('لا معالج مبرمجاً للطلب: ${rec.key}');
    }
    final resp = handler(rec);
    return http.StreamedResponse(
      Stream.value(resp.bodyBytes),
      resp.statusCode,
      headers: resp.headers,
    );
  }
}

/// رد بلا غلاف `data` — كما ترد `tracking/*` و`identity/resolve`.
http.Response rawJson(Map<String, dynamic> body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// موقع يُبث بيد الاختبار.
class FakeLocationSource implements LocationSource {
  bool allowed = true;
  LocationFix? here;
  StreamController<LocationFix>? _live;

  bool get listening => _live?.hasListener ?? false;

  void move(int i) => _live!.add(fix(i));
  void lose() => _live!.addError(StateError('خدمة الموقع مطفأة'));

  static LocationFix fix(int i) => LocationFix(
    lat: 29 + i / 1000,
    lng: 48,
    at: DateTime.utc(2026, 9, 8, 10, 0, i),
    accuracy: 8,
  );

  @override
  Future<bool> ensurePermission() async => allowed;

  @override
  Future<LocationFix> current() async => here ?? (throw StateError('لا موقع'));

  @override
  Stream<LocationFix> positions() =>
      (_live = StreamController<LocationFix>()).stream;
}

/// ملفات الجهاز بيد الاختبار: ما وُضع في [next] يُختار، والإذن قد يُرفض.
class FakeFileSource implements FileSource {
  PickedFile? next;
  bool allowed = true;
  final List<FileOrigin> asked = [];

  void put(String name, List<int> bytes) => next = (
    name: name,
    data: XFile.fromData(Uint8List.fromList(bytes), path: name),
  );

  @override
  Future<PickedFile?> pick(FileOrigin from) async {
    asked.add(from);
    return allowed ? next : throw StateError('الإذن مرفوض');
  }
}

http.Response okData(
  Map<String, dynamic> data, {
  int status = 200,
  Map<String, String> headers = const {},
}) => http.Response(
  jsonEncode({'data': data, 'request_id': 'rid-test'}),
  status,
  headers: {
    'content-type': 'application/json',
    'x-request-id': 'rid-test',
    ...headers,
  },
);

/// حدث SSE كما يكتبه الخادم.
List<int> sse(String event, Map<String, dynamic> data) =>
    utf8.encode('event: $event\ndata: ${jsonEncode(data)}\n\n');

http.Response okList(
  List<Map<String, dynamic>> items, {
  int total = -1,
  int page = 1,
  int lastPage = 1,
  bool hasMore = false,
  Map<String, dynamic>? refs,
}) => http.Response(
  jsonEncode({
    'data': items,
    'refs': ?refs,
    'total': total < 0 ? items.length : total,
    'page': page,
    'last_page': lastPage,
    'meta': {
      'page': page,
      'per': items.length,
      'total': total < 0 ? items.length : total,
      'last_page': lastPage,
      'has_more': hasMore,
    },
    'request_id': 'rid-test',
  }),
  200,
  headers: {'content-type': 'application/json'},
);

http.Response apiError(
  String code,
  int status, {
  String message = 'خطأ اختباري',
  Map<String, dynamic> details = const {},
}) => http.Response(
  jsonEncode({
    'error': message,
    'code': code,
    'message': message,
    'details': details,
    'request_id': 'rid-err',
  }),
  status,
  headers: {
    'content-type': 'application/json',
    'x-error-code': code,
    'x-request-id': 'rid-err',
  },
);

/// حمولة جلسة قياسية كما يعيدها login/refresh.
Map<String, dynamic> sessionPayload({
  String access = 'lyma_access_1',
  String refresh = 'lymr_refresh_1',
  String sessionId = 'sess-1',
  Duration accessTtl = const Duration(minutes: 15),
}) => {
  'access_token': access,
  'refresh_token': refresh,
  'token_type': 'Bearer',
  'session_id': sessionId,
  'installation_id': 'inst-1',
  'access_expires_at': DateTime.now().toUtc().add(accessTtl).toIso8601String(),
  'refresh_expires_at': DateTime.now()
      .toUtc()
      .add(const Duration(days: 30))
      .toIso8601String(),
  'user': {
    'id': 'u-1',
    'name': 'مستخدم الاختبار',
    'email': 'test@example.com',
    'role': 'موظف',
    'is_owner': false,
  },
};

class TestHarness {
  TestHarness._(this.container, this.transport, this.secureStore, this.tempDir);

  final AppContainer container;
  final ScriptedHttpClient transport;
  final InMemorySecureStore secureStore;
  final Directory tempDir;

  static TestHarness create({
    String env = 'dev',
    BiometricGate? biometricGate,
    PushTokenProvider? pushProvider,
    LocationSource? location,
    FileSource? fileSource,
  }) {
    final transport = ScriptedHttpClient();
    final secureStore = InMemorySecureStore();
    final tempDir = Directory.systemTemp.createTempSync('lynomia_test_');
    final container = AppContainer.custom(
      env: AppEnv(
        kind: env == 'prod' ? AppEnvKind.prod : AppEnvKind.dev,
        apiBaseUrl: 'https://hub.test.local',
      ),
      transport: transport,
      secureStore: secureStore,
      rootDir: tempDir,
      appInfo: const AppInfo(platform: 'android', version: '0.1.0', build: '1'),
      biometricGate: biometricGate,
      pushProvider: pushProvider,
      location: location,
      fileSource: fileSource,
    );
    return TestHarness._(container, transport, secureStore, tempDir);
  }

  /// جلسة مسبقة (إقلاع مصادق) دون المرور بشاشة الدخول.
  Future<void> seedSession() async {
    final tokens = sessionPayload();
    secureStore.values['lynomia.session'] = jsonEncode({
      'access_token': tokens['access_token'],
      'refresh_token': tokens['refresh_token'],
      'session_id': tokens['session_id'],
      'installation_id': tokens['installation_id'],
      'access_expires_at': tokens['access_expires_at'],
      'refresh_expires_at': tokens['refresh_expires_at'],
    });
    await container.session.restore();
  }

  void dispose() {
    try {
      tempDir.deleteSync(recursive: true);
    } on FileSystemException {
      // نظافة اختبار فقط
    }
  }
}

/// لقطة bootstrap قياسية.
Map<String, dynamic> bootstrapPayload({int unread = 2}) => {
  'user': {
    'id': 'u-1',
    'name': 'مستخدم الاختبار',
    'email': 'test@example.com',
    'role': 'موظف',
    'is_owner': false,
  },
  'context': {
    'companies': {
      'restricted': true,
      'active': null,
      'count': 2,
      'has_more': false,
      'items': [
        {'id': 'c-1', 'name': 'شركة الاختبار'},
        {'id': 'c-2', 'name': 'شركة ثانية'},
      ],
    },
    'clients': {
      'restricted': false,
      'active': null,
      'count': 0,
      'has_more': false,
      'items': <Map<String, dynamic>>[],
    },
  },
  'feature_flags': {'can_approve': true, 'mfa_enrolled': false},
  'timezone': 'Asia/Kuwait',
  'versions': {'app': '2.446.0', 'mobile_api': '1', 'schema': 'abc123'},
  'unread_notifications': unread,
  'nav': {'g': <dynamic>[], 'items': <dynamic>[]},
  'ia': {
    'surfaces': <Map<String, dynamic>>[],
    'domains': [
      {
        'key': 'entities',
        'label': 'الكيانات والعلاقات',
        'icon': '🏢',
        'plane': 'work',
        'sections': [
          {
            'key': 'companies',
            'label': 'الشركات والمشاريع',
            'destinations': [
              {
                'label': 'المهام',
                'type': 'module',
                'importance': 'primary',
                'mobile': 'suitable',
                'module': 'tasks',
                'route': 'm.index',
                'args': ['tasks'],
              },
            ],
          },
        ],
      },
    ],
  },
  'schema_version': 'abc123',
};

/// مخطط وحدة مهام قياسي بكل أنواع الحقول (تغطية §20).
Map<String, dynamic> schemaPayload() => {
  'schema_version': 'abc123',
  'mobile_api_version': '1',
  'modules': [
    {
      'key': 'tasks',
      'label': 'المهام',
      'sync_class': 'CACHEABLE_INCREMENTAL',
      'can': {'v': true, 'a': true, 'e': true, 'd': true},
      'fields': [
        {'key': 'title', 'label': 'العنوان', 'type': 'text', 'required': true},
        {'key': 'details', 'label': 'التفاصيل', 'type': 'ta'},
        {'key': 'estimate', 'label': 'التقدير', 'type': 'num'},
        {'key': 'due', 'label': 'الاستحقاق', 'type': 'date'},
        {'key': 'started_at', 'label': 'البدء', 'type': 'dt'},
        {'key': 'billable', 'label': 'مفوتر', 'type': 'bool'},
        {
          'key': 'status',
          'label': 'الحالة',
          'type': 'sel',
          'options': ['جديدة', 'جارية', 'منجزة'],
        },
        {
          'key': 'project_id',
          'label': 'المشروع',
          'type': 'ref',
          'ref': 'projects',
        },
        {'key': 'tags', 'label': 'الوسوم', 'type': 'tags', 'multi': true},
        {'key': 'link', 'label': 'الرابط', 'type': 'url'},
        {'key': 'spec', 'label': 'الملف', 'type': 'file'},
        {'key': 'photo', 'label': 'الصورة', 'type': 'img'},
        {'key': 'api_key', 'label': 'المفتاح', 'type': 'sec', 'readonly': true},
      ],
    },
    {
      'key': 'projects',
      'label': 'المشاريع',
      'sync_class': 'CACHEABLE_INCREMENTAL',
      'can': {'v': true, 'a': false, 'e': false, 'd': false},
      'fields': [
        {'key': 'name', 'label': 'الاسم', 'type': 'text', 'required': true},
      ],
    },
  ],
};

/// مزوّد دفع مزيّف بسيط (رمز ثابت، بلا رسائل) — لاختبارات المسجِّل.
class FakePushProvider implements PushTokenProvider {
  FakePushProvider({this.token, this.configured = true});

  String? token;
  @override
  final bool configured;

  @override
  Future<String?> currentToken() async => token;

  @override
  Stream<String> get tokenRotations => const Stream.empty();

  @override
  String get providerName => 'fcm';

  @override
  Future<bool> requestPermission() async => true;

  @override
  Stream<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  Stream<PushMessage> get openedMessages => const Stream.empty();

  @override
  Future<PushMessage?> initialMessage() async => null;
}

/// محوِّل مراسلة مزيّف (بديل firebase_messaging) — يبثّ ما يدفعه الاختبار.
class FakeMessagingAdapter implements MessagingAdapter {
  FakeMessagingAdapter({
    this.token,
    this.grant = true,
    this.initial,
    this.tokenError,
  });

  String? token;
  bool grant;
  PushMessage? initial;

  /// خطأ getToken (مثل رمز APNs غير المتاح بعد على iOS).
  Object? tokenError;
  int permissionRequests = 0;

  final refresh = StreamController<String>.broadcast();
  final foreground = StreamController<PushMessage>.broadcast();
  final opened = StreamController<PushMessage>.broadcast();

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grant;
  }

  @override
  Future<String?> getToken() async {
    final e = tokenError;
    if (e != null) throw e;
    return token;
  }

  @override
  Stream<String> get onTokenRefresh => refresh.stream;

  @override
  Stream<PushMessage> get onForegroundMessage => foreground.stream;

  @override
  Stream<PushMessage> get onMessageOpenedApp => opened.stream;

  @override
  Future<PushMessage?> getInitialMessage() async {
    final m = initial;
    initial = null; // مرة واحدة كما في المنصة
    return m;
  }
}
