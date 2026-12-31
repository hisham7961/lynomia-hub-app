/// رسوم القوائم تحت القائمة نفسها: من تقريرها، ولفترتها وشركتها وحدهما، وغيابها
/// لا يمس القائمة. وأعمدة النقد الأسبوعية: قيمة كل أسبوع كما أرسلها الخادم.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/design/theme.dart';
import 'package:lynomia_hub_app/design/viz.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

const _river = 'من أين جاء المالُ وأين ذهب؟';

/// رد القائمة كما التُقط من الخادم، لشركة التقرير [report] وأيامه.
Map<String, dynamic> _statement(String kind, Map<String, dynamic> report) {
  final r = report['report'] as Map;
  for (final line in File('test/fixtures/v2639.jsonl').readAsLinesSync()) {
    final x = jsonDecode(line) as Map;
    if (x['p'] != 'ops/books/statement/$kind' || x['s'] != 200) continue;
    final d = (x['b'] as Map)['data'] as Map<String, dynamic>;
    if ((d['statement'] as Map)['state'] != 'ok') continue;
    (d['filters'] as Map)['company'] = (r['company'] as Map)['id'];
    return d;
  }
  throw StateError(kind);
}

void main() {
  for (final (kind, question) in [
    ('profit', _river),
    ('cashflow', 'ما الذي نقل النقدَ من رصيدٍ إلى رصيد؟'),
    ('balance', 'ممَّ مُوّلت الأصول، وهل يتساوى الجانبان؟'),
  ]) {
    testWidgets('$kind: رسومها تحتها بسؤالها، وبالفترة نفسها', (tester) async {
      final r = fxData('report_$kind');
      final h = await openOps(
        tester,
        '/ops/books/statement/$kind',
        const {},
        wire: (t) => t
          ..onData('GET ops/books/statement/$kind', _statement(kind, r))
          ..onData('GET ops/reports/run/$kind', r),
      );
      expect(has(question), findsOneWidget);
      final q = h.transport
          .sent('GET ops/reports/run/$kind')
          .single
          .url
          .queryParameters;
      expect(q['from'], '2026-05-01');
      expect(q['to'], '2026-05-31');
      expect(q['company'], ((r['report'] as Map)['company'] as Map)['id']);
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });
  }

  testWidgets('رسم لأيام غير أيام القائمة أو لشركة غيرها لا يُعرض', (
    tester,
  ) async {
    for (final spoil in <void Function(Map r)>[
      (r) => (r['period'] as Map)['to'] = '2026-05-30',
      (r) => (r['company'] as Map)['id'] = 'other',
    ]) {
      final r = fxData('report_profit');
      final s = _statement('profit', r);
      spoil(r['report'] as Map);
      await openOps(
        tester,
        '/ops/books/statement/profit',
        const {},
        wire: (t) => t
          ..onData('GET ops/books/statement/profit', s)
          ..onData('GET ops/reports/run/profit', r),
      );
      expect(has('إيراد الدفاتر'), findsWidgets);
      expect(has(_river), findsNothing);
    }
  });

  testWidgets('تقرير لا يُفتح لا يُقال عنه شيء، وعطله يُقال ويُعاد', (
    tester,
  ) async {
    final r = fxData('report_profit');
    var status = 404;
    await openOps(
      tester,
      '/ops/books/statement/profit',
      const {},
      wire: (t) => t
        ..onData('GET ops/books/statement/profit', _statement('profit', r))
        ..on(
          'GET ops/reports/run/profit',
          (_) => switch (status) {
            200 => okData(r),
            404 => apiError('RESOURCE_NOT_FOUND', 404, message: 'x'),
            _ => apiError('SERVER_ERROR', 500, message: 'x'),
          },
        ),
    );
    expect(has('إيراد الدفاتر'), findsWidgets);
    expect(has('تعذّر رسم'), findsNothing);
    status = 500;
    tester
        .state<RefreshIndicatorState>(find.byType(RefreshIndicator).last)
        .show();
    await tester.pumpAndSettle();
    expect(has('تعذّر رسم هذه القائمة'), findsOneWidget);
    expect(has('إيراد الدفاتر'), findsWidgets);
    status = 200;
    await tapOn(tester, find.text('إعادة المحاولة'));
    expect(has('تعذّر رسم'), findsNothing);
    expect(has(_river), findsOneWidget);
  });

  testWidgets('ميزان المراجعة لا رسم له فلا يُسأل عنه', (tester) async {
    final h = await openOps(
      tester,
      '/ops/books/statement/trial',
      const {},
      wire: (t) => t.onData(
        'GET ops/books/statement/trial',
        _statement('trial', fxData('report_trial')),
      ),
    );
    expect(h.transport.sent('GET ops/reports/run/trial'), isEmpty);
  });

  testWidgets('أعمدة القدر: آخرها معروض، واللمس يقول غيره، والسالب تحت الصفر', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: lynTheme(Brightness.light),
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: LevelBars([(10, 'أ: 10'), (-5, 'ب: -5'), (0, 'ج: 0')]),
            ),
          ),
        ),
      ),
    );
    expect(find.text('ج: 0'), findsOneWidget);
    final bars = find.descendant(
      of: find.byType(LevelBars),
      matching: find.byType(DecoratedBox),
    );
    // الصفر لا عمود له.
    expect(bars, findsNWidgets(2));
    final up = tester.getRect(bars.at(0)), down = tester.getRect(bars.at(1));
    expect(up.bottom, moreOrLessEquals(down.top));
    expect(up.height, moreOrLessEquals(down.height * 2));
    await tester.tapAt(Offset(down.center.dx, up.center.dy));
    await tester.pump();
    expect(find.text('ب: -5'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('أ: 10؛ ب: -5؛ ج: 0')), findsOneWidget);
  });
}
