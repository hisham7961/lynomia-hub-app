/// «إلى أين نتجه»: لا متوقع بلا مداه وأساسه، والمحجوب يقول سببه، والتجربة تُحسب
/// ولا تُكتب، والمتابعة مهمة واحدة. الردود من الخادم v2.650.0.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/core/api/api_envelope.dart';
import 'package:lynomia_hub_app/design/range_chart.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

const _at = '/ops/outlook', _get = 'ops/outlook';

Future<TestHarness> _open(
  WidgetTester tester,
  String fixture, {
  void Function(ScriptedHttpClient t)? wire,
}) => openOps(tester, _at, {_get: fixture}, wire: wire);

void main() {
  testWidgets('المتوقع معه مداه وأساسه، والموازنة وما حصل', (tester) async {
    await _open(tester, 'outlook');
    expect(has('قد نصل وقد لا نصل'), findsOneWidget);
    // على البطاقة مختصر، والكامل بلمسه ولقارئ الشاشة.
    expect(find.bySemanticsLabel(RegExp('13,316.479')), findsOneWidget);
    await tapOn(tester, has('نحو \u206613.32\u2069 ألف'));
    expect(has('13,316.479'), findsWidgets);
    expect(has('12,869.123'), findsOneWidget);
    expect(has('متوقَّعٌ بطريقة'), findsOneWidget);
    expect(has('13,200.000'), findsOneWidget);
    expect(has('8,775.000'), findsOneWidget);
    // النقد: الجواب وأدنى نقطة والحد والرسمان بجدوليهما.
    expect(has('ينزل النقدُ عن الحدّ في الأسبوع 1'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('14,968.479')), findsWidgets);
    expect(find.byType(RangeChart), findsNWidgets(2));
    await tapOn(tester, find.text('الأرقام شهراً بشهر'));
    expect(has('1,305.000'), findsOneWidget);
    expect(has('لم يكتمل'), findsOneWidget);
    await tapOn(tester, find.text('الرصيد أسبوعاً بأسبوع'));
    await tapOn(tester, find.text('ما يدخل وما يخرج كل أسبوع'));
    await tapOn(tester, find.text('من أين كل رقم'));
    expect(has('75.125'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('متوقع بلا مدى يقول ذلك، ولا يُرسم له ظل', (tester) async {
    final d = fxData('outlook');
    (d['reach'] as Map)['year_end'] = {
      'expected': '12000.000',
      'low': null,
      'high': null,
      'reach': 'likely',
      'tries': 3,
    };
    for (final m in (d['reach'] as Map)['months'] as List) {
      ((m as Map)['total'] as Map)
        ..['low'] = null
        ..['high'] = null;
    }
    await openOps(tester, _at, const {}, wire: (t) => t.onData('GET $_get', d));
    expect(has('بلا مدى: المحاولات على هذا البعد 3'), findsOneWidget);
  });

  testWidgets('لا موازنة ولا تاريخ يكفي: السبب مكان الرقم', (tester) async {
    await _open(tester, 'outlook_young');
    expect(has('لا موازنةَ يُقاس عليها'), findsOneWidget);
    expect(has('لا توقع: عندنا 3 أشهر'), findsOneWidget);
    expect(find.text('نتوقع نهاية السنة'), findsNothing);
    expect(has('لا دفاترَ مستوردةً'), findsWidgets);
    expect(find.text('لا موازنة معتمدة لهذا الرقم'), findsOneWidget);
  });

  testWidgets('النقد المحجوب: سببه، ولا رقم منه ولا مقارنة', (tester) async {
    await _open(tester, 'outlook_cash_hidden');
    final why = (fxData('outlook_cash_hidden')['cash'] as Map)['reason'];
    expect(has('$why'), findsOneWidget);
    expect(find.byType(RangeChart), findsOneWidget);
    expect(find.text('الرصيد أسبوعاً بأسبوع'), findsNothing);
    expect(has('14,990'), findsNothing);
  });

  testWidgets('ومن ينقصه حق في مكوّن لا يُعرض له بعضه', (tester) async {
    await _open(tester, 'outlook_cash_part');
    expect(has('ولا يُعرض بعضُه'), findsOneWidget);
    expect(find.text('الرصيد أسبوعاً بأسبوع'), findsNothing);
  });

  testWidgets('ماذا لو: المقابض تُقرأ من الخادم ولا يُكتب شيء', (tester) async {
    var q = <String, String>{};
    final h = await openOps(
      tester,
      _at,
      const {},
      wire: (t) => t.on('GET $_get', (r) {
        q = r.url.queryParameters;
        return fx(q.containsKey('sales') ? 'outlook_trial' : 'outlook');
      }),
    );
    expect(has('لو:'), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('lever-sales')), '-١٠');
    await tester.enterText(find.byKey(const ValueKey('lever-delay')), '30');
    await tester.enterText(find.byKey(const ValueKey('lever-expense')), '٥٠٫٥');
    await tapOn(tester, find.text('احسب التجربة'));
    expect(q, {'sales': '-10', 'delay': '30', 'expense': '50.5'});
    expect(has('لو: كميّةُ ما يُباع'), findsOneWidget);
    // الأصل والتجربة متجاوران، ولكل منهما مداه.
    expect(has('13,316.479'), findsOneWidget);
    expect(has('نحو \u206613.32\u2069 ألف'), findsOneWidget);
    expect(has('12,862.331'), findsOneWidget);
    expect(has('12,459.711'), findsOneWidget);
    expect(has('13,759.277'), findsOneWidget);
    expect(h.transport.requests.where((r) => r.method != 'GET'), isEmpty);
    await tapOn(tester, find.text('عُد إلى الأصل'));
    expect(q, isEmpty);
    expect(has('لو:'), findsNothing);
  });

  testWidgets('مقبض لا يُقبل: السبب، وما كُتب يبقى', (tester) async {
    await _open(tester, 'outlook_lever');
    await tester.enterText(find.byKey(const ValueKey('lever-sales')), 'x');
    await tapOn(tester, find.text('احسب التجربة'));
    expect(has('لم تُحسب التجربة'), findsOneWidget);
    expect(find.text('x'), findsOneWidget);
    expect(has('لو:'), findsNothing);
  });

  testWidgets('المتابعة: المقترح يُعتمد بقرار، والخادم يعرف أي الحالين', (
    tester,
  ) async {
    var done = false;
    final h = await openOps(
      tester,
      _at,
      const {},
      wire: (t) => t
        ..on('GET $_get', (_) => fx(done ? 'outlook_after' : 'outlook'))
        ..on('POST $_get/followup', (_) {
          done = true;
          return fx('outlook_task', 201);
        }),
    );
    expect(has('اقترحها راصد النقد'), findsOneWidget);
    await tapOn(tester, find.text('راجعها واعتمدها'));
    await tapOn(tester, find.widgetWithText(FilledButton, 'أنشئ المهمة'));
    final sent = h.transport.sent('POST $_get/followup').single;
    expect(sent.jsonBody['of'], 'cash');
    expect(sent.jsonBody['company'], fxData('outlook')['company']);
    expect(has('اقترحها راصد النقد'), findsNothing);
    expect(find.text('راجعها واعتمدها'), findsNothing);
  });

  testWidgets('حال وعمل لا يعرفهما هذا الإصدار لا يسقطان الشاشة', (
    tester,
  ) async {
    final d = fxData('outlook');
    ((d['reach'] as Map)['year_end'] as Map)['reach'] = 'جديد';
    ((d['reach'] as Map)['so_far'] as Map)['standing'] = 'zz_new';
    (d['todo'] as List).add({'key': 'new_thing', 'amount': '5'});
    await openOps(tester, _at, const {}, wire: (t) => t.onData('GET $_get', d));
    // الرمز الآلي لا يُعرض، والفرق المكتوب بعده يبقى.
    expect(has('zz_new'), findsNothing);
    expect(has('25.000'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('الإشعار يفتحها على شركتها ورقمها', () {
    expect(
      screenPath({
        'name': 'outlook',
        'params': {'company': 'c1', 'basis': 'books.expense'},
      }),
      '/ops/outlook?company=c1&basis=books.expense',
    );
  });

  for (final locale in ['ar', 'en']) {
    testWidgets('عرض 320 بنص مكبر · $locale', (tester) async {
      await _open(tester, 'outlook_trial');
      await squeeze(tester, locale: locale);
    });
  }
}
