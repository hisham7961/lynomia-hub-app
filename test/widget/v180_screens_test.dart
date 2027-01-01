/// v1.8.0: تقويم المبيعات، ومقارنة الشركات، وملفات القرار، والمبلغ المختصر.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lynomia_hub_app/design/small_charts.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

String _at(WidgetTester t) =>
    GoRouter.of(t.element(find.byType(Scaffold).last))
        .routerDelegate
        .currentConfiguration
        .last
        .matchedLocation;

Map<String, dynamic> _sales(List<Map<String, dynamic>>? days) => {
  'companies': [
    {'key': 'c1', 'label': 'شركة ألف'},
  ],
  'metrics': [
    {'key': 'sales.confirmed', 'label': 'المبيعات المؤكدة', 'by': <String>[]},
  ],
  'periods': <Object>[],
  'comparisons': <Object>[],
  'dimensions': <Object>[],
  'filters': {'company': 'c1', 'metric': 'sales.confirmed'},
  'filter_error': null,
  'currency_label': 'د.ك',
  'answer': {
    'state': 'ok',
    'label': 'المبيعات المؤكدة',
    'current': '6000.125',
    'direction': 'flat',
    'groups': <Object>[],
    'notes': <String>[],
  },
  'followup': null,
  'days': ?days,
  'days_gap': 'لم تكتمل قراءة هذه الأيام من مصدرها.',
};

List<Map<String, dynamic>> _days() => [
  for (var i = 0; i < 91; i++)
    () {
      final day = DateTime.utc(
        2026,
        10,
        2,
      ).add(Duration(days: i)).toIso8601String().substring(0, 10);
      final value = switch (i) {
        90 => null,
        89 => '1549.600',
        88 => '0.000',
        87 => '-20.500',
        _ => '${100 + i}.000',
      };
      return {
        'day': day,
        'value': value,
        'open': value == null
            ? null
            : {
                'company': 'c1',
                'metric': 'sales.confirmed',
                'from': day,
                'to': day,
              },
      };
    }(),
];

