/// مراجعة مستقلة للإصدار 1.7.1 على الشاشات: كل سقوط هنا عيب في التطبيق.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/app.dart';
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/auth/session_tokens.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/security/biometric_gate.dart';
import 'package:lynomia_hub_app/design/icons.dart';
import 'package:lynomia_hub_app/features/activation/activation_screen.dart';
import 'package:lynomia_hub_app/features/files/file_source.dart';
import 'package:lynomia_hub_app/features/launch/launch_gate_screen.dart';

import '../fakes/fakes.dart';
import 'screens_test.dart' show openAt;

Future<void> beat(WidgetTester tester, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> real(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await beat(tester, 2);
  }
}

const up = 'files/upload-session';

Future<TestHarness> files(
  WidgetTester tester, {
  void Function(ScriptedHttpClient t)? wire,
  TestHarness? harness,
}) async {
  final src = FakeFileSource()
    ..put('عقد.pdf', List.generate(1000, (i) => i % 251));
  final h = harness ?? TestHarness.create(fileSource: src);
  var n = 0;
  await openAt(
    tester,
    '/r/tasks/t1',
    harness: h,
    wire: (t) {
      t
        ..onData('GET attachments', {'files': <dynamic>[]})
        ..on('POST $up', (_) => okData({'session': 'u${++n}'}))
        ..fallback = (r) {
          if (r.key.startsWith('PUT $up')) return okData({'received': 1});
          throw StateError(r.key);
        };
      wire?.call(t);
    },
  );
  await tester.ensureVisible(find.text('المرفقات'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('المرفقات'));
  await tester.pumpAndSettle();
  return h;
}

class Late extends http.BaseClient {
  Late(this.inner, this.wait);
  final http.Client inner;
  final Future<void>? Function(http.BaseRequest r) wait;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest r) async {
    final resp = await inner.send(r);
    if (wait(r) case final w?) await w;
    return resp;
  }
}

class Held implements TestHarness {
  Held(Future<void>? Function(http.BaseRequest r) wait, FileSource source) {
    container = AppContainer.custom(
      env: const AppEnv(
        kind: AppEnvKind.dev,
        apiBaseUrl: 'https://hub.test.local',
      ),
      transport: Late(_b.transport, wait),
      secureStore: _b.secureStore,
      rootDir: _b.tempDir,
      fileSource: source,
    );
  }
  final _b = TestHarness.create();
  @override
  late final AppContainer container;
  @override
  ScriptedHttpClient get transport => _b.transport;
  @override
  Future<void> seedSession() async {
    await _b.seedSession();
    await container.session.restore();
  }

