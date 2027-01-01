/// يوم الموظفين الرقميين وخططهم ومهاراتهم، والمراجعة المستقلة، وآراؤهم، وسحب
/// تفويضهم. ردود خادم فعلية من v2.659.0، والمشتق منها يُقال في موضعه.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

typedef _Map = Map<String, dynamic>;

final _plan = (fxData('wf9_plan_ready')['plan'] as Map)['id'] as String;
const _home = 'ops/workforce';

_Map _planWith(String fixture, _Map change) {
  final d = fxData(fixture);
  return {
    ...d,
    'plan': {...d['plan'] as _Map, ...change},
  };
}

Future<TestHarness> _openPlan(
  WidgetTester tester,
  _Map d, {
  void Function(ScriptedHttpClient t)? wire,
}) => openOps(
  tester,
  '/ops/workforce/plans/$_plan',
  const {},
  wire: (t) {
    t.onData('GET $_home/plans/$_plan', d);
    wire?.call(t);
  },
);

Future<TestHarness> _day(
  WidgetTester tester,
  String fixture, {
  void Function(ScriptedHttpClient t)? wire,
}) =>
    openOps(tester, '/ops/workforce/day', {'$_home/day': fixture}, wire: wire);

Future<TestHarness> _voices(
  WidgetTester tester,
  String module,
  _Map d, {
  void Function(ScriptedHttpClient t)? wire,
}) => openOps(
  tester,
  '/ops/workforce/voices/$module/x1',
  const {},
  wire: (t) {
    t.onData('GET $_home/voices/$module/x1', d);
    wire?.call(t);
  },
);

int _seen(TestHarness h, String key) => h.transport.sent(key).length;

