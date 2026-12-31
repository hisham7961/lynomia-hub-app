/// الدخول في v1.5.0: السياسة تقول ما المطلوب وأين، و`details.reason` يحسم،
/// وكم بقي من رموز الاسترداد، وأين الحساب مفتوح. الردود من الخادم v2.650.0.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/app.dart';
import 'package:lynomia_hub_app/app/bootstrap/launch_controller.dart';
import 'package:lynomia_hub_app/features/auth/login_screen.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart' show squeeze;
import 'rtl_app_test.dart' show wireAuthenticatedRoutes;
import 'screens_test.dart' show openAt;

const _login = 'POST auth/login', _verify = 'POST auth/mfa/verify';

Map<String, dynamic> _fix(String name) =>
    jsonDecode(File('test/fixtures/auth/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// تحدي الخادم بمهلة من وقت الاختبار.
http.Response _challenge(Duration left) {
  final d = _fix('mfa_v15');
  (d['details'] as Map)['expires_at'] = DateTime.now()
      .add(left)
      .toIso8601String();
  return rawJson(d, 401);
}

Future<TestHarness> _app(
  WidgetTester tester,
  ScriptHandler login, {
  ScriptHandler? verify,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  final h = TestHarness.create();
  addTearDown(h.dispose);
  wireAuthenticatedRoutes(h);
  h.transport.on(_login, login);
  if (verify != null) h.transport.on(_verify, verify);
  await tester.pumpWidget(
    LynomiaApp(container: h.container, listenAppLinks: false),
  );
  await tester.pumpAndSettle();
  return h;
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).first, 'a@example.com');
  await tester.enterText(find.byType(TextFormField).last, 'Secret!1');
  await _tap(tester, find.text('تسجيل الدخول'));
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _code(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextFormField), code);
  await _tap(tester, find.text('تأكيد'));
}

final _expired = find.textContaining('انتهت مهلة التحدي');
final _openWeb = find.text('افتح Hub على الويب');

void main() {
  testWidgets('كلمة مؤقتة: يقول ما المطلوب وأين، ولا يطلب تصعيداً', (
    tester,
  ) async {
    await _app(tester, (_) => rawJson(_fix('policy_password'), 428));
    await _signIn(tester);
    expect(find.textContaining('كلمة مرور مؤقتة'), findsOneWidget);
    expect(find.textContaining('على الويب، ثم ادخل هنا'), findsOneWidget);
    expect(_openWeb, findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    // المؤقتة لا تبقى في الخانة: القادمة غيرها.
    expect(find.text('Secret!1'), findsNothing);
    expect(find.text('a@example.com'), findsOneWidget);
  });

  testWidgets('السياسة بعد الرمز: يعود إلى الدخول، والتحدي استُهلك', (
    tester,
  ) async {
    await _app(
      tester,
      (_) => _challenge(const Duration(minutes: 5)),
      verify: (_) => rawJson(_fix('policy_password'), 428),
    );
    await _signIn(tester);
    await _code(tester, '123456');
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(_openWeb, findsOneWidget);
  });

  testWidgets('خطوتان مشروطتان، وسياسة لا يعرفها هذا الإصدار', (tester) async {
    var policy = 'auth.2fa_required_priv';
    await _app(
      tester,
      (_) => apiError(
        'STEP_UP_REQUIRED',
        428,
        message: 'رسالة الخادم',
        details: {'policy': policy},
      ),
    );
    await _signIn(tester);
    expect(find.textContaining('فعّله من Hub على الويب'), findsOneWidget);
    policy = 'شيء جديد';
    await _signIn(tester);
    expect(find.text('رسالة الخادم'), findsOneWidget);
    expect(_openWeb, findsOneWidget);
  });

  testWidgets('السياسة عند التجديد: تنهي الجلسة إلى الدخول بلا حوار تصعيد', (
    tester,
  ) async {
    final h = TestHarness.create();
    addTearDown(h.dispose);
    await h.seedSession();
    wireAuthenticatedRoutes(h);
    h.transport
      ..on('GET bootstrap', (_) => apiError('UNAUTHENTICATED', 401))
      ..on('POST auth/refresh', (_) => rawJson(_fix('policy_password'), 428));
    await tester.pumpWidget(
      LynomiaApp(container: h.container, listenAppLinks: false),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(h.container.launch.state, isA<LaunchLoggedOut>());
    expect(h.container.session.hasSession, isFalse);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('السبب يحسم: رمز خاطئ يبقى ولو تقدمت ساعة الجهاز', (
    tester,
  ) async {
    await _app(
      tester,
      (_) => _challenge(const Duration(minutes: -3)),
      verify: (_) => rawJson(_fix('mfa_v15_wrong'), 401),
    );
    await _signIn(tester);
    await _code(tester, '123456');
    expect(_expired, findsNothing);
    expect(find.textContaining('جرّب الرمز الحالي'), findsOneWidget);
  });

  testWidgets('والمنتهي يعود ولو بقيت مهلته بساعة الجهاز', (tester) async {
    await _app(
      tester,
      (_) => _challenge(const Duration(minutes: 5)),
      verify: (_) => rawJson(_fix('mfa_v15_expired'), 401),
    );
    await _signIn(tester);
    await _code(tester, '123456');
    expect(_expired, findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  for (final (left, says) in [
    (7, 'بقي لك 7 رموز استرداد.'),
    (0, 'كان هذا آخر رمز استرداد'),
    (null, null),
  ]) {
    testWidgets('كم بقي من الرموز: $left', (tester) async {
      await _app(
        tester,
        (_) => _challenge(const Duration(minutes: 5)),
        verify: (_) => okData({...sessionPayload(), 'recovery_left': left}),
      );
      await _signIn(tester);
      await _code(tester, '123456');
      expect(find.byType(LoginScreen), findsNothing);
      expect(
        find.textContaining(says ?? 'استرداد'),
        says == null ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('أين حسابك مفتوح: الطراز والنظام والعنوان ومتى، وأين الباقي', (
    tester,
  ) async {
    final rows = _fix('sessions')['data'] as Map<String, dynamic>;
    await openAt(
      tester,
      '/account/sessions',
      wire: (t) => t.onData('GET auth/sessions', rows),
    );
    expect(find.text('أين حسابك مفتوح'), findsOneWidget);
    expect(find.text('Google Pixel 9'), findsNWidgets(2));
    expect(find.textContaining('Android 16'), findsNWidgets(2));
    expect(find.textContaining('127.0.0.1'), findsNWidgets(2));
    expect(find.textContaining('المتصفحات المفتوحة بحسابك'), findsOneWidget);
    for (final locale in ['ar', 'en']) {
      await squeeze(tester, locale: locale);
    }
  });

  testWidgets('وجلسة لا يُعرف جهازها تُسمى بمنصتها بلا حقول مختلقة', (
    tester,
  ) async {
    await openAt(
      tester,
      '/account/sessions',
      wire: (t) => t.onData('GET auth/sessions', {
        'sessions': [
          {'id': 'x', 'platform': 'ios', 'active': true},
        ],
      }),
    );
    expect(find.text('iPhone / iPad'), findsOneWidget);
    expect(find.textContaining('null'), findsNothing);
    expect(find.textContaining('العنوان'), findsNothing);
  });
}
