/// مراجعة مستقلة للإصدار 1.7.1: كل سقوط هنا عيب في التطبيق.
///
/// [Hub] يحاكي ما يفعله الخادم فعلاً (`MobileSessionService::rotate`
/// و`MobileSessionAuth` و`V1Controller::idempotentBegin`): التدوير يُبطل الصف
/// القديم فوراً ويصنع جلسة بمعرّف جديد، ومفتاح التكرار ملك معرّف الجلسة.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/api/api_client.dart';
import 'package:lynomia_hub_app/core/auth/session_manager.dart';
import 'package:lynomia_hub_app/core/auth/session_tokens.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/errors/api_exception.dart';

import '../fakes/fakes.dart';

class Row {
  Row(this.id, this.exp);
  final int id;
  DateTime exp;
  bool revoked = false;
}

class Hub extends http.BaseClient {
  final Map<String, Row> access = {};
  final Map<String, String> refreshOf = {}; // refresh -> access
  final Set<String> spent = {};
  final Map<String, http.Response> replies = {};
  final List<String> executed = [];
  final List<String> log = [];
  int rotations = 0, _n = 0;
  bool busy = false; // خنق التدوير

  /// فرق ساعة الجهاز: ما يُكتب في `access_expires_at` لا يراه الجهاز منتهياً.
  Duration told = const Duration(minutes: 15);

  Future<void>? Function(http.BaseRequest r)? before, after;
  http.Response? Function(http.BaseRequest r)? gate; // قبل المصادقة (خنق)
  http.Response Function(String key, String body)? run;

  Map<String, dynamic> mint() {
    final n = ++_n;
    access['acc$n'] = Row(n, DateTime.now().add(const Duration(minutes: 15)));
    refreshOf['ref$n'] = 'acc$n';
    return sessionPayload(
      access: 'acc$n',
      refresh: 'ref$n',
      sessionId: 's$n',
      accessTtl: told,
    );
  }

  http.Response _answer(http.BaseRequest r, String body) {
    final key = '${r.method} ${r.url.path.split('/mobile/v1/').last}';
    if (key == 'POST auth/refresh') {
      if (busy) return apiError('RATE_LIMITED', 429);
      final t = (jsonDecode(body) as Map)['refresh_token'] as String;
      if (spent.contains(t) || !refreshOf.containsKey(t)) {
        for (final row in access.values) {
          row.revoked = true;
        }
        return apiError('REFRESH_TOKEN_INVALID', 401);
      }
      spent.add(t);
      access[refreshOf[t]]!.revoked = true;
      rotations++;
      return okData(mint());
    }
    if (gate?.call(r) case final g?) return g;
    final row = access[(r.headers['Authorization'] ?? '').split(' ').last];
    if (row == null || DateTime.now().isAfter(row.exp)) {
      return apiError('UNAUTHENTICATED', 401);
    }
    if (row.revoked) return apiError('SESSION_REVOKED', 401);
    if (r.method == 'GET') return okData({'ok': true});
    final ik = r.headers['Idempotency-Key'];
    final slot = '${row.id} $ik';
    if (ik != null && replies[slot] != null) return replies[slot]!;
    executed.add('$key $body');
    final resp = run?.call(key, body) ?? okData({'id': 'x'});
    if (ik != null) replies[slot] = resp;
    return resp;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest r) async {
    final body = utf8.decode(await r.finalize().toBytes());
    log.add('${r.method} ${r.url.path.split('/mobile/v1/').last}');
    if (before?.call(r) case final w?) await w;
    final resp = _answer(r, body);
    if (after?.call(r) case final w?) await w;
    return http.StreamedResponse(
      Stream.value(resp.bodyBytes),
      resp.statusCode,
      headers: resp.headers,
    );
  }
}

class FlakyStore extends InMemorySecureStore {
  bool broken = false;
  @override
  Future<void> write(String key, String value) async {
    if (broken) throw StateError('Keystore');
    values[key] = value;
  }
}

(AppContainer, Hub) make({InMemorySecureStore? store}) {
  final dir = Directory.systemTemp.createTempSync('v171_');
  final hub = Hub();
  final c = AppContainer.custom(
    env: const AppEnv(kind: AppEnvKind.dev, apiBaseUrl: 'https://hub.test'),
    transport: hub,
    secureStore: store ?? InMemorySecureStore(),
    rootDir: dir,
  );
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return (c, hub);
}