void main() {
  for (final on in [true, false]) {
    testWidgets('بابا المقارنة والقرارات بإذن الخادم: $on', (tester) async {
      await openOps(
        tester,
        '/domains',
        {},
        wire: (t) => t.onData('GET ops/overview', {
          'domains': <Object>[],
          'counts': <String, dynamic>{},
          // خادم أقدم لا يذكرهما أصلاً.
          'access': {
            'sales': true,
            if (on) 'companies': true,
            if (on) 'decisions': true,
          },
        }),
      );
      for (final name in ['مقارنة الشركات', 'ملفات القرار']) {
        expect(
          find.text(name, skipOffstage: false),
          on ? findsOneWidget : findsNothing,
        );
      }
    });
  }

  testWidgets('رسالة عاد ردها معرفاً وحده: يُقرأ الخيط لا فقاعة فارغة', (
    tester,
  ) async {
    var sent = false;
    await openOps(
      tester,
      '/messages/u2',
      {},
      wire: (t) => t
        ..on(
          'GET dm/threads/u2/messages',
          (_) => okData({
            'messages': [
              if (sent) {'id': 'm1', 'mine': true, 'body': 'وصلت'},
            ],
          }),
        )
        ..on('POST dm/threads/u2/send', (_) {
          sent = true;
          return okData({
            'message': {'id': 'm1'},
          });
        }),
    );
    await tester.enterText(find.byType(TextField), 'مرحباً');
    await tester.pump();
    await tester.tap(find.byTooltip('إرسال'));
    await tester.pumpAndSettle();
    expect(find.text('وصلت'), findsOneWidget);
  });

  group('أيام المبيعات', () {
    testWidgets('المجهول يُقال ولا يصير صفراً، واللمس يفتح مستندات يومه', (
      tester,
    ) async {
      final h = await openOps(
        tester,
        '/ops/sales',
        const {},
        wire: (t) => t
          ..on('GET ops/sales', (_) => okData(_sales(_days())))
          ..on(
            'GET ops/sales/evidence',
            (_) => okData({'items': <Object>[], 'count': 0, 'pages': 1}),
          ),
      );
      final grid = find.byType(DayGrid);
      expect(grid, findsOneWidget);
      expect(has('لم تكتمل قراءة هذه الأيام'), findsOneWidget);
      // آخر يوم مجهول: لا رقم ولا مستندات.
      expect(find.text('مستندات هذا اليوم'), findsNothing);
      expect(
        tester.getSemantics(
          find.descendant(of: grid, matching: find.byType(Semantics)).last,
        ),
        isNotNull,
      );
      final g = tester.widget<DayGrid>(grid);
      expect(g.say(90), contains('غير معلوم'));
      expect(g.say(88), contains('0.000'));
      expect(g.values[90], isNull);
      expect(g.values[88], 0);

      // قبل الأخير: لمسة على خانته لا على رقمه.
      final paint = find.descendant(
        of: grid,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter != null,
        ),
      );
      final box = tester.getRect(paint);
      final cell = box.height / 7;
      // 2026-10-02 جمعة، والأسبوع العربي يبدأ السبت: صفه السابع.
      final slot = 6 + 89;
      await tester.tapAt(
        Offset(
          box.right - (slot ~/ 7 + .5) * cell,
          box.top + (slot % 7 + .5) * cell,
        ),
      );
      await tester.pumpAndSettle();
      expect(has('1,549.600'), findsWidgets);
      await tapOn(tester, find.text('مستندات هذا اليوم'));
      final asked = h.transport.requests.last.url;
      expect(asked.path, endsWith('ops/sales/evidence'));
      expect(asked.queryParameters['from'], '2026-12-30');
      expect(asked.queryParameters['to'], '2026-12-30');
    });

    testWidgets('خادم أقدم بلا أيام: لا قسم لها', (tester) async {
      await openOps(
        tester,
        '/ops/sales',
        const {},
        wire: (t) => t.on('GET ops/sales', (_) => okData(_sales(null))),
      );
      expect(find.byType(DayGrid), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('عرض 320 ونص مكبر، بالعربية والإنجليزية', (tester) async {
      await openOps(
        tester,
        '/ops/sales',
        const {},
        wire: (t) => t.on('GET ops/sales', (_) => okData(_sales(_days()))),
      );
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });

    testWidgets('قارئ الشاشة ينتقل بين الأيام ويسمع كل يوم', (tester) async {
      final handle = tester.ensureSemantics();
      await openOps(
        tester,
        '/ops/sales',
        const {},
        wire: (t) => t.on('GET ops/sales', (_) => okData(_sales(_days()))),
      );
      final node = find.bySemanticsLabel(RegExp('^كل يوم في آخر'));
      SemanticsNodeOf(tester, node.last)
        ..says('غير معلوم')
        ..stepBack();
      await tester.pumpAndSettle();
      SemanticsNodeOf(tester, node.last).says('1,549.600');
      handle.dispose();
    });
  });

  group('مقارنة الشركات', () {
    const answers = {'ops/companies': 'companies'};

    testWidgets(
      'كل عملة بمقياسها، والمجهول يُقال، والمختصر يظهر كاملاً بلمسه',
      (tester) async {
        final h = await openOps(
          tester,
          '/ops/companies',
          answers,
          wire: (t) => t.on('GET ops/sales', (_) => okData(_sales(null))),
        );
        expect(find.text('لم يكتمل استيراد هذه الأيام'), findsOneWidget);
        expect(has('شركة صامتة'), findsOneWidget);
        expect(has('شركتان أخريان'), findsOneWidget);
        // المقياس لكل عملة وحدها.
        final bars = tester
            .widgetList<SharedBars>(find.byType(SharedBars))
            .toList();
        expect(bars.map((b) => b.high), [12345.678, 12345.678, 40.1]);
        expect(bars.map((b) => b.low), [0, 0, -5]);
        expect(bars.first.values, [70.25, null]);

        final short = has('مليون');
        expect(short, findsOneWidget);
        expect(has('نحو'), findsWidgets);
        await tapOn(tester, short);
        expect(has('مليون'), findsNothing);
        expect(has('1,250,000.500'), findsWidgets);

        await tapOn(tester, find.text('ما الذي غيّره').first);
        final q = h.transport.requests.last.url.queryParameters;
        expect(q['company'], 'c1');
        expect(q['from'], '2026-09-01');
        expect(q['compare'], 'previous');
      },
    );

    testWidgets('عرض 320 ونص مكبر', (tester) async {
      await openOps(tester, '/ops/companies', answers);
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });
  });

  group('ملفات القرار', () {
    const answers = {
      'ops/decisions': 'decisions',
      'ops/decisions/d1': 'decision',
    };
    // ليس له أن يرى آراءهم: لا باب إليها في الملف.
    void noVoices(ScriptedHttpClient t) => t.on(
      'GET ops/workforce/voices/decisions/d1',
      (_) => apiError('RESOURCE_NOT_FOUND', 404),
    );

    testWidgets('القائمة ثم الملف: المجهول والممنوع والمحجوب يُقال كل باسمه', (
      tester,
    ) async {
      await openOps(tester, '/ops/decisions', answers, wire: noVoices);
      expect(has('قرار حان يوم مراجعته'), findsOneWidget);
      await tapOn(tester, find.text('فرع جديد'));
      expect(_at(tester), '/ops/decisions/d1');
      expect(has('الثقة متوسطة'), findsOneWidget);
      expect(has('ممنوع'), findsOneWidget);
      expect(has('بين'), findsWidgets);
      expect(find.text('لم يُسجَّل'), findsOneWidget);
      expect(find.text('محجوب عنك'), findsOneWidget); // الإيجار
      expect(has('هناك دليل لا يمكنك'), findsOneWidget);
      expect(has('example.com'), findsOneWidget);
      expect(has('اعتماد القرار وتسجيل نتيجته'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });

    testWidgets('من لا يرى المهام لا يُقال له «لا مهمة»', (tester) async {
      final d = fxData('decision')
        ..['tasks'] = null
        ..['words_hidden'] = true
        ..['chosen_why'] = null;
      (d['expected'] as Map)['measure'] = null;
      await openOps(
        tester,
        '/ops/decisions/d1',
        const {},
        wire: (t) {
          noVoices(t);
          t.on('GET ops/decisions/d1', (_) => okData(d));
        },
      );
      expect(find.text('لا تملك عرض المهام.'), findsOneWidget);
      expect(find.text('لا مهمة مرتبطة بهذا القرار.'), findsNothing);
      expect(find.text('محجوب عنك'), findsWidgets);
      expect(find.text('لم يُكتب السبب.'), findsNothing);
    });
  });
}

/// عقدة قارئ الشاشة: ما تقوله، وخطوة إلى ما قبله.
class SemanticsNodeOf {
  SemanticsNodeOf(this.tester, this.finder);

  final WidgetTester tester;
  final Finder finder;

  void says(String s) => expect(tester.getSemantics(finder).value, contains(s));
  void stepBack() => tester.semantics.decrease(
    find.semantics.byPredicate((n) => n.id == tester.getSemantics(finder).id),
  );
}
