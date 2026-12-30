/// الدخول برمز استرداد: لمن بقي له رمز وحده، يُرسل في `code`، ولا يُحفظ ولا
/// يُسجَّل. الردود بشكل الخادم الفعلي من `test/fixtures/auth`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/app.dart';
import 'package:lynomia_hub_app/core/auth/recovery_code.dart';
import 'package:lynomia_hub_app/features/auth/login_screen.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart' show squeeze;
import 'rtl_app_test.dart' show wireAuthenticatedRoutes;

const _verify = 'POST auth/mfa/verify';
const _typed = 'k7m2q9xhtb', _shown = 'K7M2Q-9XHTB';

/// رد محفوظ من الخادم. ومهلة التحدي من وقت الاختبار لا من وقت التقاطه.
http.Response _auth(String name, int status, {Duration? left}) {
  final d = jsonDecode(
    File('test/fixtures/auth/$name.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  if (left != null) {
    (d['details'] as Map)['expires_at'] = DateTime.now()
        .add(left)
        .toIso8601String();
  }
  return rawJson(d, status);
}

final _noPhone = find.text('ليس معي الهاتف');
final _recovery = find.widgetWithText(TextFormField, 'رمز استرداد من قائمتك');
final _code = find.widgetWithText(TextFormField, 'رمز التحقق');
final _expired = find.textContaining('انتهت مهلة التحدي');

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// كلمة المرور صحيحة، والخادم يطلب الرمز بالطرق التي في [login].
Future<TestHarness> _challenged(
  WidgetTester tester,
  String login, {
  Duration left = const Duration(minutes: 5),
  ScriptHandler? verify,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  final h = TestHarness.create();
  addTearDown(h.dispose);
  wireAuthenticatedRoutes(h);
  h.transport
    ..on('POST auth/login', (_) => _auth(login, 401, left: left))
    ..on(_verify, verify ?? (_) => okData(sessionPayload()));
  await tester.pumpWidget(
    LynomiaApp(container: h.container, listenAppLinks: false),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).first, 'a@example.com');
  await tester.enterText(find.byType(TextFormField).last, 'Secret!1');
  await _tap(tester, find.text('تسجيل الدخول'));
  expect(find.text('التحقق بخطوتين'), findsOneWidget);
  return h;
}

Future<void> _enterRecovery(WidgetTester tester, String code) async {
  await tester.enterText(_recovery, code);
  await _tap(tester, find.text('دخول برمز الاسترداد'));
}

void main() {
  testWidgets('لا رمز استرداد له: رمز التطبيق وحده، ولا ذكر لغيره', (
    tester,
  ) async {
    final h = await _challenged(tester, 'mfa_totp');
    expect(_code, findsOneWidget);
    expect(_noPhone, findsNothing);
    expect(find.textContaining('استرداد'), findsNothing);
    await tester.enterText(_code, '123456');
    await _tap(tester, find.text('تأكيد'));
    expect(h.transport.sent(_verify).single.jsonBody['code'], '123456');
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('رمز التطبيق بلوحة أرقام عربية يصل بأرقامه', (tester) async {
    final h = await _challenged(tester, 'mfa_totp');
    await tester.enterText(_code, '١٢٣٤٥٦');
    await _tap(tester, find.text('تأكيد'));
    expect(h.transport.sent(_verify).single.jsonBody['code'], '123456');
  });

  testWidgets('بقي له رمز: يُكتب كيفما كُتب ويُرسل في code، ويدخل', (
    tester,
  ) async {
    final h = await _challenged(tester, 'mfa_recovery');
    expect(_recovery, findsNothing);
    await _tap(tester, _noPhone);
    expect(_code, findsNothing);
    expect(find.textContaining('كل رمز يعمل مرة واحدة'), findsOneWidget);
    await tester.enterText(_recovery, _typed);
    expect(find.text(_shown), findsOneWidget);
    await _tap(tester, find.text('دخول برمز الاسترداد'));
    expect(h.transport.sent(_verify).single.jsonBody, {
      'challenge_id': '85a97298-74cb-47d5-9b78-8bc40d4e2e1f',
      'code': _shown,
    });
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('رمز ناقص لا يُرسل، والخطأ يزول حين يكتمل', (tester) async {
    final h = await _challenged(tester, 'mfa_recovery');
    await _tap(tester, _noPhone);
    await _enterRecovery(tester, 'k7m2q9');
    expect(find.text('الرمز عشر خانات'), findsOneWidget);
    expect(h.transport.sent(_verify), isEmpty);
    await tester.enterText(_recovery, _typed);
    await tester.pump();
    expect(find.text('الرمز عشر خانات'), findsNothing);
  });

  testWidgets('رمز خاطئ: يُقال له ما يخصه، ويبقى التحدي وخانته', (
    tester,
  ) async {
    var tries = 0;
    final h = await _challenged(
      tester,
      'mfa_recovery',
      verify: (_) => ++tries == 1
          ? _auth('mfa_recovery_wrong', 401)
          : okData(sessionPayload()),
    );
    await _tap(tester, _noPhone);
    await _enterRecovery(tester, 'AAAAA-AAAAA');
    expect(
      find.textContaining('هذا الرمز غير صحيح أو استُعمل من قبل'),
      findsOneWidget,
    );
    expect(find.textContaining('جرّب الرمز الحالي'), findsNothing);
    expect(find.text('AAAAA-AAAAA'), findsOneWidget);
    await _enterRecovery(tester, _typed);
    final sent = h.transport.sent(_verify);
    expect(sent.map((r) => r.jsonBody['challenge_id']).toSet(), hasLength(1));
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('العودة إلى رمز التطبيق تمحو ما كُتب', (tester) async {
    final h = await _challenged(tester, 'mfa_recovery');
    await _tap(tester, _noPhone);
    await tester.enterText(_recovery, _typed);
    await _tap(tester, find.text('استعمال رمز التطبيق'));
    expect(_code, findsOneWidget);
    await _tap(tester, _noPhone);
    expect(find.text(_shown), findsNothing);
    expect(h.transport.sent(_verify), isEmpty);
  });

  testWidgets('تحدٍّ انتهى: يعود إلى الدخول بسببه، ولا يبقى الرمز', (
    tester,
  ) async {
    await _challenged(
      tester,
      'mfa_recovery',
      verify: (_) => _auth('mfa_recovery_dead', 401),
    );
    await _tap(tester, _noPhone);
    await _enterRecovery(tester, _typed);
    expect(_expired, findsOneWidget);
    expect(_recovery, findsNothing);
    expect(find.text('a@example.com'), findsOneWidget);
    // دخول ثانٍ يبدأ من رمز التطبيق، وخانة الاسترداد خالية.
    await _tap(tester, find.text('تسجيل الدخول'));
    expect(_code, findsOneWidget);
    await _tap(tester, _noPhone);
    expect(find.text(_shown), findsNothing);
  });

  testWidgets('ومن لا رمز له: المهلة نفسها تعيده إلى الدخول', (tester) async {
    await _challenged(
      tester,
      'mfa_totp',
      left: const Duration(seconds: -1),
      verify: (_) => _auth('mfa_recovery_dead', 401),
    );
    await tester.enterText(_code, '123456');
    await _tap(tester, find.text('تأكيد'));
    expect(_expired, findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('حساب قُفل بالمحاولات: سببه من الخادم لا «انتهت المهلة»', (
    tester,
  ) async {
    await _challenged(
      tester,
      'mfa_recovery',
      verify: (_) => _auth('mfa_locked', 403),
    );
    await _tap(tester, _noPhone);
    await _enterRecovery(tester, _typed);
    expect(find.textContaining('الحساب مقفل مؤقتاً'), findsOneWidget);
    expect(_expired, findsNothing);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('محاولات متلاحقة: ينتظر في خانته، والتحدي حي', (tester) async {
    await _challenged(
      tester,
      'mfa_recovery',
      verify: (_) => _auth('mfa_throttled', 429),
    );
    await _tap(tester, _noPhone);
    await _enterRecovery(tester, _typed);
    expect(find.textContaining('محاولات كثيرة'), findsOneWidget);
    expect(_expired, findsNothing);
    expect(find.text(_shown), findsOneWidget);
  });

  testWidgets('بلا اتصال: لا يعاد إرساله من نفسه، ويبقى لإعادة المحاولة', (
    tester,
  ) async {
    var down = true;
    final h = await _challenged(
      tester,
      'mfa_recovery',
      verify: (r) => down
          ? throw http.ClientException('انقطع', r.url)
          : okData(sessionPayload()),
    );
    await _tap(tester, _noPhone);
    await _enterRecovery(tester, _typed);
    expect(h.transport.sent(_verify), hasLength(1));
    expect(find.textContaining('الاتصال'), findsOneWidget);
    expect(find.text(_shown), findsOneWidget);
    down = false;
    await _tap(tester, find.text('دخول برمز الاسترداد'));
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('لا يُحفظ ولا يُسجَّل، ولا تتعلمه لوحة المفاتيح', (tester) async {
    final lines = <String>[];
    final print = debugPrint;
    debugPrint = (m, {wrapWidth}) => lines.add('$m');
    try {
      var tries = 0;
      final h = await _challenged(
        tester,
        'mfa_recovery',
        verify: (_) => ++tries == 1
            ? _auth('mfa_recovery_wrong', 401)
            : okData(sessionPayload()),
      );
      await _tap(tester, _noPhone);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.enableIMEPersonalizedLearning, isFalse);
      expect(field.autofillHints, isNull);
      await _enterRecovery(tester, _typed);
      await _enterRecovery(tester, _typed);
      expect(find.byType(LoginScreen), findsNothing);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );

      final kept = [
        ...lines,
        ...h.secureStore.values.values,
        for (final f in h.tempDir.listSync(recursive: true).whereType<File>())
          latin1.decode(f.readAsBytesSync()),
      ].join('\n').toUpperCase();
      expect(lines.where((l) => l.contains('auth/mfa/verify')), hasLength(2));
      expect(kept, isNot(contains('K7M2Q')));
      expect(kept, isNot(contains('9XHTB')));
    } finally {
      debugPrint = print;
    }
  });

  group('الخانة', () {
    TextEditingValue format(String text, [int? at]) =>
        RecoveryCode.formatter.formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: at ?? text.length),
          ),
        );

    test('تضع الشرطة وحدها، وتقبل اللصق بمسافاته، ولا تزيد على عشر', () {
      expect(format('k7m2q').text, 'K7M2Q');
      expect(format('k7m2q9').text, 'K7M2Q-9');
      expect(format(' K7M2Q – 9XHTB\n').text, _shown);
      expect(format('K7M2Q9XHTBZZ').text, _shown);
      expect(format('رمز').text, '');
    });

    test('والمؤشر يبقى حيث يكتب صاحبه', () {
      expect(format('K7M2Q9').selection.baseOffset, 7);
      // محا خانة من وسط الرمز: يبقى مكانها لا يقفز إلى آخره.
      expect(format('K72Q-9XHTB', 2).selection.baseOffset, 2);
      expect(format('K72Q-9XHTB', 2).text, 'K72Q9-XHTB');
      // محا الشرطة وحدها: تعود، والمؤشر قبلها.
      expect(format('K7M2Q9XHTB', 5).selection.baseOffset, 5);
      expect(format('K7M2Q9XHTB', 5).text, _shown);
    });
  });

  for (final locale in ['ar', 'en']) {
    testWidgets('عرض 320 بنص مكبر · $locale', (tester) async {
      await _challenged(tester, 'mfa_recovery');
      await squeeze(tester, locale: locale);
      await _tap(
        tester,
        locale == 'ar' ? _noPhone : find.text('I don’t have my phone'),
      );
      expect(tester.takeException(), isNull);
      expect(
        Directionality.of(tester.element(find.byType(EditableText))),
        locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
    });
  }
}
