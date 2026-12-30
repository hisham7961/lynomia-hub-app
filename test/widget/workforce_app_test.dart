/// الموظفون الرقميون على الهاتف — على ردود الخادم v2.639.0 كما خرجت منه.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/design/shapes.dart';
import 'package:lynomia_hub_app/features/ops/company_parts.dart';
import 'package:lynomia_hub_app/features/ops/workforce_screens.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

const _path = '/ops/workforce';
const _saad = '4083d737-9b37-4827-be58-6d54e791294f';
const _khaled = '7b2eea81-45fe-4010-a472-0025d7246070';
const _task = '2c40a882-e68c-47fb-bdb3-d898ed0692fb';
const _run = 'ca54efd9-5347-4ce6-ba5f-e07d2323a51a';

String _hold(String fixture) =>
    ((fxData(fixture)['holds'] as List).single as Map)['id'] as String;

Future<void> _write(WidgetTester tester, String why, String action) async {
  await tester.enterText(find.byType(TextField), why);
  await tester.pumpAndSettle();
  await tapOn(tester, find.widgetWithText(FilledButton, action));
}

void main() {
  group('الباب', () {
    for (final open in [true, false]) {
      testWidgets(open ? 'لمن يقول الخادم إنه له' : 'يغيب عمن لا يفتحه', (
        tester,
      ) async {
        await openOps(
          tester,
          '/domains',
          {'ops/workforce': 'workforce'},
          wire: (t) => t.onData('GET ops/overview', {
            'access': {'workforce': open},
          }),
        );
        final door = find.text('الموظفون الرقميون');
        expect(door, open ? findsOneWidget : findsNothing);
        if (!open) return;
        await tapOn(tester, door);
        expect(find.byType(WorkforceScreen), findsOneWidget);
      });
    }

    testWidgets('إشعار شروط تنتظر الموافقة يفتح قسمهم، والمسودة تفتح مهمتها', (
      tester,
    ) async {
      final items = (fxData('workforce_notifications')['notifications'] as List)
          .cast<Map<String, dynamic>>();
      final terms = items.firstWhere((n) => '${n['text']}'.contains('«هند»'));
      final h = await openOps(
        tester,
        '/notifications',
        {
          'notifications': 'workforce_notifications',
          'ops/workforce': 'workforce',
        },
        wire: (t) => t.onData('POST notifications/${terms['id']}/read', {
          'read': true,
          'unread': 8,
          'target': null,
          'screen': null,
        }),
      );
      await tapOn(tester, has('«هند»'));
      await tapOn(tester, find.text('فتح'));
      expect(find.byType(WorkforceScreen), findsOneWidget);
      expect(h.transport.sent('GET ops/workforce'), hasLength(1));
    });
  });

  group('القائمة', () {
    testWidgets('من هم وحال كل منهم بسببه، وما ينتظر إنساناً أولاً', (
      tester,
    ) async {
      await openOps(tester, _path, {'ops/workforce': 'workforce'});
      expect(
        find.text('يقرؤون ويكتبون مسودات، والقرار لإنسان.'),
        findsOneWidget,
      );
      expect(find.text('ينتظر إنساناً'), findsOneWidget);
      expect(find.text('شروط هند، النسخة 1'), findsOneWidget);
      expect(find.text('ماذا سينفد قبل وصول الطلبية؟'), findsOneWidget);
      expect(has('بلغ سقف كلفته المعتمد'), findsOneWidget);
      // حال كل موظف بكلمة، ثم سببه أو ما بيده.
      expect(find.text('موقوف'), findsOneWidget);
      expect(
        find.text('نراجع أرقام المبيعات بعد تغيير الأسعار'),
        findsOneWidget,
      );
      expect(find.text('ينتظر دوره'), findsOneWidget);
      expect(
        find.text('قارن مبيعات ديسمبر بنوفمبر وقل أين انخفضت'),
        findsOneWidget,
      );
      expect(find.text('لا عمل بيده'), findsNWidgets(2));
      expect(find.text('لم تُعتمد شروطه بعد'), findsOneWidget);
      expect(find.text('شروط تنتظر الاعتماد، النسخة 1'), findsOneWidget);
      expect(find.text('ينتظر إنساناً: 1'), findsNWidgets(2));
      // المنتهي في مكانه، بلا كلفة ولا حال عمل.
      expect(find.text('انتهى عملهم'), findsOneWidget);
      expect(
        find.text('${ltr('0.001')} دولار هذا الشهر من سقف ${ltr('5')} دولار'),
        findsOneWidget,
      );
      // لا إيقاف أوسع لمن لا يملكه.
      expect(find.text('إيقاف أوسع'), findsNothing);
    });

    testWidgets('كل سطر ينتظر يفتح موضع قراره', (tester) async {
      await openOps(tester, _path, {
        'ops/workforce': 'workforce',
        'ops/workforce/tasks/$_task': 'workforce_task',
        'ops/workforce/327fd13a-05bb-4fee-b835-bbf090e1211c':
            'workforce_employee_draft',
      });
      await tapOn(tester, find.text('ماذا سينفد قبل وصول الطلبية؟'));
      expect(find.byType(WorkforceTaskScreen), findsOneWidget);
      goBack(tester);
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('شروط هند، النسخة 1'));
      expect(find.byType(WorkforceEmployeeScreen), findsOneWidget);
      expect(
        find.text('القرار فيها لك. تُقرأ وتُعتمد في Hub على الويب.'),
        findsOneWidget,
      );
    });

    testWidgets('الكلفة لمن يراها وحده', (tester) async {
      await openOps(tester, _path, {'ops/workforce': 'workforce_held'});
      expect(has('هذا الشهر'), findsNothing);
      expect(has('دولار'), findsNothing);
    });

    testWidgets('النماذج لا تعمل: يُقال، ولا يبقى أحد «يعمل»', (tester) async {
      await openOps(tester, _path, {'ops/workforce': 'workforce_off'});
      expect(
        find.text('لا يعملون الآن: بوابة النماذج غير مهيّأة'),
        findsOneWidget,
      );
      expect(find.text('لا يعمل الآن'), findsOneWidget);
      expect(find.text('يعمل'), findsNothing);
      expect(
        find.text('قدرة «الموظفون الرقميون» مطفأة لهذه الشركة'),
        findsOneWidget,
      );
    });

    testWidgets('الفارغ يقول كيف يبدأ، والممنوع منع لا عطل', (tester) async {
      await openOps(tester, _path, {'ops/workforce': 'workforce_empty'});
      expect(find.text('لا موظف رقمي تراه'), findsOneWidget);
      expect(find.text('إيقاف أوسع'), findsNothing);
    });

    testWidgets('403 بلا قائمة', (tester) async {
      await openOps(
        tester,
        _path,
        {},
        wire: (t) => t.on('GET ops/workforce', (_) => fx('forbidden', 403)),
      );
      expect(find.text('لا صلاحية لك على هذه العملية'), findsOneWidget);
      expect(find.text('ينتظر إنساناً'), findsNothing);
    });

    testWidgets('بلا اتصال: يُقال، والإعادة تقرأ', (tester) async {
      var down = true;
      await openOps(
        tester,
        _path,
        {},
        wire: (t) => t.on('GET ops/workforce', flaky('workforce', () => down)),
      );
      expect(find.text('سعد'), findsNothing);
      down = false;
      await tapOn(tester, find.text('إعادة المحاولة'));
      expect(find.text('سعد'), findsOneWidget);
    });
  });

  group('الإيقاف', () {
    testWidgets('إيقاف الشركة كلها بسببه، لمن يملكه، بمفتاح لا يتكرر', (
      tester,
    ) async {
      final h = await openOps(
        tester,
        _path,
        {'ops/workforce': 'workforce_admin'},
        wire: (t) =>
            t.on('POST ops/workforce/holds', (_) => fx('workforce_hold', 201)),
      );
      await tapOn(tester, find.text('كل الموظفين الرقميين في صيدليات الواحة'));
      // بلا سبب لا زر.
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'أوقف الآن'),
            )
            .onPressed,
        isNull,
      );
      await _write(tester, 'نغيّر النموذج', 'أوقف الآن');
      final sent = h.transport.sent('POST ops/workforce/holds').single;
      expect(sent.jsonBody, {
        'scope': 'company',
        'company': '728397cf-1d0b-4aee-bc78-086264c5d72a',
        'why': 'نغيّر النموذج',
      });
      expect(sent.headers['Idempotency-Key'], isNotEmpty);
      // الحال يُقرأ من جديد بعد الفعل.
      expect(h.transport.sent('GET ops/workforce'), hasLength(2));
    });

    testWidgets('إيقاف قائم: سببه ومن أمر به، ورفعه لمن يملكه وحده', (
      tester,
    ) async {
      final id = _hold('workforce_held');
      final h = await openOps(
        tester,
        _path,
        {'ops/workforce': 'workforce_held'},
        wire: (t) => t.on(
          'POST ops/workforce/holds/$id/lift',
          (_) => fx('workforce_lift'),
        ),
      );
      expect(
        find.text('عمل الموظفين الرقميين في صيدليات الواحة موقوف'),
        findsOneWidget,
      );
      expect(has('نغيّر النموذج هذا الأسبوع'), findsWidgets);
      expect(has('بأمر يوسف الراشد'), findsOneWidget);
      await tapOn(tester, find.text('ارفع الإيقاف'));
      await _write(tester, 'انتهى التغيير', 'ارفع الإيقاف');
      expect(
        h.transport.sent('POST ops/workforce/holds/$id/lift').single.jsonBody,
        {'why': 'انتهى التغيير'},
      );
    });

    testWidgets('ما كُتب سبباً للإيقاف لا يُعرض سبباً لرفعه', (tester) async {
      var held = false;
      await openOps(
        tester,
        _path,
        {},
        wire: (t) => t
          ..on(
            'GET ops/workforce',
            (_) => fx(held ? 'workforce_held' : 'workforce_admin'),
          )
          // سبقه غيره إلى الإيقاف.
          ..on('POST ops/workforce/holds', (_) {
            held = true;
            return fx('workforce_hold_403', 403);
          }),
      );
      await tapOn(tester, find.text('كل الموظفين الرقميين في صيدليات الواحة'));
      await _write(tester, 'أراجع مصدر المخزون', 'أوقف الآن');
      await tapOn(tester, find.text('ارفع الإيقاف'));
      expect(find.text('سبب رفع الإيقاف'), findsOneWidget);
      expect(find.text('أراجع مصدر المخزون'), findsNothing);
    });

    testWidgets('من لا يملك الرفع يقرأ السبب بلا زر', (tester) async {
      await openOps(tester, _path, {'ops/workforce': 'workforce_held_reader'});
      expect(has('بأمر يوسف الراشد'), findsOneWidget);
      expect(find.text('ارفع الإيقاف'), findsNothing);
    });

    testWidgets('إيقاف موظف واحد، والرفض من الخادم يُقال ويبقى ما كُتب', (
      tester,
    ) async {
      var deny = true;
      final h = await openOps(
        tester,
        '$_path/$_saad',
        {'ops/workforce/$_saad': 'workforce_employee'},
        wire: (t) => t.on(
          'POST ops/workforce/holds',
          (_) =>
              deny ? fx('workforce_hold_403', 403) : fx('workforce_hold', 201),
        ),
      );
      await tapOn(tester, find.text('أوقف عمله'));
      await _write(tester, 'أراجع مصدر المخزون', 'أوقف الآن');
      expect(find.text('لا صلاحية لك على هذه العملية'), findsOneWidget);
      deny = false;
      await tapOn(tester, find.text('أوقف عمله'));
      expect(find.text('أراجع مصدر المخزون'), findsOneWidget);
      await tapOn(tester, find.widgetWithText(FilledButton, 'أوقف الآن'));
      final sent = h.transport.sent('POST ops/workforce/holds');
      expect(sent.last.jsonBody, {
        'scope': 'deployment',
        'deployment': _saad,
        'why': 'أراجع مصدر المخزون',
      });
    });
  });

  group('الموظف', () {
    testWidgets('شروطه السارية بنصها، وعمله بجولاته', (tester) async {
      await openOps(tester, '$_path/$_saad', {
        'ops/workforce/$_saad': 'workforce_employee',
      });
      expect(find.text('شروطه السارية، النسخة 1'), findsOneWidget);
      expect(find.text('ما سينفد من المخزون ومتى'), findsOneWidget);
      expect(
        find.text('ابدأ بما ينفد خلال أسبوع. لا تذكر الأصناف الموسمية.'),
        findsOneWidget,
      );
      expect(
        find.text('${ltr('1')} دولار للجولة، و${ltr('5')} دولار للشهر'),
        findsOneWidget,
      );
      expect(has('كُتبت بيد يوسف الراشد'), findsOneWidget);
      expect(has('اعتُمدت بيد مريم الخالد'), findsOneWidget);
      // لا يبدأ بنفسه: لا سطر فارغ.
      expect(find.text('متى يبدأ بنفسه'), findsNothing);
      expect(find.text('ماذا سينفد قبل وصول الطلبية؟'), findsNWidgets(2));
      expect(has('الجولة 2'), findsOneWidget);
      expect(find.text('منذ بدأ: ${ltr('0.001')} دولار'), findsOneWidget);
    });

    testWidgets('من يبدأ بنفسه يُقال متى', (tester) async {
      await openOps(tester, '$_path/$_saad', {
        'ops/workforce/$_saad': 'workforce_employee_weekly',
      });
      expect(find.text('متى يبدأ بنفسه'), findsOneWidget);
    });

    testWidgets('من لا يرى الكلفة لا يرى لها قسماً', (tester) async {
      await openOps(tester, '$_path/$_saad', {
        'ops/workforce/$_saad': 'workforce_employee_nocost',
      });
      expect(find.text('عمله'), findsOneWidget);
      expect(find.text('كلفته'), findsNothing);
      expect(has('منذ بدأ'), findsNothing);
    });

    testWidgets('موقوف: سببه، ورفعه، ولا زر إيقاف ثانٍ', (tester) async {
      await openOps(tester, '$_path/$_khaled', {
        'ops/workforce/$_khaled': 'workforce_employee_held',
      });
      expect(find.text('عمله موقوف'), findsOneWidget);
      expect(find.text('ارفع الإيقاف'), findsOneWidget);
      expect(find.text('أوقف عمله'), findsNothing);
      expect(find.text('لم تُسند إليه مهمة بعد.'), findsOneWidget);
    });

    testWidgets('غير موجود', (tester) async {
      await openOps(
        tester,
        '$_path/x',
        {},
        wire: (t) => t.on('GET ops/workforce/x', (_) => fx('not_found', 404)),
      );
      expect(find.byType(FilledButton), findsOneWidget); // إعادة المحاولة
      expect(find.text('عمله'), findsNothing);
    });
  });

  group('المهمة', () {
    testWidgets('المسودة بمصادرها، وما لا مصدر له موسوم', (tester) async {
      await openOps(tester, '$_path/tasks/$_task', {
        'ops/workforce/tasks/$_task': 'workforce_task',
      });
      expect(find.byType(Paper), findsOneWidget);
      expect(
        find.text(
          'كريم الشمس يكفي 3 أيام، ولا طلب له في الطريق ${ltr('[1]')}.',
        ),
        findsOneWidget,
      );
      expect(has('بلا مصدر\u00A0'), findsOneWidget);
      expect(has('[#'), findsNothing);
      expect(has('[بلا مصدر]'), findsNothing);
      expect(
        find.text('طُلب منه إصلاح: اذكر كم يكفي كل صنف، وهل له طلب في الطريق.'),
        findsOneWidget,
      );
      expect(has('فيها أقوال بلا مصدر'), findsOneWidget);
      expect(find.text('ما سينفد من المخزون ومتى'), findsOneWidget);
      expect(find.text('اطلب كريم الشمس من المورّد'), findsOneWidget);
      expect(
        find.text('يُعتمد الاقتراح أو يُرفض في Hub على الويب.'),
        findsOneWidget,
      );
      expect(find.text('كلفة الجولة ${ltr('0.0005')} دولار'), findsOneWidget);
      // الجولة السابقة مطوية، ومتنها بلمسة: مسودتها ومن قرر ولماذا.
      expect(has('والمقترح طلب 88 وحدة ${ltr('[1]')}'), findsNothing);
      await tapOn(tester, find.text('الجولة 1'));
      expect(has('والمقترح طلب 88 وحدة ${ltr('[1]')}'), findsOneWidget);
      expect(find.text('بقرار مريم الخالد'), findsOneWidget);
    });

    testWidgets('القبول بعد تأكيد يقول ما يحدث، ثم الحال من الخادم', (
      tester,
    ) async {
      var done = false;
      final h = await openOps(
        tester,
        '$_path/tasks/$_task',
        {},
        wire: (t) => t
          ..on(
            'GET ops/workforce/tasks/$_task',
            (_) => fx(done ? 'workforce_task_done' : 'workforce_task'),
          )
          ..on('POST ops/workforce/runs/$_run/accept', (_) {
            done = true;
            return fx('workforce_accept');
          }),
      );
      await tapOn(tester, find.text('اقبلها وأكمل المهمة'));
      expect(
        find.text('تكتمل بها المهمة «ماذا سينفد قبل وصول الطلبية؟».'),
        findsOneWidget,
      );
      await tapOn(tester, find.text('إلغاء'));
      expect(h.transport.sent('POST ops/workforce/runs/$_run/accept'), isEmpty);
      await tapOn(tester, find.text('اقبلها وأكمل المهمة'));
      await tapOn(tester, find.text('اقبلها'));
      expect(
        h.transport
            .sent('POST ops/workforce/runs/$_run/accept')
            .single
            .headers['Idempotency-Key'],
        isNotEmpty,
      );
      expect(find.text('قُبلت'), findsOneWidget);
      expect(find.text('اقبلها وأكمل المهمة'), findsNothing);
    });

    testWidgets('حُسمت قبلك: رسالة الخادم بـcode ثم الحال الجديد', (
      tester,
    ) async {
      var asked = 0;
      await openOps(
        tester,
        '$_path/tasks/$_task',
        {},
        wire: (t) => t
          ..on(
            'GET ops/workforce/tasks/$_task',
            (_) => fx(asked++ == 0 ? 'workforce_task' : 'workforce_task_done'),
          )
          ..on(
            'POST ops/workforce/runs/$_run/accept',
            (_) => fx('workforce_accept_422', 422),
          ),
      );
      await tapOn(tester, find.text('اقبلها وأكمل المهمة'));
      await tapOn(tester, find.text('اقبلها'));
      expect(find.text('حُسمت هذه المسودة من قبل'), findsOneWidget);
      expect(find.text('اقبلها وأكمل المهمة'), findsNothing);
    });

    testWidgets('الإعادة بسبب', (tester) async {
      final h = await openOps(
        tester,
        '$_path/tasks/$_task',
        {'ops/workforce/tasks/$_task': 'workforce_task'},
        wire: (t) => t.on(
          'POST ops/workforce/runs/$_run/return',
          (_) => fx('workforce_return'),
        ),
      );
      await tapOn(tester, find.text('أعدها بسبب'));
      await _write(tester, 'اذكر التاريخ', 'أعدها إليه');
      expect(
        h.transport
            .sent('POST ops/workforce/runs/$_run/return')
            .single
            .jsonBody,
        {'why': 'اذكر التاريخ'},
      );
    });

    testWidgets('مسودة من مصادر لا يراها القارئ: لا نص ولا قرار', (
      tester,
    ) async {
      await openOps(tester, '$_path/tasks/$_task', {
        'ops/workforce/tasks/$_task': 'workforce_task_hidden',
      });
      expect(has('من مصادر لا تراها'), findsOneWidget);
      expect(find.byType(Paper), findsNothing);
      expect(find.text('اقبلها وأكمل المهمة'), findsNothing);
      expect(find.text('أعدها بسبب'), findsNothing);
    });

    testWidgets('تعذرت: سببها، وأين يُعاد تشغيلها، بلا زر ميت', (tester) async {
      await openOps(tester, '$_path/tasks/$_task', {
        'ops/workforce/tasks/$_task': 'workforce_task_blocked',
      });
      expect(has('بلغ سقف كلفته المعتمد'), findsOneWidget);
      expect(
        find.text('تحتاج إنساناً: يُعاد تشغيلها في Hub على الويب.'),
        findsOneWidget,
      );
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(OutlinedButton), findsNothing);
    });
  });

  group('قائمة المهام وسجلها', () {
    void tasks(ScriptedHttpClient t) => t
      ..on('GET schema', (_) => fx('workforce_schema'))
      ..on('GET tasks', (_) => fx('workforce_tasks'))
      ..on('GET tasks/$_task', (_) => fx('workforce_task_record'))
      ..onData('GET tasks/$_task/actions', {'actions': <dynamic>[]});

    testWidgets('كل مهمة عند موظف رقمي معلّمة، وغيرها لا', (tester) async {
      await openOps(
        tester,
        '/m/tasks',
        {},
        wire: (t) {
          tasks(t);
          final rows = [
            ...(fxDataList('workforce_tasks')),
            {
              'id': 'h1',
              'title': 'مهمة عند إنسان',
              'status': 'جديدة',
              'assigneeId': 'u1',
              'assignee_deployment_id': null,
            },
          ];
          t.on('GET tasks', (_) => rawJson({'data': rows}));
        },
      );
      final digital = fxDataList('workforce_tasks').length;
      expect(find.text('مهمة عند إنسان'), findsOneWidget);
      expect(find.text('موظف رقمي'), findsNWidgets(digital));
    });

    testWidgets('السجل يقول من يعملها وأين وصلت ويفتح جولاتها', (tester) async {
      await openOps(tester, '/r/tasks/$_task', {
        'ops/workforce/tasks/$_task': 'workforce_task',
      }, wire: tasks);
      expect(find.text('عمل الموظف الرقمي'), findsOneWidget);
      expect(has('سعد'), findsOneWidget);
      expect(has('مسودة تنتظر قرار إنسان'), findsOneWidget);
      // المسؤول ليس حقلاً فارغاً: يعملها موظف رقمي.
      await tapOn(tester, has('حقول فارغة'));
      expect(has('المسؤول ·'), findsNothing);
      await tapOn(tester, find.text('عمل الموظف الرقمي'));
      expect(find.byType(WorkforceTaskScreen), findsOneWidget);
    });

    testWidgets('تعذر سؤال الخادم عن الجولات: يبقى الباب بلا اسم', (
      tester,
    ) async {
      await openOps(
        tester,
        '/r/tasks/$_task',
        {},
        wire: (t) {
          tasks(t);
          t.on('GET ops/workforce/tasks/$_task', (_) => fx('forbidden', 403));
        },
      );
      expect(find.text('عمل الموظف الرقمي'), findsOneWidget);
      expect(has('سعد'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('عرض 320 بنص 1.3', () {
    for (final (path, key, name) in [
      (_path, 'ops/workforce', 'workforce'),
      (_path, 'ops/workforce', 'workforce_held'),
      ('$_path/$_saad', 'ops/workforce/$_saad', 'workforce_employee'),
      ('$_path/tasks/$_task', 'ops/workforce/tasks/$_task', 'workforce_task'),
    ]) {
      for (final lang in ['ar', 'en']) {
        testWidgets('$name $lang', (tester) async {
          await openOps(tester, path, {key: name});
          await squeeze(tester, locale: lang);
          if (lang == 'ar') return;
          expect(
            Directionality.of(tester.element(find.byType(Scaffold).last)),
            TextDirection.ltr,
          );
          expect(has('\u2069،'), findsNothing);
        });
      }
    }
  });
}
