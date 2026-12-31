/// نسخ الخطة وفروقها وسبب إنهائها، وقرار محجوب أو محذوف، وقاعدة المؤشر،
/// والمبلغ بمنازل عملته. الردود من الخادم v2.650.0.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/features/modules/record_view.dart';
import 'package:lynomia_hub_app/features/ops/plans_screens.dart';

import '../fakes/ops_open.dart';

final _id = fxData('plan2')['id'] as String;
final _at = '/ops/plans/$_id', _get = 'ops/plans/$_id';

void main() {
  testWidgets('النسخ بأسبابها، والفرق والنسخة يفتحان', (tester) async {
    final h = await openOps(tester, _at, {
      _get: 'plan2',
      '$_get/versions/1': 'plan2_v1',
      '$_get/difference': 'plan2_diff',
    });
    expect(has('أُلغيت: بُدئت خطأً'), findsOneWidget);
    expect(has('لأن: تأخر ترخيصُ الفرع'), findsOneWidget);
    expect(has('تأخر 1 من 2'), findsWidgets);
    await tapOn(tester, find.text('ما الذي تغير عن النسخة 1'));
    expect(
      h.transport.sent('GET $_get/difference').single.url.queryParameters,
      {'to': '2'},
    );
    expect(has('أُجّل موعدُ «فتح فرع الجهراء»'), findsOneWidget);
    expect(has('كان: 654,321.5 د.ك'), findsOneWidget);
    expect(has('صار: 754,321.5 د.ك'), findsOneWidget);
    goBack(tester);
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('النسخة 1'));
    expect(find.byType(PlanVersionScreen), findsOneWidget);
    expect(has('المسؤول: قارئ'), findsOneWidget);
    expect(has('فريق توصيل خاص'), findsOneWidget);
  });

  testWidgets('المسودة تُسرد ولا تُفتح', (tester) async {
    final d = fxData('plan2');
    ((d['versions'] as List).first as Map)
      ..['state'] = 'draft'
      ..['state_label'] = 'مسودة'
      ..['cancelled_why'] = null
      ..['can_open'] = false;
    await openOps(tester, _at, const {}, wire: (t) => t.onData('GET $_get', d));
    await tapOn(tester, find.text('النسخة 3'));
    expect(find.byType(PlanVersionScreen), findsNothing);
  });

  testWidgets('المنتهية بسببها', (tester) async {
    await openOps(tester, _at, {_get: 'plan2_ended'});
    expect(has('السبب: اندمجت الشركةُ مع غيرها'), findsOneWidget);
  });

  testWidgets('قرار محجوب غير قرار حُذف غير مراجعة بلا قرار', (tester) async {
    final review = fxData('plan2_review_gone')['id'];
    for (final (fixture, said) in [
      ('plan2_review_hidden', 'قرار لا يظهر لحسابك'),
      ('plan2_review_gone', 'حُذف القرار الذي سُجل'),
    ]) {
      await openOps(tester, '$_at/reviews/$review', {
        '$_get/reviews/$review': fixture,
      });
      expect(has(said), findsOneWidget, reason: fixture);
    }
    final none = fxData('plan2_review_gone')..['decision_gone'] = false;
    await openOps(
      tester,
      '$_at/reviews/$review',
      const {},
      wire: (t) => t.onData('GET $_get/reviews/$review', none),
    );
    expect(has('لم يُسجل قرار'), findsOneWidget);
  });

  testWidgets('الشاشات ضيقة وبخط كبير وبالإنجليزية', (tester) async {
    for (final (path, get, f) in [
      (_at, _get, 'plan2'),
      ('$_at/versions/1', '$_get/versions/1', 'plan2_v1'),
      ('$_at/difference', '$_get/difference', 'plan2_diff'),
      ('/ops/kpis', 'ops/kpis', 'kpis'),
    ]) {
      await openOps(tester, path, {get: f});
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    }
  });

  testWidgets('المؤشر بقاعدته ونسختها ومصدرها، وبلا هدف لا يُكتب هدف', (
    tester,
  ) async {
    await openOps(tester, '/ops/kpis', {'ops/kpis': 'kpis'});
    expect(has('عدد سجلات المشاريع'), findsOneWidget);
    expect(has('القاعدة رقم 2، منذ'), findsOneWidget);
    expect(has('لم تتغير قاعدته'), findsOneWidget);
    expect(has('الهدف 10 مشروع'), findsOneWidget);
    expect(has('الهدف —'), findsNothing);
    expect(find.text('المشاريع'), findsOneWidget);

    final d = fxData('kpis');
    final rule = ((d['items'] as List).first as Map)['rule'] as Map;
    ((rule['sources'] as List).first as Map)['visible'] = false;
    await openOps(
      tester,
      '/ops/kpis',
      const {},
      wire: (t) => t.onData('GET ops/kpis', d),
    );
    expect(has('ولا يفتح لحسابك'), findsOneWidget);
  });

  test('المبلغ بمنازل عملته، ولا تُقرَّب خانة وصلت', () {
    expect(cash('1200.5', 'KWD'), '1,200.500');
    expect(cash('1200', 'د.ك'), '1,200.000');
    expect(cash('-7.1234', 'KWD'), '-7.1234');
    expect(cash('12.3', 'USD'), '12.30');
    expect(cash('12.345', 'USD'), '12.345');
    expect(cash('12.3', 'ريال'), '12.3');
    expect(cash('5', 'ر.ع'), '5.000');
    expect(cash('5', 'JPY'), '5');
    expect(cash('99999999999999999.125', 'KWD'), '99,999,999,999,999,999.125');
    expect(cash('•••', 'KWD'), '•••');
  });
}
