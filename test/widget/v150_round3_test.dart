/// مراجعة 3e12300: كل اختبار هنا سقط قبل إصلاحه.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/ui/async_view.dart';
import 'package:lynomia_hub_app/design/widgets.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';
import 'screens_test.dart' show openAt;

/// [gate] يقرر لكل طلب: يمر الآن، أو ينتظر ما يعيده.
class _Gate extends http.BaseClient {
  _Gate(this.inner);

  final ScriptedHttpClient inner;
  Future<void>? Function(http.BaseRequest r)? gate;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final wait = gate?.call(request);
    final r = await inner.send(request);
    if (wait != null) await wait;
    return r;
  }
}

class _SlowHarness implements TestHarness {
  _SlowHarness._(this._base, this.net, this.container);

  factory _SlowHarness() {
    final base = TestHarness.create();
    final net = _Gate(base.transport);
    return _SlowHarness._(
      base,
      net,
      AppContainer.custom(
        env: const AppEnv(
          kind: AppEnvKind.dev,
          apiBaseUrl: 'https://hub.test.local',
        ),
        transport: net,
        secureStore: base.secureStore,
        rootDir: base.tempDir,
        appInfo: base.container.api.appInfo,
      ),
    );
  }

  final TestHarness _base;
  final _Gate net;
  @override
  final AppContainer container;
  @override
  ScriptedHttpClient get transport => _base.transport;
  @override
  Future<void> seedSession() async {
    await _base.seedSession();
    await container.session.restore();
  }