  @override
  void dispose() => _b.dispose();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class Finger implements BiometricGate {
  bool on = false, ok = true;
  @override
  Future<bool> get available async => on;
  @override
  Future<bool> authenticate(String reason) async => ok;
}

Future<void> block(WidgetTester tester, TestHarness h) async {
  h.transport.onData('GET health', {'maintenance': true});
  await h.container.resume.checkHealth(force: true);
  await real(tester);
  expect(find.byType(LaunchGateScreen), findsOneWidget);
}

void main() {
  testWidgets(
    'W1 ضاع رد الإتمام ثم خُنقت إعادته: الثالثة لا ترفع ملفاً ثانياً',
    (tester) async {
      final done = <String?>{}; // ملف لكل مفتاح، كما يفعل الخادم
      var mode = 'lost';
      http.Response complete(RecordedRequest r) {
        if (mode == 'busy') return apiError('RATE_LIMITED', 429);
        done.add(r.headers['Idempotency-Key']);
        if (mode == 'lost') throw http.ClientException('انقطع');
        return okData({'files': <dynamic>[]});
      }

      await files(
        tester,
        wire: (t) => t
          ..on('POST $up/u1/complete', complete)
          ..on('POST $up/u2/complete', complete)
          ..on('POST $up/u3/complete', complete),
      );
      await tester.tap(find.text('المستندات'));
      await beat(tester, 10);
      expect(done, hasLength(1));
      for (final m in ['busy', 'ok']) {
        mode = m;
        await tester.tap(find.text('إعادة المحاولة').last);
        await beat(tester, 10);
      }
      expect(done, hasLength(1), reason: 'ملفان على السجل');
    },
  );

  testWidgets('W2 القطعة والإتمام بالشكل الذي يقبله الخادم', (tester) async {
    final h = await files(
      tester,
      wire: (t) => t.onData('POST $up/u1/complete', {'files': <dynamic>[]}),
    );
    await tester.tap(find.text('المستندات'));
    await beat(tester, 10);
    final chunk = h.transport.requests.firstWhere(
      (r) => r.apiPath.endsWith('/chunk'),
    );
    final end = h.transport.sent('POST $up/u1/complete').single;
    // contracts/mobile-openapi.json: multipart/form-data {i, chunk}.
    expect(
      chunk.headers['content-type'] ?? chunk.headers['Content-Type'],
      startsWith('multipart/form-data'),
    );
    expect(end.jsonBody, containsPair('module', 'tasks'));
    expect(end.jsonBody, containsPair('record_id', 't1'));
  });

  testWidgets('W3 رابط تفعيل والبوابة ظاهرة: ينتظر رفعها ثم تُفتح شاشته', (
    tester,
  ) async {
    final h = await openAt(tester, '/m/tasks/new');
    await tester.enterText(find.byType(TextFormField).first, 'نص كتبته');
    h.transport.fallback = (_) =>
        okData({'email': 'a@b.c', 'name': 'فلان', 'valid': true});
    await block(tester, h);
    final dynamic app = tester.state(find.byType(LynomiaApp));
    // ignore: avoid_dynamic_calls
    app.openLink(Uri.parse('https://hub.test.local/app/activate/tok-123'));
    await real(tester);
    // تحتها لا يُهدم ما كُتب، ولا يُفتح ما لا يُرى.
    expect(find.byType(ActivationScreen), findsNothing);
    h.transport.onData('GET health', {});
    await tester.tap(find.text('إعادة المحاولة'));
    await real(tester);
    expect(find.byType(LaunchGateScreen), findsNothing);
    expect(find.byType(ActivationScreen), findsOneWidget);
  });

  testWidgets('W4 قائمة فُتحت برمز منتهٍ وضاع تدويره: لا «ما أرسلته حُفظ»', (
    tester,
  ) async {
    final h = await openAt(tester, '/notifications');
    await h.container.session.adopt(
      SessionTokens.fromJson(sessionPayload(accessTtl: Duration.zero)),
    );
    h.transport.on('POST auth/refresh', (_) => throw http.ClientException('x'));
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).last)).push('/m/tasks'),
    );
    await real(tester);
    expect(h.transport.sent('POST auth/refresh'), isNotEmpty);
    expect(find.textContaining('ما أرسلته حُفظ'), findsNothing);
  });

  testWidgets('W5 أُلغي الرفع أثناء آخر قطعة: لا يُرفق', (tester) async {
    final wait = Completer<void>();
    final h = Held(
      (r) => r.url.path.endsWith('/chunk') ? wait.future : null,
      FakeFileSource()..put('عقد.pdf', List.filled(1000, 1)),
    );
    await files(tester, harness: h);
    h.transport.onData('POST $up/u1/complete', {'files': <dynamic>[]});
    await tester.tap(find.text('المستندات'));
    await beat(tester);
    await tester.tap(find.widgetWithIcon(IconButton, LynIcons.close));
    await beat(tester);
    expect(find.text('المستندات'), findsOneWidget);
    wait.complete();
    await beat(tester, 10);
    expect(h.transport.sent('POST $up/u1/complete'), isEmpty);
  });

  // الإتمام نُفذ وضاع رده، وإعادته التلقائية وجدت الرمز منتهياً فدُوّر.
  for (final (name, refused) in [('دُوّر', false), ('خُنق تدويره', true)]) {
    testWidgets('W6 ضاع رد الإتمام و$name الرمز: لا يُرفع ثانية', (
      tester,
    ) async {
      var n = 0, throttled = refused;
      final h = await files(
        tester,
        wire: (t) => t
          ..on('POST auth/refresh', (_) {
            if (throttled) return apiError('RATE_LIMITED', 429);
            return okData(
              sessionPayload(access: 'n', refresh: 'r2', sessionId: 's-2'),
            );
          })
          ..on('POST $up/u1/complete', (r) {
            if (++n == 1) throw http.ClientException('انقطع');
            return r.headers['Authorization'] == 'Bearer n'
                ? apiError('VALIDATION_FAILED', 422) // أُرفقت وذهبت أجزاؤها
                : apiError('UNAUTHENTICATED', 401);
          }),
      );
      await tester.tap(find.text('المستندات'));
      await beat(tester, 15);
      expect(h.transport.sent('POST auth/refresh'), hasLength(1));
      expect(find.textContaining('ما أرسلته حُفظ'), findsOneWidget);
      throttled = false;
      for (var i = 0; i < 3; i++) {
        final read = h.transport.sent('GET attachments').length;
        await tester.tap(find.text('إعادة المحاولة').last);
        await beat(tester, 15);
        expect(find.textContaining('ما أرسلته حُفظ'), findsOneWidget);
        expect(h.transport.sent('GET attachments').length, greaterThan(read));
      }
      expect(h.container.session.sessionId, 's-2');
      expect(h.transport.sent('POST $up'), hasLength(1));
    });
  }

  for (final (name, turned, details, ends) in [
    ('والجلسة جلسته', false, <String, dynamic>{}, true),
    (
      'ودُوّر الرمز، والملف مصاب',
      true,
      {
        'file': ['رُفض الملف: مصاب'],
      },
      true,
    ),
    ('ودُوّر الرمز، بلا سبب في الملف', true, <String, dynamic>{}, false),
  ]) {
    testWidgets('W8 ضاع رد الإتمام ثم رُفض، $name: يُنهى=$ends', (
      tester,
    ) async {
      var lost = true;
      final h = await files(
        tester,
        wire: (t) => t
          ..on(
            'POST auth/refresh',
            (_) => okData(sessionPayload(access: 'n', sessionId: 's-2')),
          )
          ..on('POST $up/u1/complete', (_) {
            if (lost) throw http.ClientException('انقطع');
            return apiError(
              'VALIDATION_FAILED',
              422,
              message: 'رُفض الملف',
              details: details,
            );
          })
          ..onData('POST $up/u2/complete', {'files': <dynamic>[]}),
      );
      await tester.tap(find.text('المستندات'));
      await beat(tester, 15);
      lost = false;
      if (turned) await h.container.session.refreshNow();
      await tester.tap(find.text('إعادة المحاولة').last);
      await beat(tester, 15);
      expect(find.text('رُفض الملف'), ends ? findsOneWidget : findsNothing);
      expect(
        find.textContaining('ما أرسلته حُفظ'),
        ends ? findsNothing : findsOneWidget,
      );
      await tester.tap(find.text('إعادة المحاولة').last);
      await beat(tester, 15);
      expect(h.transport.sent('POST $up'), hasLength(ends ? 2 : 1));
    });
  }

  testWidgets('W9 الإتمام الأول ما زال يُفحص (409): يُنتظر بالمفتاح نفسه', (
    tester,
  ) async {
    var n = 0;
    final keys = <String?>{};
    final h = await files(
      tester,
      wire: (t) => t.on('POST $up/u1/complete', (r) {
        keys.add(r.headers['Idempotency-Key']);
        return switch (++n) {
          1 => throw http.ClientException('انقطع'),
          < 5 => apiError('IDEMPOTENCY_IN_PROGRESS', 409),
          _ => okData({'files': <dynamic>[]}),
        };
      }),
    );
    await tester.tap(find.text('المستندات'));
    await beat(tester, 100);
    if (n < 5) {
      await tester.tap(find.text('إعادة المحاولة').last);
      await beat(tester, 100);
    }
    expect(keys, hasLength(1));
    expect(n, 5);
    expect(h.transport.sent('POST $up'), hasLength(1));
    expect(find.text('إعادة المحاولة'), findsNothing);
  });

  testWidgets('W10 رسالة تسمي ملفاً لا تبقى بعد خروج صاحبها', (tester) async {
    final h = await files(
      tester,
      wire: (t) => t.on(
        'POST $up/u1/complete',
        (_) => apiError(
          'VALIDATION_FAILED',
          422,
          message: 'رُفض عقد.pdf',
          details: {
            'file': ['مصاب'],
          },
        ),
      ),
    );
    await tester.tap(find.text('المستندات'));
    await beat(tester, 5);
    expect(find.text('رُفض عقد.pdf'), findsOneWidget);
    unawaited(h.container.signOut());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await beat(tester, 4);
    expect(h.container.session.hasSession, isFalse);
    expect(find.text('رُفض عقد.pdf'), findsNothing);
  });

  testWidgets('W7 قطعة ضاع ردها: انقطاع لا «قد حُفظ»', (tester) async {
    await files(
      tester,
      wire: (t) =>
          t.on('PUT $up/u1/chunk', (_) => throw http.ClientException('انقطع')),
    );
    await tester.tap(find.text('المستندات'));
    await beat(tester, 10);
    expect(find.textContaining('ما أرسلته حُفظ'), findsNothing);
    expect(find.text('إعادة المحاولة'), findsWidgets);
  });

  group('الغطاء (يُنتظر نجاحها)', () {
    testWidgets('K1 حوار ولوحة مفاتيح وقارئ شاشة تحت الغطاء ثم بعده', (
      tester,
    ) async {
      final sem = tester.ensureSemantics();
      final h = await openAt(tester, '/m/tasks/new');
      await tester.tap(find.byType(TextFormField).first);
      await tester.enterText(find.byType(TextFormField).first, 'نص كتبته');
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.binding.handlePopRoute();
      await beat(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      await block(tester, h);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.bySemanticsLabel(RegExp('نص كتبته')), findsNothing);
      expect(
        tester.getSemantics(find.text('إعادة المحاولة')).label,
        contains('إعادة المحاولة'),
      );
      await tester.tapAt(tester.getCenter(find.byType(AlertDialog)));
      await tester.tapAt(const Offset(5, 5)); // ستار الحوار
      await beat(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      h.transport.onData('GET health', {});
      await tester.tap(find.text('إعادة المحاولة'));
      await real(tester);
      expect(find.byType(LaunchGateScreen), findsNothing);
      expect(find.byType(AlertDialog), findsOneWidget);
      sem.dispose();
    });

    testWidgets('K2 البصمة مفعلة: تُطلب فوق الغطاء، والنص باقٍ بعدها', (
      tester,
    ) async {
      final f = Finger();
      final h = TestHarness.create(biometricGate: f);
      await openAt(tester, '/m/tasks/new', harness: h);
      await tester.enterText(find.byType(TextFormField).first, 'نص كتبته');
      await tester.runAsync(() => h.container.biometricPref.setEnabled(true));
      f.on = true;
      await block(tester, h);
      await tester.tap(find.text('إعادة المحاولة'));
      await real(tester);
      expect(find.byType(LaunchGateScreen), findsOneWidget);
      f.ok = false;
      await tester.tap(find.byType(FilledButton).last);
      await real(tester);
      expect(find.byType(LaunchGateScreen), findsOneWidget);
      f.ok = true;
      await tester.tap(find.byType(FilledButton).last);
      await real(tester);
      expect(find.byType(LaunchGateScreen), findsNothing);
      expect(find.text('نص كتبته'), findsOneWidget);
    });

    testWidgets('K3 أُبطلت الجلسة تحت الغطاء: يظهر الدخول', (tester) async {
      final h = await openAt(tester, '/m/tasks/new');
      await block(tester, h);
      h.transport.on('GET bootstrap', (_) => apiError('SESSION_REVOKED', 401));
      await tester.tap(find.text('إعادة المحاولة'));
      await real(tester);
      await real(tester);
      expect(find.byType(LaunchGateScreen), findsNothing);
      expect(find.byType(TextFormField), findsWidgets);
      expect(h.container.session.hasSession, isFalse);
    });

    testWidgets('K4 حساب العميل: الغطاء يُرفع إلى بوابته', (tester) async {
      final h = await openAt(tester, '/portal', client: true);
      await block(tester, h);
      await tester.tap(find.text('إعادة المحاولة'));
      await real(tester);
      expect(find.byType(LaunchGateScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('K5 صيانة لم تنتهِ ثم انقطاع: الغطاء باقٍ وزره حي', (
      tester,
    ) async {
      final h = await openAt(tester, '/m/tasks/new');
      h.transport.on('GET app-config', (_) => apiError('MAINTENANCE', 503));
      await block(tester, h);
      await tester.tap(find.text('إعادة المحاولة'));
      await real(tester);
      // صيانة ما زالت: الغطاء باقٍ وزره حي، ولا دوران بلا نهاية.
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      h.transport.on(
        'GET app-config',
        (_) => throw http.ClientException('انقطع'),
      );
      await tester.tap(find.text('إعادة المحاولة'));
      await real(tester);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
    });

    testWidgets('K6 خرج ثم دخل فوراً: الغلاف يُفتح ولا يعود إلى الدخول', (
      tester,
    ) async {
      final h = await openAt(tester, '/notifications');
      h.transport.onData('POST auth/logout', {});
      unawaited(h.container.signOut());
      await real(tester);
      expect(h.container.session.hasSession, isFalse);
      unawaited(
        h.container.session
            .adopt(SessionTokens.fromJson(sessionPayload(access: 'n')))
            .then((_) => h.container.launch.onSignedIn()),
      );
      await real(tester);
      expect(h.container.launch.state.runtimeType.toString(), 'LaunchReady');
      expect(h.container.session.accessToken, 'n');
      expect(find.byType(LaunchGateScreen), findsNothing);
    });
  });
}
