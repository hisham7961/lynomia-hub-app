/// القواعد القانونية المعتمدة وتغيّر نصوصها: قراءة، والتنبيه ورقم النسخة
/// ظاهران في كل حال. ردود v2.659.0.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

typedef _Map = Map<String, dynamic>;

Future<TestHarness> _rules(WidgetTester tester, _Map d) => openOps(
  tester,
  '/ops/law/entities/e1/rules',
  const {},
  wire: (t) => t.onData('GET ops/law/entities/e1/rules', d),
);

Future<TestHarness> _changes(WidgetTester tester, _Map d) => openOps(
  tester,
  '/ops/law/changes',
  const {},
  wire: (t) => t.onData('GET ops/law/changes', d),
);

void main() {
  final rules = fxData('law_rules');
  final disclaimer = rules['disclaimer'] as String;

  testWidgets('كل حكم بنسخته وجواب الخادم، والتنبيه فوقها', (tester) async {
    await _rules(tester, rules);
    expect(find.text(disclaimer), findsOneWidget);
    for (final v in (rules['verdicts'] as List).cast<_Map>()) {
      expect(
        has('\u2066${v['rule']}\u2069، النسخة ${v['version']}')
                .evaluate()
                .length +
            has('${v['rule']}، النسخة ${v['version']}').evaluate().length,
        greaterThan(0),
        reason: '${v['rule']}',
      );
      expect(find.text(v['answer_label'] as String), findsWidgets);
    }
    final top = tester.getTopLeft(find.text(disclaimer)).dy;
    expect(top, lessThan(tester.getTopLeft(find.text('تنطبق').first).dy));
    expect(has('بُني على ما لم يُتحقَّق منه'), findsWidgets);
    await squeeze(tester);
    await squeeze(tester, locale: 'en');
  });

  testWidgets('التنبيه يبقى ظاهراً بعد التمرير إلى آخر القواعد', (
    tester,
  ) async {
    await _rules(tester, rules);
    tester.view.physicalSize = const Size(390, 800);
    await tester.pumpAndSettle();
    final at = tester.getTopLeft(find.text(disclaimer));
    await tester.drag(find.text('تنطبق').first, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text(disclaimer)), at);
    expect(find.text('شركة الواحة للتجارة ذ.م.م').hitTestable(), findsNothing);
  });

  testWidgets('قاعدة تحتاج نظراً: يُقال السبب', (tester) async {
    await _rules(tester, fxData('law_rules_waits'));
    expect(has('تحتاج نظراً: '), findsWidgets);
    expect(find.text(disclaimer), findsOneWidget);
  });

  testWidgets('لا قاعدة: لا يُقال إن لا شيء يلزم، والتنبيه باقٍ', (
    tester,
  ) async {
    await _rules(tester, {...rules, 'verdicts': <_Map>[]});
    expect(has('لا يعني هذا أن لا شيء يلزم'), findsOneWidget);
    expect(find.text(disclaimer), findsOneWidget);
  });

  testWidgets('لا يعرف: سبب الخادم وحده، ولا «لا قاعدة»', (tester) async {
    await _rules(tester, {
      ...rules,
      'unknown': 'لا تُعرف دولة تسجيله',
      'verdicts': <_Map>[],
    });
    expect(find.text('لا تُعرف دولة تسجيله'), findsOneWidget);
    expect(has('لا قاعدة معتمدة تسري'), findsNothing);
    expect(find.text(disclaimer), findsOneWidget);
  });

  testWidgets('رد بلا تنبيه أو بلا رقم نسخة لا يُعرض منه حكم', (tester) async {
    await _rules(tester, {...rules}..remove('disclaimer'));
    expect(find.text('تنطبق'), findsNothing);
  });

  testWidgets('حكم بلا رقم نسخة لا يُعرض', (tester) async {
    await _rules(tester, {
      ...rules,
      'verdicts': [
        for (final v in (rules['verdicts'] as List).cast<_Map>())
          {...v}..remove('version'),
      ],
    });
    expect(find.text('تنطبق'), findsNothing);
  });

  testWidgets('اليوم يصل إلى الخادم', (tester) async {
    final h = await openOps(
      tester,
      '/ops/law/entities/e1/rules?on=2027-03-10',
      {'ops/law/entities/e1/rules': 'law_rules'},
    );
    expect(
      h.transport
          .sent('GET ops/law/entities/e1/rules')
          .last
          .url
          .queryParameters,
      {'on': '2027-03-10'},
    );
  });

  testWidgets('التغيّر: ما ذهب وما يستند إليه، وقراءة فقط', (tester) async {
    await _changes(tester, fxData('law_changes'));
    expect(find.text('ما ذهب: 2'), findsOneWidget);
    expect(has('ما جدّ'), findsNothing);
    expect(find.text('تحتاج نظراً'), findsOneWidget);
    expect(has('في Hub على الويب'), findsOneWidget);
    expect(has('المعروض أقدم'), findsNothing);
    await tapOn(tester, find.text('ما ذهب: 2'));
    expect(has('سطرٌ تجريبيٌّ ثانٍ'), findsOneWidget);
    await squeeze(tester);
    await squeeze(tester, locale: 'en');
  });

  testWidgets('المنتظر أكثر مما وصل: يُقال كم عُرض', (tester) async {
    final d = fxData('law_changes');
    final x = (d['items'] as List).single as _Map;
    await _changes(tester, {
      'waiting': 70,
      'items': [
        {...x, 'removed_count': 9},
      ],
    });
    expect(find.text('المعروض أقدم 1 من 70.'), findsOneWidget);
    await tapOn(tester, find.text('ما ذهب: 9'));
    expect(find.text('حُفظ منها 2 من 9.'), findsOneWidget);
  });

  group('سُحبت الصلاحية والقواعد مفتوحة', () {
    const key = 'GET ops/law/entities/e1/rules';
    final gone = find.text('تنطبق');

    Future<TestHarness> open(
      WidgetTester tester,
      bool Function(String? on) allowed,
    ) => openOps(
      tester,
      '/ops/law/entities/e1/rules?on=2020-01-01',
      const {},
      wire: (t) => t.on(
        key,
        (r) => allowed(r.url.queryParameters['on'])
            ? fx('law_rules')
            : fx('law_rules_403', 403),
      ),
    );

    Future<void> pick(WidgetTester tester) async {
      await tapOn(tester, has('في 10 مارس'));
      await tapOn(tester, find.byType(TextButton).last);
    }

    testWidgets('التحديث المرفوض يمحو الأحكام', (tester) async {
      var ok = true;
      await open(tester, (_) => ok);
      expect(gone, findsWidgets);
      ok = false;
      await pullToRefresh(tester);
      expect(gone, findsNothing);
      expect(find.text(disclaimer), findsNothing);
    });

    testWidgets('رُفض يوم آخر والمعروض ما زال له: يبقى، ويُقرأ هو بعدها', (
      tester,
    ) async {
      final h = await open(tester, (on) => on == '2020-01-01');
      await pick(tester);
      expect({
        for (final r in h.transport.sent(key)) r.url.queryParameters['on'],
      }, hasLength(2));
      expect(gone, findsWidgets);
      await pullToRefresh(tester);
      expect(
        h.transport.sent(key).last.url.queryParameters['on'],
        '2020-01-01',
      );
    });

    testWidgets('رُفض يوم آخر لأن الصلاحية سُحبت كلها: لا يبقى شيء', (
      tester,
    ) async {
      var ok = true;
      await open(tester, (_) => ok);
      ok = false;
      await pick(tester);
      expect(gone, findsNothing);
    });
  });
}