  @override
  void dispose() => _base.dispose();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Never _offline(RecordedRequest r) => throw http.ClientException('انقطع', r.url);

void main() {
  group('رفض الاقتراح', () {
    const reject = 'ارفض الاقتراح';
    const post = 'POST ops/stock/followup/reject';
    http.Response stock(RecordedRequest r) {
      final q = r.url.queryParameters;
      return okData(
        fxData('stock')
          ..['companies'] = [
            {'key': 'co-a', 'label': 'الأولى'},
            {'key': 'co-b', 'label': 'الثانية'},
          ]
          ..['company'] = (q['company'] ?? '') == '' ? 'co-a' : q['company'],
      );
    }

    final ask = find.widgetWithText(TextButton, reject);
    final send = find.widgetWithText(FilledButton, reject);

    testWidgets('سبب كُتب لشركة لا يُعرض جاهزاً في رفض اقتراح شركة أخرى', (
      tester,
    ) async {
      final h = await openOps(
        tester,
        '/ops/stock',
        const {},
        wire: (t) => t
          ..on('GET ops/stock', stock)
          ..onData(post, {'rejected': true}),
      );
      await tapOn(tester, ask);
      await tester.enterText(find.byType(TextField).last, 'سبب الأولى');
      await tester.pump();
      await tapOn(tester, send);
      expect(h.transport.sent(post).single.jsonBody['company'], 'co-a');
      await tapOn(tester, find.text('الأولى'));
      await tapOn(tester, find.text('الثانية'));
      await tapOn(tester, ask);
      expect(
        tester.widget<TextField>(find.byType(TextField).last).controller!.text,
        isEmpty,
      );
    });

    testWidgets('رد شركة وصل والورقة مفتوحة: الرفض لمن فُتحت له', (
      tester,
    ) async {
      final h = _SlowHarness();
      final wait = Completer<void>();
      h.net.gate = (r) =>
          r.method == 'GET' && r.url.queryParameters['company'] == 'co-b'
          ? wait.future
          : null;
      await openOps(
        tester,
        '/ops/stock',
        const {},
        harness: h,
        wire: (t) => t
          ..on('GET ops/stock', stock)
          ..onData(post, {'rejected': true}),
      );
      await tapOn(tester, find.text('الأولى'));
      await tapOn(tester, find.text('الثانية'));
      expect(find.text('الأولى'), findsOneWidget, reason: 'المعروض الأولى');
      await tapOn(tester, ask);
      await tester.enterText(find.byType(TextField).last, 'سبب الأولى');
      wait.complete();
      await tester.pumpAndSettle();
      await tapOn(tester, send);
      final sent = h.transport.sent(post);
      expect(
        sent.where((r) => r.jsonBody['company'] == 'co-b'),
        isEmpty,
        reason: 'لا يُرفض اقتراح لم يُقرأ',
      );
    });
  });

  testWidgets('رد وصل ولم يُعرض لا يصير مرشح القائمة المعروضة', (tester) async {
    final h = _SlowHarness();
    await openOps(
      tester,
      '/ops/compliance?tab=duties',
      const {},
      harness: h,
      wire: (t) => t.on(
        'GET ops/compliance',
        (_) => okData(fxData('dg_board')..['pages'] = 2),
      ),
    );
    final first = Completer<void>(), second = Completer<void>();
    var n = 0;
    h.net.gate = (r) => r.url.queryParameters['state'] == 'late'
        ? (n++ == 0 ? first.future : second.future)
        : null;
    final chips = find.byType(FilterChips<String>);
    await tapOn(
      tester,
      find.descendant(of: chips, matching: has('متأخر')).first,
    );
    // المرشح بطيء، فسحب القارئ للتحديث، ثم انقطع ما سحبه.
    unawaited(
      tester
          .state<LoadViewState<dynamic>>(
            find.byWidgetPredicate((w) => w is LoadView),
          )
          .reload(),
    );
    await tester.pump();
    expect(n, 2);
    first.complete();
    await tester.pump();
    second.completeError(http.ClientException('انقطع'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilterChips<String>>(chips).value,
      '',
      reason: 'المعروض ما زال القائمة كلها',
    );
  });

  group('ماذا لو', () {
    Finder lever(String k) => find.byKey(ValueKey('lever-$k'));
    String said(WidgetTester t, String k) =>
        t.widget<TextField>(lever(k)).controller!.text;
    http.Response answer(RecordedRequest r) {
      final q = r.url.queryParameters;
      final d = fxData('outlook');
      final price = num.tryParse(q['price'] ?? '') ?? 0;
      // كما يرد `Outlook::levers`: مقبض مردود يُسقطها كلها بسببه.
      final bad = price.abs() > 90;
      String of(String k) => bad || (q[k] ?? '') == '' ? '0' : q[k]!;
      d['levers'] = {
        'sales': of('sales'),
        'price': of('price'),
        'delay': 0,
        'expense': of('expense'),
        'once': false,
      };
      d['lever_error'] = bad ? 'النسبةُ بين -90% و90%' : null;
      return okData(d);
    }

    Future<void> go(WidgetTester t) =>
        tapOn(t, find.widgetWithText(FilledButton, 'احسب التجربة'));

    testWidgets('مقبض مردود لا يمحو ما كُتب في غيره', (tester) async {
      await openOps(
        tester,
        '/ops/outlook',
        const {},
        wire: (t) => t.on('GET ops/outlook', answer),
      );
      await tester.enterText(lever('sales'), '-10');
      await go(tester);
      await tester.enterText(lever('price'), '500');
      await go(tester);
      expect(has('90%'), findsWidgets, reason: 'قيل سبب الرد');
      expect(said(tester, 'price'), '500');
      expect(said(tester, 'sales'), '-10');
    });

    testWidgets('رد التجربة السابقة لا يمحو ما كُتب بعد إرسالها', (
      tester,
    ) async {
      final h = _SlowHarness();
      final wait = Completer<void>();
      h.net.gate = (r) =>
          r.url.queryParameters['sales'] == '-10' ? wait.future : null;
      await openOps(
        tester,
        '/ops/outlook',
        const {},
        harness: h,
        wire: (t) => t.on('GET ops/outlook', answer),
      );
      await tester.enterText(lever('sales'), '-10');
      await go(tester);
      await tester.enterText(lever('sales'), '-20');
      wait.complete();
      await tester.pumpAndSettle();
      expect(said(tester, 'sales'), '-20');
    });
  });

  group('حفظ قنوات الإشعارات', () {
    const why = 'تعذر حفظ القنوات الآن';
    int row(String key) => (fxData('prefs2')['notify']['types'] as List)
        .indexWhere((t) => (t as Map)['key'] == key);
    Finder chip(String label) =>
        find.widgetWithText(FilterChip, label).at(row('dm'));
    void wire(ScriptedHttpClient t) {
      final server = fxData('prefs2');
      for (final c in server['notify']['channels'] as List) {
        (c as Map)['closed'] = null;
      }
      var n = 0;
      t
        ..on('GET prefs', (_) => okData(server))
        ..on('PUT prefs', (r) {
          if (n++ == 0) return apiError('VALIDATION_FAILED', 422, message: why);
          for (final x in server['notify']['types'] as List) {
            if ((x as Map)['key'] == 'dm') {
              x['on'] = (r.jsonBody['channels'] as Map)['dm'];
            }
          }
          return okData(server);
        });
    }

    Future<void> sheet(WidgetTester tester) async {
      await tester.tap(find.byTooltip('ما الذي يصلك').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(chip('البريد'));
      await tester.pumpAndSettle();
    }

    testWidgets('رُفض الأول وقُبل الثاني: الرفض يُقال', (tester) async {
      final h = _SlowHarness();
      await openAt(tester, '/notifications', harness: h, wire: wire);
      await sheet(tester);
      final wait = Completer<void>();
      var n = 0;
      h.net.gate = (r) => r.method == 'PUT' && n++ == 0 ? wait.future : null;
      await tester.tap(chip('تلجرام'));
      await tester.pump();
      await tester.tap(chip('البريد'));
      await tester.pump();
      wait.complete();
      await tester.pumpAndSettle();
      expect(h.transport.sent('PUT prefs'), hasLength(2));
      expect(has(why), findsWidgets);
    });

    testWidgets('رُفض الحفظ بعد إغلاق الورقة: الرفض يُقال', (tester) async {
      final h = _SlowHarness();
      await openAt(tester, '/notifications', harness: h, wire: wire);
      await sheet(tester);
      final wait = Completer<void>();
      h.net.gate = (r) => r.method == 'PUT' ? wait.future : null;
      await tester.tap(chip('تلجرام'));
      await tester.pump();
      Navigator.of(tester.element(chip('تلجرام'))).pop();
      await tester.pumpAndSettle();
      wait.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      final seen = has(why).evaluate().length;
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(seen, 1);
    });
  });

  testWidgets('حفظان ثم خروج من الشاشة: الثاني يصل', (tester) async {
    final h = _SlowHarness();
    final server = fxData('prefs2');
    for (final c in server['notify']['channels'] as List) {
      (c as Map)['closed'] = null;
    }
    await openAt(
      tester,
      '/notifications',
      harness: h,
      wire: (t) => t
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
    h.net.gate = (r) => r.method == 'PUT' ? wait.future : null;
    await tester.tap(chip('تلجرام'));
    await tester.pump();
    await tester.tap(chip('البريد'));
    await tester.pump();
    final nav = tester.element(chip('تلجرام'));
    final router = GoRouter.of(nav);
    Navigator.of(nav).pop();
    await tester.pumpAndSettle();
    router.go('/');
    await tester.pumpAndSettle();
    wait.complete();
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(h.transport.sent('PUT prefs'), hasLength(2));
  });

  testWidgets('من توقف بلا «أيام الصمت» في الرد: لا يُقال صفر', (tester) async {
    final d = fxData('customers_lapsed');
    for (final x in d['items'] as List) {
      (x as Map).remove('silent');
    }
    // الرابط كما تبنيه الشاشة: `list` لا `kind`.
    await openOps(
      tester,
      '/ops/customers/list?company=co-a&list=lapsed',
      const {},
      wire: (t) => t.onData('GET ops/customers/list', d),
    );
    expect(find.text('0 يوم'), findsNothing);
  });

  testWidgets('وافق على خطوته وتعذرت القراءة بعدها: لا يوافق ثانية', (
    tester,
  ) async {
    final h = await openOps(
      tester,
      '/approvals/a1',
      {'approvals/a1': 'approval_turn'},
      wire: (t) => t.on('POST approvals/a1/approve', (_) {
        t.on('GET approvals/a1', _offline);
        return fx('approval_step');
      }),
    );
    final approve = find.widgetWithText(FilledButton, 'اعتماد');
    await tapOn(tester, approve);
    expect(has('وافقت على خطوتك'), findsOneWidget);
    if (approve.evaluate().isNotEmpty) await tapOn(tester, approve);
    expect(h.transport.sent('POST approvals/a1/approve'), hasLength(1));
  });
}
