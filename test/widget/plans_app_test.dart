/// الخطة الاستراتيجية على الهاتف — على ردود الخادم v2.639.0 كما خرجت منه.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/core/api/api_envelope.dart';
import 'package:lynomia_hub_app/features/ops/company_parts.dart';
import 'package:lynomia_hub_app/features/ops/plan_review_form.dart';
import 'package:lynomia_hub_app/features/ops/plans_screens.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

const _path = '/ops/plans';
final _id = fxData('plan')['id'] as String;
final _plan = 'ops/plans/$_id';
final _reviews = 'POST $_plan/reviews';
final _asks = ((fxData('plan_due')['review'] as Map)['asks'] as List)
    .cast<Map<String, dynamic>>();

Finder _why(int i) => find.widgetWithText(TextField, 'لماذا تأخر؟').at(i);

/// نموذج المراجعة فوق صفحة الخطة، كما يصله القارئ.
Future<TestHarness> _form(
  WidgetTester tester, {
  required ScriptHandler onSave,
  String Function()? plan,
}) async {
  final h = await openOps(
    tester,
    '$_path/$_id',
    {},
    wire: (t) => t
      ..on('GET $_plan', (_) => fx(plan?.call() ?? 'plan_due'))
      ..on(_reviews, onSave),
  );
  await tapOn(tester, find.text('راجع الخطة'));
  expect(find.byType(PlanReviewForm), findsOneWidget);
  return h;
}

Future<void> _fill(WidgetTester tester) async {
  for (var i = 0; i < _asks.length; i++) {
    await tester.enterText(_why(i), 'سبب ${i + 1}');
  }
  await tester.pumpAndSettle();
}

