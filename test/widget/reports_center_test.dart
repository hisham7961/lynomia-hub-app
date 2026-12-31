/// مركز التقارير: أرقام الويب نفسها، والمجهول متقطع باسمه، ولكل رسم بديله
/// المكتوب، وما أُغلق لا يُفتح. الردود من الخادم v2.650.0.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/core/api/api_envelope.dart';
import 'package:lynomia_hub_app/design/money_charts.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

const _list = '/ops/reports', _profit = '/ops/reports/run/profit';
const _both = {'ops/reports': 'reports', 'ops/reports/saved': 'reports_saved'};

void main() {
  testWidgets('الدليل بأسئلته، والمحفوظ بموعده، والمغلق لا يُفتح', (
    tester,
  ) async {
    final h = await openOps(
      tester,
      _list,
      _both,
      wire: (t) =>
          t.onData('GET ops/reports/run/profit', fxData('report_profit')),
    );
    expect(has('كم ربحنا في الدفاتر'), findsOneWidget);
    expect(has('يوم 3 من كلِّ شهر الساعة 09:00'), findsOneWidget);
    expect(has('لم يعد يفتح لحسابك'), findsOneWidget);
    expect(has('يُفتح على الويب'), findsOneWidget);
    await tapOn(tester, find.text('ربح الشهر'));
    final asked = h.transport.sent('GET ops/reports/run/profit').single.url;
    expect(asked.queryParameters, containsPair('period', 'last_month'));
    expect(asked.queryParameters, containsPair('compare', 'previous'));
    expect(asked.queryParameters['company'], isNotEmpty);
  });

  testWidgets('السؤال بكلمات يذهب إلى الخادم ويرد أقربها', (tester) async {
    final h = await openOps(tester, _list, _both);
    h.transport.onData('GET ops/reports', fxData('reports_q'));
    await tester.enterText(find.byType(TextField), 'من لم يسدد لنا');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(
      h.transport.sent('GET ops/reports').last.url.queryParameters['q'],
      'من لم يسدد لنا',
    );
    expect(has('الأقرب إلى سؤالك'), findsOneWidget);
    expect(has('ربح الشهر'), findsNothing);
  });

  testWidgets('ما يصل من زميل يُعرض باسمه، وفشل المحفوظ لا يحجب الدليل', (
    tester,
  ) async {
    await openOps(tester, _list, const {
      'ops/reports': 'reports',
      'ops/reports/saved': 'reports_received',
    });
    expect(has('يصلني من زملائي'), findsOneWidget);
    await openOps(
      tester,
      _list,
      const {'ops/reports': 'reports'},
      wire: (t) => t.on(
        'GET ops/reports/saved',
        (_) => apiError('SERVER_ERROR', 500, message: 'x'),
      ),
    );
    expect(has('تعذرت قراءة تقاريرك المحفوظة'), findsOneWidget);
    expect(has('كم ربحنا في الدفاتر'), findsOneWidget);
  });

  testWidgets('حال الإرسال تُقال، والمجهولة كما وصلت', (tester) async {
    for (final (status, said) in [
      ('failed', 'تعذّر إرساله آخر مرة'),
      ('waiting', 'ينتظر اكتمال مصدره'),
      ('owner_lost', 'توقف إرساله'),
      ('held_by_moon', 'held_by_moon'),
    ]) {
      final d = fxData('reports_saved');
      for (final s in d['saved'] as List) {
        if ((s as Map)['schedule'] case final Map at) at['status'] = status;
      }
      await openOps(tester, _list, const {
        'ops/reports': 'reports',
      }, wire: (t) => t.onData('GET ops/reports/saved', d));
      expect(has(said), findsOneWidget, reason: status);
    }
  });

  testWidgets('قائمة الدخل: الرقم ومقارنته والرسوم وبدائلها والسطور خلفها', (
    tester,
  ) async {
    final h = await openOps(tester, _profit, const {
      'ops/reports/run/profit': 'report_profit',
      'ops/books/lines': 'lines',
    });
    expect(has('450.150'), findsWidgets);
    expect(has('-49.850'), findsWidgets);
    expect(find.byType(MoneyRiver), findsOneWidget);
    expect(find.byType(WalkBar), findsNWidgets(9));
    expect(has('ما دخل يساوي ما خرج وما بقي تماماً'), findsOneWidget);
    expect(has('حفظ التقرير وجدولته'), findsOneWidget);
    await tapOn(tester, find.text('الأجزاء جدولاً'));
    expect(has('أين ذهب'), findsWidgets);
    // الأعمدة كلها بعرض واحد، لها سطور تُفتح أو لا: وإلا اختلف المقياس.
    expect({
      for (final b in find.byType(WalkBar).evaluate())
        (b.renderObject! as RenderBox).size.width,
    }, hasLength(1));
    await tapOn(
      tester,
      find
          .ancestor(
            of: find.byType(WalkBar).at(1),
            matching: find.byType(InkWell),
          )
          .first,
    );
    final q = h.transport
        .sent('GET ops/books/lines')
        .single
        .url
        .queryParameters;
    expect(q['section'], 'cost_of_sales');
    expect(q['company'], isNotEmpty);
  });

  testWidgets('الخسارة رافد باسمها، والتكلفة المجهولة بلا قدر لا صفر', (
    tester,
  ) async {
    await openOps(tester, _profit, const {
      'ops/reports/run/profit': 'report_loss',
    });
    final r = tester.widget<MoneyRiver>(find.byType(MoneyRiver));
    expect(r.sources.last.kind, 'loss');
    final gone = r.branches.singleWhere((p) => p.kind == 'unknown');
    expect(gone.value, isNull);
    expect(gone.shown, 'غير معلوم');
    expect(has('بلا مقارنة'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is WalkBar && w.from == null),
      findsWidgets,
    );
  });

  testWidgets('حكم الخادم بالفرق يُعرض بنصه ولا يُصحح', (tester) async {
    final d = fxData('report_profit');
    (((d['report'] as Map)['charts'] as List)[1] as Map)['verdict'] = {
      'agrees': false,
      'difference': '0.001',
      'text': 'الخطواتُ لا تبلغ رقمَ النهاية، والفرقُ 0.001.',
    };
    await openOps(
      tester,
      _profit,
      const {},
      wire: (t) => t.onData('GET ops/reports/run/profit', d),
    );
    expect(has('والفرقُ 0.001'), findsOneWidget);
  });

  testWidgets('ناقص المصدر وبلا رقم: السبب مكان الرقم', (tester) async {
    final d = fxData('report_profit');
    (d['report'] as Map)
      ..['complete'] = false
      ..['gaps'] = ['لم يصل يوم 2026-05-30'];
    await openOps(
      tester,
      _profit,
      const {},
      wire: (t) => t.onData('GET ops/reports/run/profit', d),
    );
    expect(has('لم يصل كاملاً'), findsOneWidget);
    expect(has('لم يصل يوم'), findsOneWidget);
    (d['report'] as Map)
      ..['state'] = 'no_books'
      ..['reason'] = 'لا دفاتر مستوردة'
      ..['headline'] = null
      ..['charts'] = <Object>[];
    await openOps(
      tester,
      _profit,
      const {},
      wire: (t) => t.onData('GET ops/reports/run/profit', d),
    );
    expect(has('لا دفاتر مستوردة'), findsOneWidget);
    expect(has('450.150'), findsNothing);
    expect(has('التفصيل'), findsNothing);
  });

  testWidgets('المحجوب والمجهول كلاهما «غير موجود»', (tester) async {
    await openOps(
      tester,
      _profit,
      const {},
      wire: (t) =>
          t.on('GET ops/reports/run/profit', (_) => fx('report_404', 404)),
    );
    expect(find.byType(MoneyRiver), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('نوع رسم لا يعرفه هذا الإصدار لا يكسر التقرير', (tester) async {
    final d = fxData('report_profit');
    (((d['report'] as Map)['charts'] as List)[0] as Map)['type'] = 'spiral';
    await openOps(
      tester,
      _profit,
      const {},
      wire: (t) => t.onData('GET ops/reports/run/profit', d),
    );
    expect(find.byType(MoneyRiver), findsNothing);
    expect(find.byType(WalkBar), findsNWidgets(9));
  });

  for (final k in [
    'profit', 'balance', 'cashflow', 'trial', //
    'receivable', 'sales_confirmed', 'stock', 'customers',
  ]) {
    testWidgets('$k يُعرض ضيقاً وبخط كبير وبالإنجليزية', (tester) async {
      await openOps(tester, '/ops/reports/run/$k', {
        'ops/reports/run/$k': 'report_$k',
      });
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });
  }

  test('الإشعار يفتح التقرير بوسائطه', () {
    expect(
      screenPath({
        'name': 'report',
        'params': {'report': 'profit', 'period': 'last_month'},
      }),
      '/ops/reports/run/profit?period=last_month',
    );
  });
}
