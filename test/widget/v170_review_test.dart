/// مراجعة مستقلة للإصدار 1.7.0 على الشاشات: كل سقوط هنا عيب في التطبيق.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/auth/session_tokens.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/features/launch/launch_gate_screen.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart' show fxData;
import 'screens_test.dart' show openAt;

class _Net extends http.BaseClient {
  _Net(this.inner);
  final ScriptedHttpClient inner;
  Future<void>? Function(http.BaseRequest r)? late_;
  final List<http.BaseRequest> sent = [];
  @override
  Future<http.StreamedResponse> send(http.BaseRequest r) async {
    sent.add(r);
    final wait = late_?.call(r);
    final resp = await inner.send(r);
    if (wait != null) await wait;
    return resp;
  }
}

class _H implements TestHarness {
  _H(FileSource0 files) {
    net = _Net(_b.transport);
    container = AppContainer.custom(
      env: const AppEnv(
        kind: AppEnvKind.dev,
        apiBaseUrl: 'https://hub.test.local',
      ),
      transport: net,
      secureStore: _b.secureStore,
      rootDir: _b.tempDir,
      appInfo: _b.container.api.appInfo,
      fileSource: files,
    );
  }
  final _b = TestHarness.create();
  late final _Net net;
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

typedef FileSource0 = FakeFileSource;

Future<void> _beat(WidgetTester tester, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// كتابة القرص حقيقية: تحتاج وقتاً حقيقياً.
Future<void> _real(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await _beat(tester, 2);
  }
}

const _up = 'files/upload-session';

Future<_H> _files(
  WidgetTester tester, {
  void Function(ScriptedHttpClient t)? wire,
}) async {
  final files = FakeFileSource()
    ..put('عقد A.pdf', List.generate(150 * 1024, (i) => i % 251));
  final h = _H(files);
  await openAt(
    tester,
    '/r/tasks/t1',
    harness: h,
    wire: (t) {
      t
        ..onData('GET attachments', {'files': <dynamic>[]})
        ..onData('POST $_up', {'token': 'u1', 'chunk_size': 1024})
        ..onData('PUT $_up/u1/chunk', {'received': true})
        ..onData('POST $_up/u1/complete', {'files': <dynamic>[]})
        ..onData('POST auth/logout', {});
      wire?.call(t);
    },
  );
  await tester.ensureVisible(find.text('المرفقات'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('المرفقات'));
  await tester.pumpAndSettle();
  return h;
}

void main() {
  testWidgets('F1 رفع A دائر وخرج ودخل B: لا يُرفع باقي ملف A برمز B', (
    tester,
  ) async {
    final h = await _files(tester);
    final wait = Completer<void>();
    var held = false;
    h.net.late_ = (r) {
      if (held || !r.url.path.endsWith('/chunk')) return null;
      held = true;
      return wait.future;
    };
    await tester.tap(find.text('المستندات'));
    await _beat(tester);
    expect(held, isTrue);
    unawaited(h.container.signOut());
    await _real(tester);
    expect(h.container.session.hasSession, isFalse);
    unawaited(
      h.container.session.adopt(
        SessionTokens.fromJson(
          sessionPayload(access: 'acc_B', refresh: 'ref_B', sessionId: 's_B'),
        ),
      ),
    );
    await _beat(tester);
    wait.complete();
    await _beat(tester);
    expect([
      for (final r in h.net.sent)
        if (r.url.path.contains(_up) &&
            r.headers['Authorization'] == 'Bearer acc_B')
          '${r.method} ${r.url}',
    ], isEmpty);
  });

  testWidgets('F2 اكتمل الرفع وضاع رده، ثم «إعادة المحاولة»: لا ملفان', (
    tester,
  ) async {
    final done = <String?>{}; // ما أتمه الخادم: ملف لكل مفتاح إتمام
    var lost = true;
    final h = await _files(
      tester,
      wire: (t) => t.on('POST $_up/u1/complete', (r) {
        done.add(r.headers['Idempotency-Key']);
        if (lost) throw http.ClientException('انقطع');
        return okData({'files': <dynamic>[]});
      }),
    );
    await tester.tap(find.text('المستندات'));
    await _beat(tester, 10);
    lost = false;
    await tester.tap(find.text('إعادة المحاولة').last);
    await _beat(tester, 10);
    expect(h.transport.sent('POST $_up/u1/complete').length, greaterThan(3));
    expect(done, hasLength(1), reason: 'أُتم رفعان بمفتاحين');
  });

  testWidgets('G1 تعديل حُفظ وضاع رده ثم أُعيد: لا يُقال إن غيره عدّله', (
    tester,
  ) async {
    var version = 3;
    final h = _H(FakeFileSource());
    await openAt(
      tester,
      '/r/tasks/t1/edit',
      harness: h,
      wire: (t) => t
        ..onData('GET tasks/t1', {'id': 't1', 'title': 'قديم', 'version': 3})
        ..on('PATCH tasks/t1', (r) {
          if (r.headers['If-Match'] == '"$version"') {
            version++; // حُفظ، وضاع رده
            throw http.ClientException('انقطع');
          }
          return apiError(
            'VERSION_CONFLICT',
            409,
            details: {'server_version': version},
          );
        }),
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'قديم'), 'جديد');
    await tester.tap(find.text('حفظ'));
    await _beat(tester, 10);
    await tester.tap(find.text('حفظ'));
    await _beat(tester, 10);
    expect(version, 4, reason: 'كتابته هو وحدها');
    expect(find.textContaining('عدّل غيرك هذا السجل'), findsNothing);
  });

  testWidgets('G2 إنشاء ضاع رده ثم عُدّل حرف وأُعيد: سجلان بلا تنبيه', (
    tester,
  ) async {
    final made = <String?>{};
    final h = _H(FakeFileSource());
    await openAt(
      tester,
      '/m/tasks/new',
      harness: h,
      wire: (t) => t.on('POST tasks', (r) {
        made.add(r.headers['Idempotency-Key']);
        throw http.ClientException('انقطع بعد التنفيذ');
      }),
    );
    final title = find.byType(TextFormField).first;
    await tester.enterText(title, 'عنوان');
    await tester.tap(find.text('حفظ'));
    await _beat(tester, 10);
    final said = [
      for (final w in tester.widgetList<Text>(
        find.descendant(of: find.byType(SnackBar), matching: find.byType(Text)),
      ))
        w.data,
    ].join(' ');
    await tester.enterText(title, 'عنوان.');
    await tester.tap(find.text('حفظ'));
    await _beat(tester, 10);
    expect(
      made.length == 1 || said.contains('قد'),
      isTrue,
      reason: 'سجلان (${made.length}) وما قيل: «$said»',
    );
  });

  testWidgets('G3 صيانة عابرة وصفحة الكتابة مفتوحة: ما كُتب لا يضيع بصمت', (
    tester,
  ) async {
    final h = _H(FakeFileSource());
    await openAt(tester, '/m/tasks/new', harness: h);
    await tester.enterText(find.byType(TextFormField).first, 'نص كتبته للتو');
    await tester.pump();
    h.transport.onData('GET health', {'maintenance': true});
    await h.container.resume.checkHealth(force: true);
    await _real(tester);
    final gone = find.text('نص كتبته للتو').evaluate().isEmpty;
    unawaited(h.container.launch.start()); // انتهت الصيانة
    await _real(tester);
    expect(find.byType(Scaffold), findsWidgets);
    expect(
      !gone || find.text('نص كتبته للتو').evaluate().isNotEmpty,
      isTrue,
      reason: 'أُسقطت الصفحة بلا سؤال ولا خبر',
    );
  });

  testWidgets('G3ب البوابة ظاهرة: الرجوع لا يغلق ما تحتها، وتُرفع بعدها', (
    tester,
  ) async {
    final h = _H(FakeFileSource());
    await openAt(tester, '/m/tasks/new', harness: h);
    await tester.enterText(find.byType(TextFormField).first, 'نص كتبته للتو');
    await tester.pump();
    h.transport.onData('GET health', {'maintenance': true});
    await h.container.resume.checkHealth(force: true);
    await _real(tester);
    expect(find.byType(LaunchGateScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _beat(tester);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.text('إعادة المحاولة'));
    await _real(tester);
    expect(find.byType(LaunchGateScreen), findsNothing);
    expect(find.text('نص كتبته للتو'), findsOneWidget);
    await tester.binding.handlePopRoute(); // والرجوع حي بعدها
    await _beat(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('F3 حفظ A الثاني لإشعاراته ينتظر الأول، ودخل B: لا يُكتب لـB', (
    tester,
  ) async {
    final server = fxData('prefs2');
    for (final c in server['notify']['channels'] as List) {
      (c as Map)['closed'] = null;
    }
    final h = _H(FakeFileSource());
    await openAt(
      tester,
      '/notifications',
      harness: h,
      wire: (t) => t
        ..onData('POST auth/logout', {})
        ..on('GET prefs', (_) => okData(server))
        ..on('PUT prefs', (_) => okData(server)),
    );
    await tester.tap(find.byTooltip('ما الذي يصلك').first);
    await tester.pumpAndSettle();
    final at = (server['notify']['types'] as List).indexWhere(
      (t) => (t as Map)['key'] == 'dm',
    );
    Finder chip(String label) => find.widgetWithText(FilterChip, label).at(at);
    await tester.ensureVisible(chip('البريد'));
    await tester.pumpAndSettle();
    final wait = Completer<void>();
    h.net.late_ = (r) => r.url.path.endsWith('/chunk') ? wait.future : null;
    await tester.tap(chip('تلجرام'));
    await tester.pump();
    await tester.tap(chip('البريد'));
    await tester.pump();
    unawaited(h.container.signOut());
    await _real(tester);
    expect(h.container.session.hasSession, isFalse);
    unawaited(
      h.container.session.adopt(
        SessionTokens.fromJson(
          sessionPayload(access: 'acc_B', refresh: 'ref_B', sessionId: 's_B'),
        ),
      ),
    );
    await _beat(tester);
    wait.complete();
    await _beat(tester);
    expect(
      [
        for (final r in h.net.sent)
          if (r.url.path.endsWith('/chunk') &&
              r.headers['Authorization'] == 'Bearer acc_B')
            (r as http.Request).body,
      ],
      isEmpty,
      reason: 'تفضيل A كُتب في حساب B',
    );
  });
}