void main() {
  group('الباب', () {
    for (final open in [true, false]) {
      testWidgets(open ? 'لمن يقول الخادم إنها له' : 'يغيب عمن لا يقرؤها', (
        tester,
      ) async {
        await openOps(
          tester,
          '/domains',
          {'ops/plans': 'plans'},
          wire: (t) => t.onData('GET ops/overview', {
            'access': {'plans': open},
          }),
        );
        final door = find.text('الخطة الاستراتيجية');
        expect(door, open ? findsOneWidget : findsNothing);
        if (!open) return;
        await tapOn(tester, door);
        expect(find.byType(PlansScreen), findsOneWidget);
      });
    }

    testWidgets('وجهة الويب «الخطة الاستراتيجية» تُفتح هنا لا في المتصفح', (
      tester,
    ) async {
      final boot = bootstrapPayload();
      final domain = ((boot['ia'] as Map)['domains'] as List).single as Map;
      ((domain['sections'] as List).single as Map)['destinations'] = [
        {
          'label': 'الخطة الاستراتيجية',
          'type': 'center',
          'importance': 'secondary',
          'mobile': 'web_only',
          'route': 'strategy.index',
        },
      ];
      await openOps(tester, '/domains', {
        'ops/plans': 'plans',
      }, wire: (t) => t.onData('GET bootstrap', boot));
      if (find.text('الخطة الاستراتيجية').evaluate().isEmpty) {
        await tapOn(tester, find.text('الكيانات والعلاقات'));
      }
      await tapOn(tester, find.text('الخطة الاستراتيجية'));
      expect(find.byType(PlansScreen), findsOneWidget);
    });

    test('إشعار الخطة يفتحها بمعرفها، وبلا معرف لا وجهة', () {
      expect(
        screenPath({
          'name': 'plan',
          'params': {'id': 'p7'},
        }),
        '/ops/plans/p7',
      );
      expect(screenPath({'name': 'plan', 'params': <dynamic>[]}), isNull);
    });
  });

  group('القائمة', () {
    testWidgets('النافذة بحالها، وما انتهى سطراً، وكل منها يفتح', (
      tester,
    ) async {
      await openOps(tester, _path, {'ops/plans': 'plans', _plan: 'plan'});
      expect(
        find.text(
          'تأخر 4 من 9، وعلى المسار أو تحقق 3، ولا نعرف حالَ 1، ولم يبدأ موعدُ 1.',
        ),
        findsOneWidget,
      );
      expect(find.text('متأخر 2'), findsOneWidget);
      expect(find.text('مضى من المدة 50٪'), findsOneWidget);
      expect(find.text('مسودات وخطط انتهت'), findsOneWidget);
      expect(find.text('خطة 2025'), findsOneWidget);
      // شركة واحدة: لا مرشح.
      expect(find.text('كل الشركات'), findsNothing);
      await tapOn(tester, find.text('خطة النمو 2026'));
      expect(find.byType(PlanScreen), findsOneWidget);
    });

    testWidgets('لأكثر من شركة: الاختيار يُرسل للخادم', (tester) async {
      final two = (fxData('plans_two')['companies'] as List).first as Map;
      final h = await openOps(
        tester,
        _path,
        {},
        wire: (t) => t.on(
          'GET ops/plans',
          (r) => fx(
            r.url.queryParameters.containsKey('company')
                ? 'plans_empty'
                : 'plans_two',
          ),
        ),
      );
      expect(find.text('خطة ليان'), findsOneWidget);
      await tapOn(tester, find.text('كل الشركات'));
      await tapOn(tester, find.text('${two['label']}').last);
      expect(
        h.transport.sent('GET ops/plans').last.url.queryParameters['company'],
        two['key'],
      );
      expect(find.text('لا خطة بعد'), findsOneWidget);
      expect(
        find.text('تُكتب الخطة وتُعتمد في Hub على الويب.'),
        findsOneWidget,
      );
    });

    testWidgets('403 منع بلا قائمة', (tester) async {
      await openOps(
        tester,
        _path,
        {},
        wire: (t) => t.on('GET ops/plans', (_) => fx('plans_403', 403)),
      );
      expect(find.text('لا صلاحية لك على هذه العملية'), findsOneWidget);
      expect(find.text('لا خطة بعد'), findsNothing);
    });

    testWidgets('بلا اتصال: يُقال، والإعادة تقرأ', (tester) async {
      var down = true;
      await openOps(
        tester,
        _path,
        {},
        wire: (t) => t.on('GET ops/plans', flaky('plans', () => down)),
      );
      expect(find.text('خطة النمو 2026'), findsNothing);
      down = false;
      await tapOn(tester, find.text('إعادة المحاولة'));
      expect(find.text('خطة النمو 2026'), findsOneWidget);
    });
  });

  group('الخطة', () {
    testWidgets('ما تأخر أولاً بما تحقق وما كان يُنتظر، ثم البقية', (
      tester,
    ) async {
      await openOps(tester, '$_path/$_id', {_plan: 'plan'});
      final late = tester.getTopLeft(find.text('ما الذي تأخر')).dy;
      final rest = tester.getTopLeft(find.text('بقية الخطة')).dy;
      for (final (name, before) in [
        ('الوصول إلى مئة عميل دائم', true),
        ('نقل المخزون إلى المستودع الجديد', true),
        ('توصيل كل طلب في يومه', false),
        ('خفض المرتجعات', false),
      ]) {
        final y = tester.getTopLeft(find.text(name)).dy;
        expect(y > late, isTrue);
        expect(y < rest, before, reason: name);
      }
      expect(find.text('تحقق 33٪، والمنتظر 50٪'), findsOneWidget);
      // المال نص الخادم بدقته.
      expect(
        find.text(
          '${ltr('209,450.750')} من ${ltr('500,000')} KWD، '
          'تحقق 41٪، والمنتظر 50٪',
        ),
        findsOneWidget,
      );
      // يُقاس «كان موعده» بيوم الأرقام لا بيوم الهاتف.
      expect(has('كان موعده 31 مايو 2026'), findsOneWidget);
      expect(has('يبدأ 1 سبتمبر 2026'), findsOneWidget);
      // بلا رقم: سبب الخادم لا صفر.
      expect(find.text('قيس 0 من 1 من نتائجه'), findsOneWidget);
      expect(has('تحقق 0٪'), findsNothing);
      expect(has('صاحبها مريم الخالد'), findsOneWidget);
    });

    testWidgets('كيف حُسب الهدف: نتائجه بقيمها، وسجله يفتح', (tester) async {
      final goal = (fxData('plan')['lines'] as List).first as Map;
      await openOps(tester, '$_path/$_id', {_plan: 'plan'});
      expect(find.text('النتائج التي يُحسب منها'), findsNothing);
      await tapOn(tester, find.text('تحقق 33٪، والمنتظر 50٪'));
      expect(find.text('النتائج التي يُحسب منها'), findsOneWidget);
      expect(
        find.text('72٪ الآن، من ${ltr('60')} إلى ${ltr('90')}، تحقق 40٪'),
        findsOneWidget,
      );
      expect(has('وزنها ${ltr('2')}'), findsOneWidget);
      final open = find.text('افتح الهدف');
      expect(open, findsOneWidget);
      expect(goal['module'], 'okrs');
    });

    testWidgets('نتيجة بلا قيمة: لا نعرفها، بلا رقم مختلق', (tester) async {
      await openOps(tester, '$_path/$_id', {_plan: 'plan'});
      await tapOn(tester, find.text('قيس 0 من 1 من نتائجه'));
      expect(find.text('لم تُكتب قيمتُها'), findsOneWidget);
      expect(has(' الآن، من ${ltr('8')}'), findsNothing);
    });

    testWidgets('ما لا يظهر للقارئ: سببه بلا اسم مشروع ولا رقم', (
      tester,
    ) async {
      await openOps(tester, '$_path/$_id', {_plan: 'plan_reader'});
      expect(find.text('لا يظهر لك'), findsNWidgets(5));
      expect(find.text('لا يظهر لك 5'), findsOneWidget);
      expect(find.text('أرقامُه لمن يقرأ مصدرَه'), findsOneWidget);
      expect(has('209,450'), findsNothing);
      expect(find.text('راجع الخطة'), findsNothing);
    });

    testWidgets('المسودة يُقال إنها مسودة، ولا تُراجَع', (tester) async {
      await openOps(tester, '$_path/$_id', {_plan: 'plan_draft'});
      expect(
        find.text('هذه مسودة لم تُعتمد، وأرقامها من السجلات الآن.'),
        findsOneWidget,
      );
      expect(find.text('راجع الخطة'), findsNothing);
      expect(find.text('المراجعات'), findsNothing);
    });

    testWidgets('خطة فارغة: جملة الخادم، ولا شريط ولا قسم فارغ', (
      tester,
    ) async {
      await openOps(tester, '$_path/$_id', {_plan: 'plan_bare'});
      expect(has('فلا يُقال أين نحن منها'), findsOneWidget);
      expect(find.text('ما في الخطة'), findsNothing);
      expect(find.text('لم يُكتب تحليل بعد.'), findsOneWidget);
    });

    testWidgets('التحليل بمواضعه ومقام دليله', (tester) async {
      await openOps(tester, '$_path/$_id', {_plan: 'plan'});
      expect(
        find.text(
          'في التحليل 5 من البنود، منها 0 بدليل يمكن فتحه. '
          'الباقي رأي أو بلا دليل.',
        ),
        findsOneWidget,
      );
      expect(find.text('ضعف'), findsOneWidget);
      expect(find.text('ما حولنا'), findsOneWidget);
      expect(find.text('بلا دليل'), findsNWidgets(5));
    });

    testWidgets('غير موجودة أو خارج النطاق', (tester) async {
      await openOps(
        tester,
        '$_path/$_id',
        {},
        wire: (t) => t.on('GET $_plan', (_) => fx('not_found', 404)),
      );
      expect(find.text('غير موجود أو خارج نطاقك'), findsOneWidget);
    });
  });

  group('المراجعة', () {
    testWidgets('حان موعدها: قبل ما عداه، وما رُوجع يُقرأ كما كان', (
      tester,
    ) async {
      final old =
          ((fxData('plan_due')['reviews'] as List).single as Map)['id']
              as String;
      await openOps(tester, '$_path/$_id', {
        _plan: 'plan_due',
        '$_plan/reviews/$old': 'plan_review_first',
      });
      expect(find.text('حان موعد المراجعة'), findsOneWidget);
      expect(find.text('كان موعدها 20 يونيو 2026.'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('حان موعد المراجعة')).dy,
        lessThan(tester.getTopLeft(find.text('ما الذي تأخر')).dy),
      );
      await tapOn(tester, find.text('3 مايو 2026'));
      expect(find.byType(PlanReviewScreen), findsOneWidget);
      expect(find.text('مراجعة 3 مايو 2026'), findsOneWidget);
      expect(find.text('تحقق 70٪، والمنتظر 76٪'), findsOneWidget);
      expect(find.text('لماذا: تأخر ترخيص الفرع شهرين'), findsWidgets);
      expect(find.text('تأجيل برنامج الولاء إلى سبتمبر'), findsOneWidget);
    });

    testWidgets('بلا قرار ظاهر: لا يُقال إنه لم يُسجَّل', (tester) async {
      final r = fxData('plan_review')['id'] as String;
      await openOps(tester, '$_path/$_id/reviews/$r', {
        '$_plan/reviews/$r': 'plan_review',
      });
      expect(find.text('لا قرار يظهر لك على هذه المراجعة.'), findsOneWidget);
      expect(find.text('نقدّم الجهراء على البوابة هذا الشهر.'), findsOneWidget);
    });

    testWidgets('رُوجعت اليوم: موعدها القادم بلا زر', (tester) async {
      await openOps(tester, '$_path/$_id', {_plan: 'plan_after'});
      expect(find.text('المراجعة القادمة 2 أغسطس 2026.'), findsOneWidget);
      expect(find.text('راجع الخطة'), findsNothing);
      expect(find.text('سجّل مراجعة اليوم'), findsNothing);
    });

    testWidgets('لا تُرسل حتى يُكتب لماذا تأخر كل ما تأخر، ثم مرة واحدة', (
      tester,
    ) async {
      var saved = false;
      final h = await _form(
        tester,
        plan: () => saved ? 'plan_after' : 'plan_due',
        onSave: (_) {
          saved = true;
          return fx('plan_reviewed', 201);
        },
      );
      await tapOn(tester, find.text('احفظ المراجعة'));
      expect(find.text('اكتب لماذا تأخر'), findsNWidgets(4));
      expect(h.transport.sent(_reviews), isEmpty);
      await _fill(tester);
      expect(find.text('اكتب لماذا تأخر'), findsNothing);
      await tester.enterText(find.byType(TextField).last, 'نقدّم الجهراء');
      await tapOn(tester, find.text('احفظ المراجعة'));
      final sent = h.transport.sent(_reviews).single;
      final body = sent.jsonBody;
      expect(body['why'], {
        for (final (i, a) in _asks.indexed) a['key']: 'سبب ${i + 1}',
      });
      expect(body['note'], 'نقدّم الجهراء');
      final next = DateTime.parse(body['next_on'] as String);
      expect(next.isAfter(DateTime.now()), isTrue);
      expect(sent.headers['Idempotency-Key'], isNotEmpty);
      // يعود إلى الخطة بحالها الجديد من الخادم.
      expect(find.byType(PlanReviewForm), findsNothing);
      expect(find.text('المراجعة القادمة 2 أغسطس 2026.'), findsOneWidget);
    });

    testWidgets('بلا موعد تالٍ: لا يُرسل موعد', (tester) async {
      final h = await _form(tester, onSave: (_) => fx('plan_reviewed', 201));
      await _fill(tester);
      await tapOn(tester, find.text('بلا موعد'));
      expect(find.text('حدد موعدها'), findsOneWidget);
      await tapOn(tester, find.text('احفظ المراجعة'));
      expect(
        h.transport.sent(_reviews).single.jsonBody.containsKey('next_on'),
        isFalse,
      );
    });

    testWidgets('رد الخادم 422 يوضع عند حقوله، وما كُتب باقٍ', (tester) async {
      final h = await _form(
        tester,
        plan: () => 'plan_due',
        onSave: (_) => fx('plan_review_422', 422),
      );
      await _fill(tester);
      await tapOn(tester, find.text('احفظ المراجعة'));
      expect(h.transport.sent(_reviews), hasLength(1));
      expect(find.text('اكتب لماذا تأخر'), findsNWidgets(4));
      expect(find.text('سبب 1'), findsOneWidget);
    });

    testWidgets('سطر لم تعرفه الشاشة: تُقرأ الخطة من جديد', (tester) async {
      final h = await openOps(
        tester,
        '$_path/$_id/review',
        {_plan: 'plan_due'},
        wire: (t) => t.on(
          _reviews,
          (_) => rawJson({
            'code': 'VALIDATION_FAILED',
            'message': 'اكتب لماذا تأخر «سطر جديد».',
            'details': {
              'why.new-line': ['اكتب لماذا تأخر «سطر جديد».'],
            },
          }, 422),
        ),
      );
      await _fill(tester);
      await tapOn(tester, find.text('احفظ المراجعة'));
      expect(h.transport.sent('GET $_plan'), hasLength(2));
      expect(
        find.text('تغيّرت أرقام الخطة. اكتب لماذا تأخر ما أُضيف.'),
        findsOneWidget,
      );
      expect(find.text('سبب 4'), findsOneWidget);
    });

    testWidgets('راجعها غيرك اليوم: رسالة الخادم، ثم الحال كما هو', (
      tester,
    ) async {
      var taken = false;
      await _form(
        tester,
        plan: () => taken ? 'plan_after' : 'plan_due',
        onSave: (_) {
          taken = true;
          return fx('plan_review_twice', 422);
        },
      );
      await _fill(tester);
      await tapOn(tester, find.text('احفظ المراجعة'));
      expect(
        find.text('رُوجعت الخطةُ اليوم. المراجعةُ التالية من الغد.'),
        findsOneWidget,
      );
      expect(find.text('لا مراجعة تُسجَّل الآن.'), findsOneWidget);
    });

    testWidgets('سُحب الحق أثناء الكتابة: منع بـcode', (tester) async {
      await _form(tester, onSave: (_) => fx('plan_review_403', 403));
      await _fill(tester);
      await tapOn(tester, find.text('احفظ المراجعة'));
      expect(find.text('لا صلاحية لك على هذه العملية'), findsOneWidget);
    });

    testWidgets('انقطع الاتصال: ما كُتب باقٍ، والإعادة بالمفتاح نفسه', (
      tester,
    ) async {
      final h = await _form(tester, onSave: (_) => fx('plan_reviewed', 201));
      await _fill(tester);
      h.transport.failOnce.add(_reviews);
      await tapOn(tester, find.text('احفظ المراجعة'));
      if (find.byType(PlanReviewForm).evaluate().isNotEmpty) {
        expect(find.text('سبب 1'), findsOneWidget);
        await tapOn(tester, find.text('احفظ المراجعة'));
      }
      final sent = h.transport.sent(_reviews);
      expect(sent.length, greaterThan(1));
      expect({
        for (final r in sent) r.headers['Idempotency-Key'],
      }, hasLength(1));
      expect(find.byType(PlanReviewForm), findsNothing);
    });

    testWidgets('الخروج بما كُتب يسأل أولاً', (tester) async {
      await _form(tester, onSave: (_) => fx('plan_reviewed', 201));
      await tester.enterText(_why(0), 'تأخر الترخيص');
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(PlanReviewForm), findsOneWidget);
    });
  });

  group('عرض 320 بنص 1.3', () {
    final review = fxData('plan_review_first')['id'] as String;
    for (final (path, key, name) in [
      (_path, 'ops/plans', 'plans'),
      ('$_path/$_id', _plan, 'plan_due'),
      ('$_path/$_id', _plan, 'plan_reader'),
      ('$_path/$_id/review', _plan, 'plan_due'),
      (
        '$_path/$_id/reviews/$review',
        '$_plan/reviews/$review',
        'plan_review_first',
      ),
    ]) {
      for (final lang in ['ar', 'en']) {
        testWidgets('${path.split('/').last} $name $lang', (tester) async {
          await openOps(tester, path, {key: name});
          await squeeze(tester, locale: lang);
          if (lang == 'ar') return;
          expect(
            Directionality.of(tester.element(find.byType(Scaffold).last)),
            TextDirection.ltr,
          );
        });
      }
    }
  });
}