Future<void> login(AppContainer c, Hub hub) =>
    c.session.adopt(SessionTokens.fromJson(hub.mint()));

Future<void> settle([int ms = 30]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

Never cut() => throw http.ClientException('انقطع');

void main() {
  group('A مستخدم واحد يُخرج بلا سبب', () {
    test('A1 طلب في الطريق برمز دُوّر قبل وصوله: لا يُخرج صاحبه', () async {
      final (c, hub) = make();
      await login(c, hub);
      final ends = <SessionEndReason>[];
      c.session.endEvents.listen(ends.add);
      final slow = Completer<void>();
      hub.before = (r) => r.url.path.endsWith('/slow') ? slow.future : null;
      // خرج قبل المهلة الاحتياطية (20 ث) وتأخر في الشبكة، ودوّر غيره الرمز.
      final first = c.api
          .getData('slow')
          .then<Object?>((v) => v, onError: (Object e) => e);
      await settle();
      await c.session.refreshNow();
      slow.complete();
      final got = await first;
      await settle();
      expect(ends, isEmpty, reason: 'أُخرج، والطلب: $got');
      expect(c.session.hasSession, isTrue);
    });

    test('A2 ساعة الجهاز متأخرة: 401 لطلبين معاً يكفيه تدوير واحد', () async {
      final (c, hub) = make();
      hub.told = const Duration(hours: 3); // الجهاز يظنه صالحاً
      await login(c, hub);
      final ends = <SessionEndReason>[];
      c.session.endEvents.listen(ends.add);
      hub.access['acc1']!.exp = DateTime.now(); // والخادم أنهاه
      final late401 = Completer<void>(), retry = Completer<void>();
      var a = 0;
      hub
        ..after = (r) {
          return r.url.path.endsWith('/b') && !late401.isCompleted
              ? late401.future
              : null;
        }
        ..before = (r) {
          return r.url.path.endsWith('/a') && ++a == 2 ? retry.future : null;
        };
      Future<Object?> get(String p) =>
          c.api.getData(p).then<Object?>((v) => v, onError: (Object e) => e);
      final both = [get('a'), get('b')];
      await settle();
      late401.complete(); // رد b يصل بعد أن اكتمل تدوير a
      await settle();
      retry.complete(); // وإعادة a كانت في الطريق بالرمز الجديد الأول
      final got = await Future.wait(both);
      await settle();
      expect(ends, isEmpty, reason: 'أُخرج: $got');
      expect(hub.rotations, 1);
    });

    test('A3 تعذرت كتابة المخزن بعد التدوير: الزوج الجديد يبقى حياً', () async {
      final store = FlakyStore();
      final (c, hub) = make(store: store);
      await login(c, hub);
      final ends = <SessionEndReason>[];
      c.session.endEvents.listen(ends.add);
      await c.installation.ensure();
      store.broken = true;
      await c.session.refreshNow().catchError((Object _) {});
      expect(hub.rotations, 1);
      store.broken = false;
      await c.session.refreshNow().catchError((Object _) {});
      await settle();
      expect(ends, isEmpty, reason: 'أُعيد رمز مستهلك فأُبطلت العائلة');
    });
  });

  test('A4 رُد «أُبطلت» والتدوير لم يصل رده بعد: يُنتظر ولا يُخرج', () async {
    final (c, hub) = make();
    await login(c, hub);
    final ends = <SessionEndReason>[];
    c.session.endEvents.listen(ends.add);
    final slow = Completer<void>(), rotated = Completer<void>();
    hub
      ..before = ((r) => r.url.path.endsWith('/slow') ? slow.future : null)
      ..after = ((r) =>
          r.url.path.endsWith('/refresh') ? rotated.future : null);
    final first = c.api
        .getData('slow')
        .then<Object?>((v) => v, onError: (Object e) => e);
    await settle();
    final turning = c.session.refreshNow();
    await settle();
    slow.complete();
    await settle();
    rotated.complete();
    await turning;
    expect(await first, isA<Map<String, dynamic>>());
    expect(ends, isEmpty);
  });

  test('A5 أُبطلت حقاً: يُخرج، ولا يدور بلا نهاية', () async {
    final (c, hub) = make();
    await login(c, hub);
    final ends = <SessionEndReason>[];
    c.session.endEvents.listen(ends.add);
    hub.access['acc1']!.revoked = true;
    await expectLater(c.api.getData('x'), throwsA(isA<ApiException>()));
    await settle();
    expect(ends, [SessionEndReason.revoked]);
    expect(hub.log, hasLength(1));
  });

  test('A6 ساعة الجهاز متقدمة: لا يُدوَّر الرمز مع كل طلب', () async {
    final (c, hub) = make();
    hub.told = const Duration(hours: -5);
    await c.session.adopt(
      SessionTokens.fromJson({...hub.mint(), 'access_expires_in': 900}),
    );
    await Future.wait([for (var i = 0; i < 5; i++) c.api.getData('x$i')]);
    expect(hub.rotations, 0);
  });

  test('A7 وخادم لا يقول المدة: طلبات معاً تبقى داخلة وتنتهي', () async {
    final (c, hub) = make();
    hub.told = const Duration(hours: -5);
    await login(c, hub);
    final got = await Future.wait([
      for (var i = 0; i < 5; i++) c.api.getData('x$i'),
    ]);
    expect(got, everyElement({'ok': true}));
    expect(c.session.hasSession, isTrue);
  });

  test('B4 انقضت مهلتها وهي تنتظر التدوير: لا تخرج بعد أن قيل لم تُحفظ', () {
    fakeAsync((async) {
      final (c, hub) = make();
      hub.told = Duration.zero;
      unawaited(login(c, hub));
      async.flushMicrotasks();
      hub.after = (r) => r.url.path.endsWith('refresh')
          ? Future<void>.delayed(const Duration(seconds: 10))
          : null;
      Object? said;
      unawaited(
        c.api
            .send(
              ApiRequest(
                'POST',
                'tasks',
                timeout: const Duration(seconds: 5),
                retriable: false,
              ),
            )
            .then<void>((_) {}, onError: (Object e) => said = e),
      );
      async.elapse(const Duration(seconds: 40));
      expect((said! as NetworkException).maybeDone, isFalse);
      expect(hub.executed, isEmpty);
    });
  });

  group('B كتابة مرتين', () {
    test('B1 ضاع الرد ثم دُوّر الرمز قبل الإعادة: تنفيذ واحد', () async {
      final (c, hub) = make();
      await login(c, hub);
      var n = 0;
      hub.after = (r) {
        if (!r.url.path.endsWith('/tasks') || ++n > 1) return null;
        // نُفذت وانقضت صلاحية الرمز أثناء انتظار ردها.
        hub.access['acc1']!.exp = DateTime.now();
        cut();
      };
      await c.api
          .sendOnce('POST', 'tasks', body: {'title': 'x'})
          .then<Object?>((v) => v, onError: (Object e) => e);
      expect(hub.executed, hasLength(1), reason: '${hub.log}');
    });

    test('B2 ضاع الرد، والضغطة الثانية خُنقت: الثالثة بمفتاحها', () async {
      final (c, hub) = make();
      await login(c, hub);
      var lost = true, throttled = false;
      hub
        ..after = ((r) => lost ? cut() : null)
        ..gate = (r) => throttled ? apiError('RATE_LIMITED', 429) : null;
      Future<Object?> press() => c.api
          .sendOnce('POST', 'fin/1/pay', body: {'amount': '10'})
          .then<Object?>((v) => v, onError: (Object e) => e);
      expect(await press(), isA<NetworkException>());
      lost = false;
      throttled = true;
      expect(await press(), isA<ApiException>());
      throttled = false;
      await press();
      expect(hub.executed, hasLength(1), reason: 'دُفع مرتين');
    });

    test('B5 ضاع الرد ورُفض التدوير بعده: الضغطة التالية بمفتاحها', () async {
      final (c, hub) = make();
      await login(c, hub);
      final keys = <String?>[];
      var stage = 0;
      hub
        ..gate = (r) {
          keys.add(r.headers['Idempotency-Key']);
          return stage == 1 ? apiError('UNAUTHENTICATED', 401) : null;
        }
        ..before = (r) {
          if (r.url.path.endsWith('/refresh')) hub.busy = stage == 1;
          return null;
        }
        ..after = (r) {
          if (stage != 0) return null;
          stage = 1;
          cut();
        };
      Future<Object?> press() => c.api
          .sendOnce('POST', 'fin/1/pay', body: {'amount': '10'})
          .then<Object?>((v) => v, onError: (Object e) => e);
      final first = await press();
      expect(first, isA<ApiException>());
      expect((first! as ApiException).maybeDone, isTrue);
      stage = 2;
      await press();
      expect(keys.toSet(), hasLength(1));
      expect(hub.executed, hasLength(1));
    });

    test(
      'B3 حالة ضاع ردها ثم غُيّرت ثم أُعيدت: لا يُقال «تم» ولم تتم',
      () async {
        final (c, hub) = make();
        await login(c, hub);
        var status = 'جديدة', lost = true;
        hub
          ..run = (_, body) {
            status = (jsonDecode(body) as Map)['to'] as String;
            return okData({'status': status});
          }
          ..after = (r) => lost ? cut() : null;
        Future<Object?> to(String s) => c.api
            .sendOnce('POST', 'tasks/1/actions/status', body: {'to': s})
            .then<Object?>((v) => v, onError: (Object e) => e);
        expect(await to('منجزة'), isA<NetworkException>());
        expect(status, 'منجزة');
        lost = false;
        await to('جارية');
        expect(status, 'جارية');
        expect(
          await to('منجزة'),
          isA<Map<String, dynamic>>(),
          reason: 'قيل تم',
        );
        expect(status, 'منجزة', reason: 'قيل «تم» والسجل كما كان');
      },
    );
  });

  group('C ما يُقال عن المصير', () {
    Future<(AppContainer, Hub)> stale() async {
      final (c, hub) = make();
      hub.told = Duration.zero; // عاد بعد ساعات: الوصول منتهٍ
      await login(c, hub);
      return (c, hub);
    }

    test('C1 قراءة ضاع تدويرها: لا يُقال إن ما أرسله قد حُفظ', () async {
      final (c, hub) = await stale();
      hub.after = (r) => r.url.path.endsWith('refresh') ? cut() : null;
      final e = await c.api
          .getData('tasks')
          .then<Object?>((v) => v, onError: (Object e) => e);
      expect(e, isA<NetworkException>());
      expect((e! as NetworkException).maybeDone, isFalse);
    });

    test('C2 كتابة لم تخرج لأن التدوير ضاع: لا يُقال قد حُفظت', () async {
      final (c, hub) = await stale();
      hub.after = (r) => r.url.path.endsWith('refresh') ? cut() : null;
      final e = await c.api
          .sendOnce('POST', 'tasks')
          .then<Object?>((v) => v, onError: (Object e) => e);
      expect(hub.executed, isEmpty);
      expect((e! as NetworkException).maybeDone, isFalse);
    });

    test('C3 نُفذت وضاع ردها، ولم تتصل إعادتها: يُقال قد حُفظت', () async {
      final (c, hub) = make();
      await login(c, hub);
      var off = false;
      hub
        ..before = ((r) =>
            off ? throw http.ClientException('Connection refused') : null)
        ..after = (r) {
          hub.access['acc1']!.exp = DateTime.now();
          off = r.url.path.endsWith('/tasks') && hub.log.length > 1;
          if (!off) cut();
          return null; // الإعادة: 401، ثم تدوير بلا اتصال
        };
      final e = await c.api
          .sendOnce('POST', 'tasks')
          .then<Object?>((v) => v, onError: (Object e) => e);
      expect(hub.executed, hasLength(1));
      expect(e, isA<NetworkException>(), reason: '$e ${hub.log}');
      expect((e! as NetworkException).maybeDone, isTrue);
    });
  });

  test('D1 «خروج من كل الأجهزة» والتدوير بطيء: يبلغ الخادم أو يُقال', () {
    fakeAsync((async) {
      final (c, hub) = make();
      hub.told = Duration.zero;
      unawaited(login(c, hub));
      async.flushMicrotasks();
      hub.after = (r) => r.url.path.endsWith('refresh')
          ? Future<void>.delayed(const Duration(seconds: 6))
          : null;
      Object? said;
      unawaited(
        c
            .signOut(everywhere: true)
            .then<void>((_) {}, onError: (Object e) => said = e),
      );
      async.elapse(const Duration(seconds: 40));
      expect(
        hub.executed.any((e) => e.startsWith('POST auth/logout-all')) ||
            said != null,
        isTrue,
        reason: 'الأجهزة الأخرى بقيت داخلة بلا خبر: ${hub.log}',
      );
    });
  });
}
