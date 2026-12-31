/// حدود الخادم في خانات السبب: ما تَعِد به الخانة هو ما يقبله، بعدّه هو.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/design/widgets.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

void main() {
  test('الحركة محرف عند الخادم، والرمز المركب لا يُشطر', () {
    TextEditingValue type(int max, String to) => ServerLimit(max)
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: to));
    // خمسة أحرف بحركاتها عشرة محارف.
    expect(type(6, 'كَتَبَتَا').text, 'كَتَبَ');
    expect(type(2, 'أ👨‍👩‍👧').text, 'أ');
    expect(type(3, 'أبج').text, 'أبج');
  });

  for (final (button, act, fixture, max) in [
    ('رفض', 'رفض', 'approval_plain', 2000),
    ('سحب الطلب', 'سحب الطلب', 'approval_own', 500),
  ]) {
    testWidgets('$button: لا يُكتب فوق $max', (tester) async {
      final d = fxData(fixture);
      final a = (d['approval'] ?? d) as Map<String, dynamic>;
      if (max == 500) a['can_withdraw'] = true;
      final h = await openOps(
        tester,
        '/approvals/a1',
        const {},
        wire: (t) => t
          ..onData('GET approvals/a1', d)
          ..onData('POST approvals/a1/reject', {
            'code': 'rejected',
            'message': '',
          })
          ..onData('POST approvals/a1/withdraw', {
            'code': 'withdrawn',
            'message': '',
          }),
      );
      await tapOn(tester, find.widgetWithText(OutlinedButton, button).first);
      expect(find.text('0 / $max'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'بَ' * max);
      await tester.pump();
      expect(find.text('$max / $max'), findsOneWidget);
      await tapOn(tester, find.widgetWithText(FilledButton, act));
      final body = h.transport.requests
          .lastWhere((r) => r.method == 'POST')
          .jsonBody;
      expect((body['note'] as String).runes.length, max);
    });
  }

  testWidgets('سبب الاسترجاع: ثلاثة أحرف على الأقل، وتُقال', (tester) async {
    final d = fxData('approval_approved');
    ((d['approval'] ?? d) as Map)['can_take_back'] = true;
    await openOps(
      tester,
      '/approvals/a1',
      const {},
      wire: (t) => t.onData('GET approvals/a1', d),
    );
    await tapOn(tester, has('استرجاع').last);
    expect(find.text('ثلاثة أحرف على الأقل'), findsOneWidget);
    expect(find.text('0 / 2000'), findsOneWidget);
    FilledButton go() =>
        tester.widget<FilledButton>(find.byType(FilledButton).last);
    await tester.enterText(find.byType(TextField), 'لا ');
    await tester.pump();
    expect(go().onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'خطأ');
    await tester.pump();
    expect(go().onPressed, isNotNull);
  });

  testWidgets('رفض المتابعة: 290 كما يقبل الخادم', (tester) async {
    await openOps(tester, '/ops/stock', {'ops/stock': 'stock'});
    await tapOn(tester, find.text('ارفض الاقتراح').first);
    expect(find.text('0 / 290'), findsOneWidget);
  });

  testWidgets('سبب رفض الاقتراح يبقى حين يُرد', (tester) async {
    await openOps(
      tester,
      '/ops/stock',
      {'ops/stock': 'stock'},
      wire: (t) => t.on(
        'POST ops/stock/followup/reject',
        (_) => apiError('SERVER_ERROR', 500, message: 'x'),
      ),
    );
    await tapOn(tester, find.text('ارفض الاقتراح').first);
    await tester.enterText(find.byType(TextField).last, 'الطلب موسمي');
    await tapOn(
      tester,
      find.widgetWithText(FilledButton, 'ارفض الاقتراح').last,
    );
    await tapOn(tester, find.text('ارفض الاقتراح').first);
    expect(find.text('الطلب موسمي'), findsOneWidget);
  });
}