void main() {
  group('الأبواب', () {
    testWidgets('خادم يذكر الخطط: اليوم والمهارات والخطط', (tester) async {
      await openOps(tester, '/ops/workforce', {_home: 'wf9_plan_home'});
      expect(find.text('اليوم ونهايته'), findsOneWidget);
      expect(find.text('المهارات والمعرفة'), findsOneWidget);
      expect(find.text('خطط العمل'), findsOneWidget);
      expect(find.text('إعادة الطلب'), findsOneWidget);
      expect(find.text('اطلب عملاً يُقسم عليهم'), findsOneWidget);
      await squeeze(tester, locale: 'en');
    });

    testWidgets('خادم أقدم لا يذكرها: لا باب إليها', (tester) async {
      await openOps(tester, '/ops/workforce', {_home: 'workforce'});
      expect(find.text('اليوم ونهايته'), findsNothing);
      expect(find.text('المهارات والمعرفة'), findsNothing);
      expect(find.text('خطط العمل'), findsNothing);
      expect(find.text('اطلب عملاً يُقسم عليهم'), findsNothing);
    });

    testWidgets('ليس له أن يطلب: يرى الخطط ولا زر', (tester) async {
      await openOps(
        tester,
        '/ops/workforce',
        const {},
        wire: (t) => t.onData('GET $_home', {
          ...fxData('wf9_plan_home'),
          'plan_in': <_Map>[],
        }),
      );
      expect(find.text('خطط العمل'), findsOneWidget);
      expect(find.text('اطلب عملاً يُقسم عليهم'), findsNothing);
    });
  });

  group('اليوم', () {
    testWidgets('ما ينتظر أولاً، والفارغ في سطر', (tester) async {
      await _day(tester, 'wf9_day');
      final waits = tester.getTopLeft(find.text('تنتظر إنساناً')).dy;
      final working = tester.getTopLeft(find.text('بيدهم الآن')).dy;
      expect(waits, lessThan(working));
      expect(has('لا مصدر'), findsWidgets);
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });

    testWidgets('ما لا يراه يُقال سببه ولا يُكتب صفراً ولا «لا شيء»', (
      tester,
    ) async {
      await _day(tester, 'wf9_day_blind');
      expect(find.text('تأخرت عن موعدها: لا ترى المهام'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data ?? '').startsWith('لا شيء في') &&
              w.data!.contains('تأخرت عن موعدها'),
        ),
        findsNothing,
      );
    });

    testWidgets('يوم مضى: يُقال ما لا يُحفظ، والبحث الفارغ يُقال', (
      tester,
    ) async {
      final h = await _day(tester, 'wf9_day_past');
      expect(has('ما كان مفتوحاً في يوم مضى لا يُحفظ'), findsOneWidget);
      expect(has('لا شيء في: '), findsOneWidget);
      expect(has('لا موظف رقمي ولا عمل تراه'), findsOneWidget);
      await tapOn(tester, find.text('عد إلى اليوم'));
      expect(
        h.transport.sent('GET $_home/day').last.url.queryParameters,
        isEmpty,
      );
    });

    testWidgets('البحث حرفان على الأقل، ويُرسل مع الطلب', (tester) async {
      final h = await _day(tester, 'wf9_day');
      final before = _seen(h, 'GET $_home/day');
      await tester.enterText(find.byType(TextField), 'س');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(_seen(h, 'GET $_home/day'), before);
      await tester.enterText(find.byType(TextField), 'سعد');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(h.transport.sent('GET $_home/day').last.url.queryParameters, {
        'q': 'سعد',
      });
    });
  });

  group('المهارات والمعرفة', () {
    testWidgets('الموقوفة بسببها، وما لا يعمل به أحد مطوي، وقراءة فقط', (
      tester,
    ) async {
      final h = await openOps(tester, '/ops/workforce/learning', {
        '$_home/learning': 'wf9_learning',
      });
      expect(find.text('أراجع مصادره'), findsOneWidget);
      expect(has('أوقفها مدير الذكاء'), findsOneWidget);
      expect(has('لا ترى: البنوك والصناديق'), findsOneWidget);
      expect(find.text('يعمل بها: سعد'), findsOneWidget);
      expect(find.text('سياسة المخزون'), findsOneWidget);
      expect(has('تغيّر نص المقال بعد اعتماده'), findsOneWidget);
      expect(has('في Hub على الويب'), findsOneWidget);
      expect(
        h.transport.requests.where((r) => r.method != 'GET'),
        hasLength(
          h.transport.requests
              .where((r) => r.method != 'GET' && !r.key.contains('workforce'))
              .length,
        ),
      );
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });
  });

  group('الخطة', () {
    testWidgets('يُطلب العمل فتُفتح خطته قبل أن يبدأ شيء', (tester) async {
      final h = await openOps(
        tester,
        '/ops/workforce',
        {_home: 'wf9_plan_home', '$_home/plans/$_plan': 'wf9_plan_new'},
        wire: (t) => t.on('POST $_home/plans', (_) => fx('wf9_plan_new', 201)),
      );
      await tapOn(tester, find.text('اطلب عملاً يُقسم عليهم'));
      final send = find.widgetWithText(FilledButton, 'اعرض خطته');
      await tester.enterText(find.byType(TextField).last, 'رف');
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      await tester.enterText(find.byType(TextField).last, 'الرفوف تكاد تفرغ');
      await tester.pumpAndSettle();
      await tapOn(tester, send);
      expect(h.transport.sent('POST $_home/plans').single.jsonBody, {
        'company':
            ((fxData('wf9_plan_home')['plan_in'] as List).single as Map)['id'],
        'request': 'الرفوف تكاد تفرغ',
      });
      expect(has('لم يُعرف العمل من كلمات الطلب'), findsOneWidget);
    });

    testWidgets('رد محفوظ بلا رقم الخطة: تبقى القائمة وتُقرأ', (tester) async {
      final h = await openOps(tester, '/ops/workforce', {
        _home: 'wf9_plan_home',
      }, wire: (t) => t.onData('POST $_home/plans', {'ok': true}));
      final before = _seen(h, 'GET $_home');
      await tapOn(tester, find.text('اطلب عملاً يُقسم عليهم'));
      await tester.enterText(find.byType(TextField).last, 'الرفوف تكاد تفرغ');
      await tester.pumpAndSettle();
      await tapOn(tester, find.widgetWithText(FilledButton, 'اعرض خطته'));
      expect(find.text('خطط العمل'), findsOneWidget);
      expect(_seen(h, 'GET $_home'), greaterThan(before));
    });

    testWidgets('سؤال النموذج بتأكيد يذكر الكلفة', (tester) async {
      final h = await _openPlan(
        tester,
        fxData('wf9_plan_new'),
        wire: (t) =>
            t.on('POST $_home/plans/$_plan/model', (_) => fx('wf9_plan_ready')),
      );
      await tapOn(tester, find.text('اسأل نموذجاً (بكلفة)'));
      expect(has('وله كلفة'), findsOneWidget);
      await tapOn(tester, find.text('إلغاء'));
      expect(_seen(h, 'POST $_home/plans/$_plan/model'), 0);
      await tapOn(tester, find.text('اسأل نموذجاً (بكلفة)'));
      await tapOn(tester, find.text('اسأله'));
      expect(_seen(h, 'POST $_home/plans/$_plan/model'), 1);
    });

    testWidgets('يشبه أكثر من عمل: يُختار أحدها بضغطة', (tester) async {
      // مشتق: `among` و`never` كما يصفهما العقد.
      final h = await _openPlan(
        tester,
        _planWith('wf9_plan_new', {
          'among': [
            {'key': 'reorder', 'title': 'إعادة الطلب'},
          ],
          'never': ['الكتابة في أودو'],
        }),
        wire: (t) => t.on(
          'POST $_home/plans/$_plan/playbook',
          (_) => fx('wf9_plan_ready'),
        ),
      );
      expect(has('لن يفعل موظف رقمي: الكتابة في أودو'), findsOneWidget);
      await tapOn(tester, find.text('إعادة الطلب'));
      expect(
        h.transport.sent('POST $_home/plans/$_plan/playbook').single.jsonBody,
        {'playbook': 'reorder'},
      );
    });

    testWidgets('الإسناد بمشروع وتأكيد وبصمة ما عُرض', (tester) async {
      final h = await _openPlan(
        tester,
        fxData('wf9_plan_ready'),
        wire: (t) =>
            t.on('POST $_home/plans/$_plan/give', (_) => fx('wf9_plan_given')),
      );
      final give = find.widgetWithText(FilledButton, 'أسند الخطوات');
      expect(tester.widget<FilledButton>(give).onPressed, isNull);
      await tapOn(tester, find.byType(DropdownButtonFormField<String>));
      await tapOn(tester, find.text('تشغيل').last);
      await tapOn(tester, give);
      expect(find.text('إسناد الخطوات؟'), findsOneWidget);
      await tapOn(tester, give.last);
      final p = fxData('wf9_plan_ready');
      expect(
        h.transport.sent('POST $_home/plans/$_plan/give').single.jsonBody,
        {
          'seal': (p['plan'] as Map)['seal'],
          'project': ((p['projects'] as List).first as Map)['id'],
        },
      );
    });

    testWidgets('تغيّر من يأخذها: يُقال ويُقرأ الآن، ولا «أُسندت»', (
      tester,
    ) async {
      final h = await _openPlan(
        tester,
        {...fxData('wf9_plan_ready'), 'needs_project': false},
        wire: (t) => t.on(
          'POST $_home/plans/$_plan/give',
          (_) => fx('wf9_plan_409', 409),
        ),
      );
      final before = _seen(h, 'GET $_home/plans/$_plan');
      final give = find.widgetWithText(FilledButton, 'أسند الخطوات');
      await tapOn(tester, give);
      await tester.tap(give.last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(has('تغيّر من يأخذ الخطوات'), findsOneWidget);
      expect(find.text('أُسندت الخطوات'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(_seen(h, 'GET $_home/plans/$_plan'), greaterThan(before));
    });

    testWidgets('الترك بتأكيد', (tester) async {
      final h = await _openPlan(
        tester,
        fxData('wf9_plan_ready'),
        wire: (t) => t.onData('POST $_home/plans/$_plan/drop', {'ok': true}),
      );
      await tapOn(tester, find.text('اترك هذه الخطة'));
      await tapOn(tester, find.text('اترك هذه الخطة').last);
      expect(_seen(h, 'POST $_home/plans/$_plan/drop'), 1);
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });

    testWidgets('الكلفة لمن يراها، والمحجوبة يُقال حجبها', (tester) async {
      await _openPlan(tester, fxData('wf9_plan_given'));
      expect(has('0.0005'), findsOneWidget);
      expect(find.text('الكلفة محجوبة عنك'), findsNothing);
      expect(find.text('بلا أحد'), findsWidgets);
      expect(find.text('اترك هذه الخطة'), findsNothing);
      expect(find.text('أسند الخطوات'), findsNothing);
    });

    testWidgets('لا يرى الكلفة: لا رقم ولا صفر', (tester) async {
      await _openPlan(tester, fxData('wf9_plan_other'));
      expect(find.text('الكلفة محجوبة عنك'), findsOneWidget);
      expect(has('0.0005'), findsNothing);
    });

    testWidgets('الطلب ومن بيده الخطوة محجوبان: يُقالان', (tester) async {
      final d = fxData('wf9_plan_given');
      await _openPlan(
        tester,
        _planWith('wf9_plan_given', {
          'request': null,
          'steps': [
            {
              ...((d['plan'] as Map)['steps'] as List).first as _Map,
              'name': null,
              'name_hidden': true,
              'round': null,
              'task_id': null,
            },
          ],
        }),
      );
      expect(find.text('نص الطلب محجوب عنك'), findsOneWidget);
      expect(find.text('من بيده محجوب عنك'), findsOneWidget);
      expect(find.text('بلا أحد'), findsNothing);
      expect(find.text('مهمتها لا تظهر لك'), findsOneWidget);
    });
  });

  group('المراجعة المستقلة', () {
    Future<(TestHarness, String)> task(
      WidgetTester tester,
      String fixture, [
      int status = 200,
      String reply = 'wf9_review_ok',
    ]) async {
      final d = fxData(fixture);
      final id = (d['task'] as Map)['id'] as String;
      final run = ((d['rounds'] as List).first as Map)['id'] as String;
      final door = 'POST $_home/runs/$run/review';
      final h = await openOps(tester, '/ops/workforce/tasks/$id', {
        '$_home/tasks/$id': fixture,
      }, wire: (t) => t.on(door, (_) => fx(reply, status)));
      return (h, door);
    }

    testWidgets('سليمة: الملاحظة اختيارية', (tester) async {
      final (h, door) = await task(tester, 'wf9_review_mine');
      expect(find.text('تنتظر مراجعة مستقلة قبل قبولها'), findsOneWidget);
      await tapOn(tester, find.text('سليمة'));
      await tapOn(tester, find.text('سجّل المراجعة'));
      expect(h.transport.sent(door).single.jsonBody, {'verdict': 'ok'});
    });

    testWidgets('فيها عيب: نوعه وأين هو', (tester) async {
      final (h, door) = await task(tester, 'wf9_review_mine');
      await tapOn(tester, find.text('فيها عيب'));
      await tapOn(tester, find.text('رقم خاطئ'));
      await tester.enterText(find.byType(TextField).last, 'رقم قديم');
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('سجّل المراجعة'));
      expect(h.transport.sent(door).single.jsonBody, {
        'verdict': 'faults',
        'fault': 'figure',
        'note': 'رقم قديم',
      });
    });

    testWidgets('ليست له: يُقال ما تنتظره ولا زر', (tester) async {
      await task(tester, 'wf9_review_wait');
      expect(find.text('تنتظر مراجعة مستقلة قبل قبولها'), findsOneWidget);
      expect(find.text('سليمة'), findsNothing);
      expect(find.text('فيها عيب'), findsNothing);
    });

    testWidgets('حُسمت: الحكم ومن راجع والعيب', (tester) async {
      await task(tester, 'wf9_review_fault');
      expect(has('فيها عيب، راجعها مراجع'), findsOneWidget);
      expect(find.text('رقم خاطئ'), findsOneWidget);
      expect(find.text('رقم المخزون قديم'), findsOneWidget);
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });

    testWidgets('خادم أقدم بلا مراجعة: لا قسم لها', (tester) async {
      await openOps(tester, '/ops/workforce/tasks/t1', {
        '$_home/tasks/t1': 'workforce_task',
      });
      expect(find.text('المراجعة المستقلة'), findsNothing);
    });
  });

  group('التفويض', () {
    _Map held(bool can) {
      final d = fxData('wf9_mandate');
      return {
        ...d,
        'mandate': {...d['mandate'] as _Map, 'can_write': can},
      };
    }

    final id = (fxData('wf9_mandate')['employee'] as Map)['id'] as String;
    Future<TestHarness> open(
      WidgetTester tester,
      _Map d, {
      void Function(ScriptedHttpClient t)? wire,
    }) => openOps(
      tester,
      '/ops/workforce/$id',
      const {},
      wire: (t) {
        t.onData('GET $_home/$id', d);
        wire?.call(t);
      },
    );

    testWidgets('المالك يسحبه بتأكيد واحد وسببه', (tester) async {
      final door = 'POST $_home/$id/mandate/withdraw';
      final h = await open(
        tester,
        held(true),
        wire: (t) => t.on(door, (_) => fx('wf9_mandate_off')),
      );
      expect(has('الجولات: 0 من 2'), findsOneWidget);
      await tapOn(tester, find.text('اسحب التفويض'));
      expect(has('سحب تفويض فهد؟'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'تغيّرت الخطة');
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('اسحبه الآن'));
      expect(h.transport.sent(door).single.jsonBody, {'why': 'تغيّرت الخطة'});
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });

    testWidgets('غير المالك يقرؤه ولا زر', (tester) async {
      await open(tester, held(false));
      expect(has('راقب بعدنا عن خطة نمو المتجر'), findsOneWidget);
      expect(find.text('اسحب التفويض'), findsNothing);
    });

    testWidgets('رُدّ السحب: يُقال ولا يُقال «سُحب»', (tester) async {
      await open(
        tester,
        held(true),
        wire: (t) => t.on(
          'POST $_home/$id/mandate/withdraw',
          (_) => fx('wf9_mandate_403', 403),
        ),
      );
      await tapOn(tester, find.text('اسحب التفويض'));
      await tester.enterText(find.byType(TextField).last, 'سبب');
      await tester.pumpAndSettle();
      await tester.tap(find.text('اسحبه الآن'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('سُحب التفويض'), findsNothing);
      expect(find.text('لا صلاحية لك على هذه العملية'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('مسحوب: يُقال السبب، ولا سحب لما ليس قائماً', (tester) async {
      await open(tester, {
        ...fxData('wf9_mandate'),
        'mandate': fxData('wf9_mandate_off')['mandate'],
      });
      expect(find.text('سُحب تفويضه'), findsOneWidget);
      expect(find.text('اسحب التفويض'), findsNothing);
    });
  });

  group('الآراء', () {
    testWidgets('في القرار: استشارية، والدليل المسحوب يُقال', (tester) async {
      await _voices(tester, 'decisions', fxData('wf9_voices_decision'));
      expect(has('آراء استشارية لا تغيّر القرار'), findsOneWidget);
      expect(has('سُحب دليل بُني عليه'), findsNWidgets(2));
      expect(has('هل نبدأ في مارس؟'), findsNWidgets(2));
      expect(find.text('أقرّه قراراً'), findsNothing);
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });

    testWidgets('يُسألون بسقف ومشروع، والأرقام العربية تُقبل', (tester) async {
      final h = await _voices(
        tester,
        'decisions',
        fxData('wf9_voices_ask'),
        wire: (t) => t.on(
          'POST $_home/voices/decisions/x1',
          (_) => fx('wf9_voices_ask'),
        ),
      );
      await tapOn(tester, find.text('اسأل عن رأيهم'));
      final send = find.widgetWithText(FilledButton, 'اسألهم');
      await tapOn(tester, find.byType(CheckboxListTile).first);
      await tester.enterText(find.byType(TextField).last, '٠٫٥');
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      await tapOn(tester, find.byType(DropdownButtonFormField<String>));
      await tapOn(tester, find.text('تشغيل').last);
      await tapOn(tester, send);
      final d = fxData('wf9_voices_ask');
      expect(
        h.transport.sent('POST $_home/voices/decisions/x1').single.jsonBody,
        {
          'employees': [((d['who'] as List).first as Map)['id']],
          'cap': '0.5',
          'project': ((d['projects'] as List).first as Map)['id'],
        },
      );
    });

    testWidgets('رُدّ السؤال: يبقى ما كُتب وسبب الرد', (tester) async {
      await _voices(
        tester,
        'decisions',
        {...fxData('wf9_voices_ask'), 'needs_project': false},
        wire: (t) => t.on(
          'POST $_home/voices/decisions/x1',
          (_) => fx('wf9_voices_cap_422', 422),
        ),
      );
      await tapOn(tester, find.text('اسأل عن رأيهم'));
      await tapOn(tester, find.byType(CheckboxListTile).first);
      await tester.enterText(find.byType(TextField).last, '3');
      await tester.pumpAndSettle();
      await tapOn(tester, find.widgetWithText(FilledButton, 'اسألهم'));
      expect(has('اكتب سقف كلفة الجلسة'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('سطر من ورقة الاجتماع يُقرّ بتأكيد يعرض نصه', (tester) async {
      final v = (fxData('wf9_voices_meeting')['voices'] as List).first as Map;
      final line = (v['lines'] as List).first as Map;
      final door = 'POST $_home/voices/${v['id']}/adopt';
      final h = await _voices(
        tester,
        'meetings',
        fxData('wf9_voices_meeting'),
        wire: (t) => t.on(door, (_) => fx('wf9_voices_adopted')),
      );
      expect(has('لا يصير قراراً حتى يقرّه إنسان'), findsOneWidget);
      await tapOn(tester, find.text('أقرّه قراراً').first);
      expect(find.text('إقرار هذا قراراً باسمك؟'), findsOneWidget);
      expect(find.text(line['text'] as String), findsNWidgets(2));
      await tapOn(tester, find.text('أقرّه قراراً').last);
      expect(h.transport.sent(door).single.jsonBody, {'key': line['key']});
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });

    testWidgets('ما أُقرّ لا يُقرّ ثانية', (tester) async {
      await _voices(tester, 'meetings', fxData('wf9_voices_adopted'));
      expect(find.text('أُقرّ'), findsOneWidget);
      expect(find.text('أقرّه قراراً'), findsOneWidget);
    });

    testWidgets('بابها في القرار حين يجيب الخادم وحده', (tester) async {
      await openOps(tester, '/ops/decisions/d1', {
        'ops/decisions/d1': 'decision',
        '$_home/voices/decisions/d1': 'wf9_voices_decision',
      });
      expect(find.text('آراء الموظفين الرقميين'), findsOneWidget);
      expect(find.text('رأيان'), findsOneWidget);
    });

    testWidgets('وفي سجل الاجتماع بورقته', (tester) async {
      await openOps(
        tester,
        '/r/meetings/m1',
        {'$_home/voices/meetings/m1': 'wf9_voices_meeting'},
        wire: (t) {
          final schema = schemaPayload();
          final modules = schema['modules'] as List;
          t
            ..onData('GET schema', {
              ...schema,
              'modules': [
                ...modules,
                {...modules.first as _Map, 'key': 'meetings'},
              ],
            })
            ..onData('GET meetings/m1/actions', {'actions': <dynamic>[]})
            ..onData('GET meetings/m1', {
              'id': 'm1',
              'title': 'اجتماع الفروع',
              'version': 1,
            });
        },
      );
      expect(find.text('أوراق الموظفين الرقميين للاجتماع'), findsOneWidget);
      expect(find.text('ورقة واحدة'), findsOneWidget);
    });

    testWidgets('لا يجيب: لا باب ولا خطأ', (tester) async {
      await openOps(
        tester,
        '/ops/decisions/d1',
        {'ops/decisions/d1': 'decision'},
        wire: (t) => t.on(
          'GET $_home/voices/decisions/d1',
          (_) => fx('wf9_mandate_403', 404),
        ),
      );
      expect(find.text('آراء الموظفين الرقميين'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  // رد ضاع بعد أن أُرسل: لا يُعرف أنُفذ أم لا.
  group('رد ضائع', () {
    final ask = 'POST $_home/voices/decisions/x1';

    Future<void> fill(WidgetTester tester, int who) async {
      await tapOn(tester, find.text('اسأل عن رأيهم'));
      await tapOn(tester, find.byType(CheckboxListTile).at(who));
      await tester.enterText(find.byType(TextField).last, '2');
      await tester.pumpAndSettle();
      await tapOn(tester, find.widgetWithText(FilledButton, 'اسألهم'));
    }

    Future<void> close(WidgetTester tester) async {
      await tester.tapAt(const Offset(200, 5));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }

    testWidgets(
      'السؤال: تُقرأ الصفحة، والثاني بالمفتاح نفسه ولو تغير من يُسأل',
      (tester) async {
        var lost = true;
        final h = await _voices(
          tester,
          'decisions',
          {...fxData('wf9_voices_ask'), 'needs_project': false},
          wire: (t) => t.on(ask, (r) {
            if (lost) throw http.ClientException('ضاع الرد', r.url);
            return apiError('IDEMPOTENCY_KEY_REUSED', 422);
          }),
        );
        await fill(tester, 0);
        final sent = h.transport.sent(ask).length;
        final key = h.transport.sent(ask).first.headers['Idempotency-Key'];
        expect(key, isNotNull);
        final read = _seen(h, 'GET $_home/voices/decisions/x1');
        await close(tester);
        expect(_seen(h, 'GET $_home/voices/decisions/x1'), read + 1);
        lost = false;

        await tapOn(tester, find.text('اسأل عن رأيهم'));
        await tapOn(tester, find.byType(CheckboxListTile).at(1));
        await tester.enterText(find.byType(TextField).last, '2');
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'اسألهم'));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        // الأول كان قد وصل: يُقال، ولا «أُرسل».
        expect(has('سؤالك السابق كان قد وصل'), findsOneWidget);
        expect(find.text('أُرسل السؤال'), findsNothing);
        await tester.pumpAndSettle(const Duration(seconds: 5));
        final all = h.transport.sent(ask);
        expect(all.length, greaterThan(sent));
        expect(all.last.jsonBody, isNot(all.first.jsonBody));
        expect({for (final r in all) r.headers['Idempotency-Key']}, {key});

        // عُرف المصير: سؤال بعده فعل جديد.
        await fill(tester, 1);
        expect(
          h.transport.sent(ask).last.headers['Idempotency-Key'],
          isNot(key),
        );
      },
    );

    testWidgets('أُغلقت الورقة قبل الرد: لا سؤال حتى يعود وتُقرأ الصفحة', (
      tester,
    ) async {
      final reply = Completer<List<int>>();
      final h = await _voices(tester, 'decisions', {
        ...fxData('wf9_voices_ask'),
        'needs_project': false,
      }, wire: (t) => t.onStream(ask, () => Stream.fromFuture(reply.future)));
      await tapOn(tester, find.text('اسأل عن رأيهم'));
      await tapOn(tester, find.byType(CheckboxListTile).first);
      await tester.enterText(find.byType(TextField).last, '2');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'اسألهم'));
      await tester.pump();
      await tester.tapAt(const Offset(200, 5));
      await tester.pumpAndSettle();
      final button = find.ancestor(
        of: find.text('اسأل عن رأيهم'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      );
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      final read = _seen(h, 'GET $_home/voices/decisions/x1');
      reply.complete(fx('wf9_voices_ask').bodyBytes);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(_seen(h, 'GET $_home/voices/decisions/x1'), read + 1);
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    });

    testWidgets('طلب الخطة: تُقرأ القائمة قبل طلب آخر', (tester) async {
      final h = await openOps(
        tester,
        '/ops/workforce',
        {_home: 'wf9_plan_home'},
        wire: (t) => t.on(
          'POST $_home/plans',
          (r) => throw http.ClientException('ضاع الرد', r.url),
        ),
      );
      await tapOn(tester, find.text('اطلب عملاً يُقسم عليهم'));
      await tester.enterText(find.byType(TextField).last, 'الرفوف تكاد تفرغ');
      await tester.pumpAndSettle();
      await tapOn(tester, find.widgetWithText(FilledButton, 'اعرض خطته'));
      final read = _seen(h, 'GET $_home');
      await close(tester);
      expect(_seen(h, 'GET $_home'), read + 1);
    });
  });

  group('سُحبت الصلاحية والشاشة مفتوحة', () {
    for (final (path, fixture, text) in [
      ('day', 'wf9_day', 'بيدهم الآن'),
      ('learning', 'wf9_learning', 'سياسة المخزون'),
    ]) {
      testWidgets('$path: التحديث المرفوض يمحو المعروض', (tester) async {
        var ok = true;
        await openOps(
          tester,
          '/ops/workforce/$path',
          const {},
          wire: (t) => t.on(
            'GET $_home/$path',
            (_) => ok ? fx(fixture) : fx('wf9_mandate_403', 403),
          ),
        );
        expect(find.text(text), findsOneWidget);
        ok = false;
        await pullToRefresh(tester);
        expect(find.text(text), findsNothing);
      });
    }
  });

  testWidgets('باب الآراء: انقطاع ليس رفضاً، ويُسأل مع كل تحديث', (
    tester,
  ) async {
    http.Response Function()? answer;
    await openOps(
      tester,
      '/ops/decisions/d1',
      {'ops/decisions/d1': 'decision'},
      wire: (t) => t.on(
        'GET $_home/voices/decisions/d1',
        (r) => switch (answer) {
          null => throw http.ClientException('انقطع', r.url),
          final say => say(),
        },
      ),
    );
    final door = find.text('آراء الموظفين الرقميين');
    expect(door, findsNothing);
    answer = () => fx('wf9_voices_decision');
    await pullToRefresh(tester);
    expect(door, findsOneWidget);
    answer = null;
    await pullToRefresh(tester);
    expect(door, findsOneWidget);
    answer = () => fx('wf9_mandate_403', 403);
    await pullToRefresh(tester);
    expect(door, findsNothing);
  });
}
