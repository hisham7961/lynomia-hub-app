/// الخروج: الشامل لا يُدَّعى إلا بتأكيد الخادم، وما عُرض من إشعارات يُمحى.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/auth/session_tokens.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/errors/api_exception.dart';
import 'package:lynomia_hub_app/core/push/delivered_notifications.dart';

import '../fakes/fakes.dart';

class _Shown implements DeliveredNotifications {
  int cleared = 0;
  bool broken = false;
  @override
  Future<void> clear() async {
    cleared++;
    if (broken) throw PlatformException(code: 'x');
  }
}

void main() {
  late ScriptedHttpClient t;
  late InMemorySecureStore store;
  late _Shown shown;
  late FakeLocationSource here;
  late AppContainer c;

  setUp(() async {
    final dir = Directory.systemTemp.createTempSync('out_');
    addTearDown(() => dir.deleteSync(recursive: true));
    t = ScriptedHttpClient();
    store = InMemorySecureStore();
    shown = _Shown();
    here = FakeLocationSource();
    c = AppContainer.custom(
      env: const AppEnv(
        kind: AppEnvKind.dev,
        apiBaseUrl: 'https://hub.test.local',
      ),
      transport: t,
      secureStore: store,
      rootDir: dir,
      delivered: shown,
      location: here,
    );
    await c.session.adopt(SessionTokens.fromJson(sessionPayload()));
  });

  for (final (name, reply) in <(String, http.Response Function())>[
    ('بلا شبكة', () => throw http.ClientException('انقطع')),
    ('500', () => apiError('SERVER_ERROR', 500)),
    ('429', () => apiError('RATE_LIMITED', 429)),
  ]) {
    test('الشامل $name: يُرمى، وصاحبه باق داخلاً، ومحاولة واحدة', () async {
      t.on('POST auth/logout-all', (_) => reply());
      await expectLater(
        c.signOut(everywhere: true),
        throwsA(anyOf(isA<ApiException>(), isA<NetworkException>())),
      );
      expect(c.session.hasSession, isTrue);
      expect(store.values['lynomia.session'], isNotNull);
      expect(t.sent('POST auth/logout-all'), hasLength(1));
      expect(shown.cleared, 0);
    });
  }

  test('الشامل أُكد: خرج، ولا نداء بجلسة أُنهيت', () async {
    t.onData('POST auth/logout-all', {'revoked': 3});
    await c.signOut(everywhere: true);
    expect(c.session.hasSession, isFalse);
    expect(t.sent('POST auth/logout'), isEmpty);
    expect(shown.cleared, 1);
  });

  test('الشامل والجلسة أُبطلت من قبل: خرج بلا خطأ', () async {
    t.on('POST auth/logout-all', (_) => apiError('SESSION_REVOKED', 401));
    await c.signOut(everywhere: true);
    expect(c.session.hasSession, isFalse);
  });

  test('الشامل: التتبع يُنهى على الخادم قبله بنقاطه', () async {
    t
      ..onData('POST tracking/start', {'session': 'k'})
      ..onData('POST tracking/k/points', {'saved': 1})
      ..onData('POST tracking/k/end', {})
      ..onData('POST auth/logout-all', {'revoked': 1});
    await c.trackingSession.start();
    here.move(1);
    await Future<void>.delayed(Duration.zero);
    await c.signOut(everywhere: true);
    expect(t.requests.map((r) => r.key), [
      'POST tracking/start',
      'POST tracking/k/points',
      'POST tracking/k/end',
      'POST auth/logout-all',
    ]);
    expect(c.trackingSession.active, isFalse);
    expect(here.listening, isFalse);
  });

  test('الشامل بلا شبكة: ما لم يُنهَ من التتبع باقٍ ليُعاد إنهاؤه', () async {
    t.onData('POST tracking/start', {'session': 'k'});
    await c.trackingSession.start();
    here.move(1);
    await Future<void>.delayed(Duration.zero);
    t.fallback = (r) => throw http.ClientException('انقطع');
    await expectLater(
      c.signOut(everywhere: true),
      throwsA(isA<NetworkException>()),
    );
    expect(c.trackingSession.active, isTrue);
    expect(c.trackingSession.pending, 1);
    expect(here.listening, isFalse);
  });

  test('خرج بلا شبكة: ما عُرض من إشعاراته يُمحى', () async {
    t.on('POST auth/logout', (_) => throw http.ClientException('انقطع'));
    await c.signOut();
    expect(shown.cleared, 1);
  });

  test('أُبطلت جلسته: وكذلك. وتعذر المسح لا يوقف الخروج', () async {
    shown.broken = true;
    await c.onSessionLost();
    expect(shown.cleared, 1);
  });

  test('المنصة تُنادى بقناتها', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final calls = <String>[];
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = PlatformDeliveredNotifications.channel;
    m.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(() => m.setMockMethodCallHandler(channel, null));
    await const PlatformDeliveredNotifications().clear();
    expect(calls, ['clearDelivered']);
  });
}
