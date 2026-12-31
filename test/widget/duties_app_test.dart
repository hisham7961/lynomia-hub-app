/// الامتثال وخطط الاستمرارية على الهاتف — على ردود الخادم v2.639.0 كما خرجت منه.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:lynomia_hub_app/core/api/api_envelope.dart';
import 'package:lynomia_hub_app/core/ui/writing.dart';
import 'package:lynomia_hub_app/features/files/file_source.dart';
import 'package:lynomia_hub_app/features/ops/company_parts.dart';
import 'package:lynomia_hub_app/features/ops/compliance_screens.dart';
import 'package:lynomia_hub_app/features/ops/continuity_screens.dart';
import 'package:lynomia_hub_app/features/ops/evidence_form.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

const _list = '/ops/compliance';
final _dutyId = fxData('duty')['id'] as String;
final _duty = 'ops/compliance/compliance/$_dutyId';
final _attach = 'POST $_duty/evidence';
final _riskId = fxData('risk')['id'] as String;
final _risk = 'ops/compliance/issues/$_riskId';
final _planId = (fxData('continuity_plan')['plan'] as Map)['id'] as String;
final _plan = 'ops/continuity/$_planId';
final _record = 'POST $_plan/exercises';

const _denied = 'لا صلاحية لك على هذه العملية';

/// حقول الطلب المرفوع وملفه كما خرجا.
Map<String, String> _parts(RecordedRequest r) {
  final body = utf8.decode(r.bodyBytes, allowMalformed: true);
  return {
    for (final m in RegExp(
      r'name="(\w+)"(?:; filename="([^"]*)")?\r\n(?:.+\r\n)*\r\n([\s\S]*?)\r\n--',
    ).allMatches(body))
      m[1]!: m[2] == null ? m[3]! : '${m[2]}|${m[3]}',
  };
}

String _key(RecordedRequest r) => r.headers['Idempotency-Key'] ?? '';

/// يوم من منتقي الأيام: المعروض أولاً.
Future<void> _day(
  WidgetTester tester,
  String label, {
  bool next = false,
}) async {
  await tapOn(tester, find.widgetWithText(DayField, label));
  if (next) {
    await tester.tap(find.byTooltip('الشهر التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
  }
  await tester.tap(find.text('حسنًا'));
  await tester.pumpAndSettle();
}

/// نموذج الدليل فوق صفحة سجله، والملفات بيد الاختبار.
Future<(TestHarness, FakeFileSource)> _form(
  WidgetTester tester, {
  required ScriptHandler onSave,
  String Function()? record,
  String? path,
}) async {
  final files = FakeFileSource()..put('رخصة 2027.pdf', utf8.encode('%PDF-1'));
  final h = await openOps(
    tester,
    '/${path ?? _duty}',
    {},
    harness: TestHarness.create(fileSource: files),
    wire: (t) => t
      ..on('GET ${path ?? _duty}', (_) => fx(record?.call() ?? 'duty'))
      ..on('POST ${path ?? _duty}/evidence', onSave),
  );
  await tapOn(tester, find.text('أسند دليلاً'));
  expect(find.byType(EvidenceForm), findsOneWidget);
  return (h, files);
}

Future<void> _pickFile(WidgetTester tester) =>
    tapOn(tester, find.text('المستندات'));

Future<void> _send(WidgetTester tester) =>
    tapOn(tester, find.text('أسند الملف'));

/// نموذج التمرين فوق صفحة خطته.
Future<TestHarness> _drill(
  WidgetTester tester, {
  required ScriptHandler onSave,
  String Function()? plan,
}) async {
  final h = await openOps(
    tester,
    '/$_plan',
    {},
    wire: (t) => t
      ..on('GET $_plan', (_) => fx(plan?.call() ?? 'continuity_plan'))
      ..on(_record, onSave),
  );
  await tapOn(tester, find.text('سجّل تمريناً'));
  expect(find.byType(ExerciseForm), findsOneWidget);
  return h;
}

Future<void> _submit(WidgetTester tester) =>
    tapOn(tester, find.text('سجّل النتيجة'));

Finder _box(String label) => find.widgetWithText(TextField, label);

void main() {
  group('الباب', () {
    for (final (key, name, path, answer, type) in [
      (
        'compliance',
        'الامتثال والالتزامات',
        'ops/compliance',
        'duties',
        ComplianceScreen,
      ),
      (
        'continuity',
        'خطط الاستمرارية',
        'ops/continuity',
        'continuity',
        ContinuityScreen,
      ),
    ]) {
      for (final open in [true, false]) {
        testWidgets('$name: ${open ? 'لمن هو له' : 'يغيب عمن حُجب عنه'}', (
          tester,
        ) async {
          await openOps(
            tester,
            '/domains',
            {path: answer},
            wire: (t) => t.onData('GET ops/overview', {
              'access': {key: open},
            }),
          );
          expect(find.text(name), open ? findsOneWidget : findsNothing);
          if (!open) return;
          await tapOn(tester, find.text(name));
          expect(find.byType(type), findsOneWidget);
        });
      }
    }

    test('رابط الويب يفتح قسمه هنا، وقسم الخطط شاشة وحدها', () {
      String? to(Map<String, String> params) =>
          screenPath({'name': 'compliance', 'params': params});
      expect(
        to({'company': 'c1', 'tab': 'risks'}),
        '/ops/compliance?company=c1&tab=risks',
      );
      expect(
        to({'company': 'c1', 'tab': 'plans'}),
        startsWith('/ops/continuity?company=c1'),
      );
      expect(to({}), '/ops/compliance');
    });

    testWidgets('وجهة الويب تُفتح هنا لا في المتصفح', (tester) async {
      final boot = bootstrapPayload();
      final domain = ((boot['ia'] as Map)['domains'] as List).single as Map;
      ((domain['sections'] as List).single as Map)['destinations'] = [
        {
          'label': 'الامتثال',
          'type': 'center',
          'importance': 'secondary',
          'mobile': 'web_only',
          'route': 'compliance.board',
        },
      ];
      await openOps(tester, '/domains', {
        'ops/compliance': 'duties',
      }, wire: (t) => t.onData('GET bootstrap', boot));
      if (find.text('الامتثال').evaluate().isEmpty) {
        await tapOn(tester, find.text('الكيانات والعلاقات'));
      }
      await tapOn(tester, find.text('الامتثال'));
      expect(find.byType(ComplianceScreen), findsOneWidget);
    });
  });

  group('هذا الأسبوع', () {
    testWidgets('كل سطر بما فيه وما يُطلب، وبُعده من الخادم لا من الهاتف', (
      tester,
    ) async {
      await openOps(tester, _list, {'ops/compliance': 'duties'});
      expect(find.text('متأخر 18 يوماً'), findsOneWidget);
      expect(find.text('متأخر 9 أيام'), findsOneWidget);
      expect(find.text('بعد 6 أيام'), findsOneWidget);
      // ما بعُد موعده لا يُقال عنه رقم: سببه ليس الموعد.
      expect(has('52'), findsNothing);
      expect(find.text('المطلوب: جدّده وأسنِد دليلَه'), findsOneWidget);
      expect(find.text('التزام، المسؤول: مريم الخالد'), findsNWidgets(2));
      expect(
        find.text('إجراءات العمل والتقويم في Hub على الويب.'),
        findsOneWidget,
      );
      // شركة واحدة: لا مرشح.
      expect(find.text('صيدليات الواحة'), findsNothing);
    });

    testWidgets('كل سطر يفتح ما وراءه', (tester) async {
      final week = (fxData('duties')['week'] as List).cast<Map>();
      String of(String title) =>
          week.singleWhere((w) => w['title'] == title)['id'] as String;
      await openOps(tester, _list, {
        'ops/compliance': 'duties',
        'ops/compliance/issues/${of('انقطاع بوابة الدفع')}': 'risk_late',
        'ops/compliance/compliance/${of('رخصة البلدية')}': 'duty',
      });
      for (final (title, page) in [
        ('انقطاع بوابة الدفع', 'ما يثبت معالجة الخطر'),
        ('رخصة البلدية', 'الدليل والحالة'),
      ]) {
        await tapOn(tester, find.text(title));
        expect(find.byType(DutyScreen), findsOneWidget);
        expect(find.text(page), findsOneWidget);
        goBack(tester);
        await tester.pumpAndSettle();
      }
      // المجموع يفتح قسمه.
      await tapOn(tester, find.text('بلا تقييمٍ أو موعد مراجعة: خطر واحد'));
      expect(find.text('التعرض المعروف'), findsOneWidget);
    });

    testWidgets('خطط الأسبوع تفتح الخطة، ومجموعها قائمتها', (tester) async {
      final h = await openOps(tester, _list, {
        'ops/compliance': 'duties_plans',
        _plan: 'continuity_plan',
        'ops/continuity': 'continuity',
      });
      await tapOn(tester, find.text('خطة تعطل المتجر'));
      expect(find.byType(ContinuityPlanScreen), findsOneWidget);
      goBack(tester);
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('بلا نسخةٍ معتمدة: خطّة واحدة'));
      expect(find.byType(ContinuityScreen), findsOneWidget);
      expect(
        h.transport
            .sent('GET ops/continuity')
            .single
            .url
            .queryParameters['company'],
        fxData('duties_plans')['company'],
      );
    });

    testWidgets('لا شيء: يُقال، وبلا التزام ولا خطر يُقال إنه ليس اطمئناناً', (
      tester,
    ) async {
      await openOps(tester, _list, {'ops/compliance': 'duties_empty'});
      expect(has('لا شيء متأخر ولا مستحق خلال أسبوع.'), findsOneWidget);
      expect(
        has('ولم يُسجَّل لهذه الشركة التزام ولا خطر بعد.'),
        findsOneWidget,
      );
      await tapOn(tester, find.text('الالتزامات'));
      expect(find.text('لا التزامات مسجَّلة لهذه الشركة.'), findsOneWidget);
      await tapOn(tester, find.text('المخاطر'));
      expect(find.text('لا خطر مفتوحاً مسجَّلاً لهذه الشركة.'), findsOneWidget);
      expect(find.text('التعرض المعروف'), findsNothing);
    });

    testWidgets('من يقرأ الالتزامات وحدها: لا مخاطر ولا خطط', (tester) async {
      await openOps(tester, '$_list?tab=risks', {
        'ops/compliance': 'duties_reader',
      });
      expect(find.text('يحتاج قراراً هذا الأسبوع'), findsOneWidget);
      expect(find.text('المخاطر'), findsNothing);
      expect(find.text('خطط الاستمرارية'), findsNothing);
      expect(find.text('راجعها واعتمدها'), findsNothing);
    });

    testWidgets('منع بـcode، وانقطاع يُعاد بعده', (tester) async {
      await openOps(
        tester,
        _list,
        {},
        wire: (t) => t.on('GET ops/compliance', (_) => fx('duties_403', 403)),
      );
      expect(find.text(_denied), findsOneWidget);
      expect(has('لا شيء متأخر'), findsNothing);
    });

    testWidgets('بلا اتصال: يُقال، والإعادة تقرأ', (tester) async {
      var down = true;
      await openOps(
        tester,
        _list,
        {},
        wire: (t) => t.on('GET ops/compliance', flaky('duties', () => down)),
      );
      expect(find.text('رخصة البلدية'), findsNothing);
      down = false;
      await tapOn(tester, find.text('إعادة المحاولة'));
      expect(find.text('رخصة البلدية'), findsOneWidget);
    });

    testWidgets('المتابعة: تُعتمد مرة بمهمة، ثم تُقرأ حالها', (tester) async {
      const create = 'POST ops/compliance/followup';
      var made = false;
      final h = await openOps(
        tester,
        _list,
        {},
        wire: (t) => t
          ..on('GET ops/compliance', (_) => fx(made ? 'duties_task' : 'duties'))
          ..on(create, (_) {
            made = true;
            return fx('duties_followup', 201);
          }),
      );
      expect(has('اقترحها الراصد الصباحي'), findsOneWidget);
      await tapOn(tester, find.text('راجعها واعتمدها'));
      await tapOn(tester, find.text('أنشئ المهمة'));
      final sent = h.transport.sent(create).single;
      expect(sent.jsonBody['company'], fxData('duties')['company']);
      expect(sent.jsonBody['title'], isNotEmpty);
      expect(_key(sent), isNotEmpty);
      expect(find.text('راجعها واعتمدها'), findsNothing);
      expect(has('🛠 معالجة: التزاماتٌ ومخاطرُ'), findsOneWidget);
    });

    testWidgets('المتابعة: سبقك غيرك إليها، فمهمة واحدة', (tester) async {
      await openOps(
        tester,
        _list,
        {'ops/compliance': 'duties'},
        wire: (t) => t.on(
          'POST ops/compliance/followup',
          (_) => fx('duties_followup_again'),
        ),
      );
      await tapOn(tester, find.text('راجعها واعتمدها'));
      await tapOn(tester, find.text('أنشئ المهمة'));
      expect(find.text('أُنشئت مهمة المتابعة'), findsNothing);
      expect(
        find.text('لهذه الشركة مهمة متابعة مفتوحة، وهذه هي'),
        findsOneWidget,
      );
    });

    testWidgets('المتابعة: تُرفض بسبب', (tester) async {
      const reject = 'POST ops/compliance/followup/reject';
      final h = await openOps(tester, _list, {
        'ops/compliance': 'duties',
      }, wire: (t) => t.on(reject, (_) => fx('duties_reject')));
      await tapOn(tester, find.text('ارفض الاقتراح'));
      await tester.enterText(find.byType(TextField), 'تُعالج مع الجهة');
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('ارفض الاقتراح').last);
      final body = h.transport.sent(reject).single.jsonBody;
      expect(body['reason'], 'تُعالج مع الجهة');
      expect(body['company'], fxData('duties')['company']);
    });
  });

  group('الالتزامات والمخاطر', () {
    testWidgets('الحال حكم الخادم، وما كُتب خلافه يُقال إنه بلا دليل', (
      tester,
    ) async {
      await openOps(tester, '$_list?tab=duties', {'ops/compliance': 'duties'});
      final row = find.ancestor(
        of: find.text('رخصة البلدية'),
        matching: find.byType(InkWell),
      );
      Finder inRow(String s) =>
          find.descendant(of: row.first, matching: find.text(s));
      expect(inRow('متأخر'), findsOneWidget);
      expect(inRow('ملتزم'), findsNothing);
      expect(inRow('مكتوبٌ «ملتزم» بلا دليلٍ يثبته'), findsOneWidget);
      expect(
        inRow('كان موعده 1 مارس 2027، منذ 9 أيام، يتكرر كل 12 شهراً'),
        findsOneWidget,
      );
      // بلا موعد: سببه، لا يوم مختلق.
      expect(find.text('لا موعدَ له ولا دليل'), findsOneWidget);
    });

    testWidgets('المرشح يُسأل عنه الخادم، والكل يعيدها', (tester) async {
      final h = await openOps(
        tester,
        '$_list?tab=duties',
        {},
        wire: (t) => t.on(
          'GET ops/compliance',
          (r) => fx(
            r.url.queryParameters['state'] == 'late' ? 'duties_late' : 'duties',
          ),
        ),
      );
      await tapOn(tester, find.text('متأخر 1'));
      expect(find.text('رخصة البلدية'), findsOneWidget);
      expect(find.text('السجل التجاري'), findsNothing);
      await tapOn(tester, find.text('الكل'));
      expect(find.text('السجل التجاري'), findsOneWidget);
      expect(
        h.transport
            .sent('GET ops/compliance')
            .last
            .url
            .queryParameters
            .containsKey('state'),
        isFalse,
      );
    });

    testWidgets('لأكثر من شركة: الاختيار يُرسل، ومرشح غيرها يسقط', (
      tester,
    ) async {
      final two = (fxData('duties_two')['companies'] as List).first as Map;
      final h = await openOps(tester, '$_list?tab=duties&state=late', {
        'ops/compliance': 'duties_two',
      });
      await tapOn(tester, find.text('متاجر ليان'));
      await tapOn(tester, find.text('${two['label']}').last);
      final asked = h.transport
          .sent('GET ops/compliance')
          .last
          .url
          .queryParameters;
      expect(asked['company'], two['key']);
      expect(asked.containsKey('state'), isFalse);
    });

    testWidgets('التعرض بعملاته نص الخادم، والمجهول يُعد لا يُحسب صفراً', (
      tester,
    ) async {
      await openOps(tester, '$_list?tab=risks', {'ops/compliance': 'duties'});
      expect(find.text('${ltr('12,000.000')} KWD'), findsOneWidget);
      expect(find.text('${ltr('5,000.500')} USD'), findsOneWidget);
      expect(has('خطر واحد لا يُعرف مبلغه.'), findsOneWidget);
      expect(find.text('مبلغه: غير معروف'), findsOneWidget);
      expect(find.text('12 من 16، حرجة'), findsOneWidget);
      expect(find.text('لم يُقيَّم'), findsOneWidget);
      expect(
        find.text('${ltr('5,000.500')} USD، بلا بيان مصدره'),
        findsOneWidget,
      );
    });
  });

  group('الدليل', () {
    testWidgets('دليل سقط يقول سببه، والسجل يفتح', (tester) async {
      await openOps(tester, '/$_duty', {_duty: 'duty'});
      expect(find.text('متأخر'), findsOneWidget);
      expect(find.text('انتهت صلاحيته في 2027-02-28'), findsNothing);
      expect(has('انتهت صلاحيته في'), findsOneWidget);
      expect(find.text('ما يترتب على مخالفته'), findsOneWidget);
      expect(find.text('افتح السجل'), findsOneWidget);
    });

    testWidgets('موعد محجوب: يُقال محجوباً، ولا زر لمن لا يملكه', (
      tester,
    ) async {
      await openOps(tester, '/$_duty', {_duty: 'duty_masked'});
      expect(find.text('موعدُه محجوبٌ عنك'), findsOneWidget);
      expect(has('موعده 1'), findsNothing);
      expect(has('2027، منذ'), findsNothing);
      expect(find.text('أسند دليلاً'), findsNothing);
      expect(has('سحب دليل'), findsNothing);
    });

    testWidgets('الخطر: لا يُغلق بلا دليل، ودرجته بما بُنيت عليه', (
      tester,
    ) async {
      await openOps(tester, '/$_risk', {_risk: 'risk'});
      expect(
        find.text('لا يُغلق خطر بلا دليل على أنه زال أو خفّ.'),
        findsOneWidget,
      );
      expect(find.text('12 من 16، حرجة'), findsOneWidget);
      expect(find.text('لم يُسند إليه دليل بعد.'), findsOneWidget);
    });

    testWidgets('خطر لم يُقيَّم: ما ينقصه، ومبلغه بسببه لا بصفر', (
      tester,
    ) async {
      await openOps(tester, '/$_risk', {_risk: 'risk_bare'});
      expect(find.text('لم يُقيَّم'), findsOneWidget);
      expect(find.text('لم يُقيَّم: ينقصه الاحتمالُ أو الأثر'), findsOneWidget);
      expect(find.text('مبلغه: غير معروف'), findsOneWidget);
    });

    testWidgets('ملف بلا تاريخ ليس دليلاً، ويُقال لماذا', (tester) async {
      await openOps(tester, '/$_duty', {_duty: 'evidence_undated'});
      expect(find.text('بلا دليل'), findsOneWidget);
      expect(
        find.text('بلا تاريخ: لا تاريخَ وثيقةٍ ولا سريان'),
        findsNWidgets(2),
      );
      expect(find.text('أُسند 10 مارس 2027، بلا تاريخ انتهاء'), findsOneWidget);
    });

    testWidgets('من يرفق ولا يعدّل: يُسند، ولا يُعرض عليه نقل الموعد', (
      tester,
    ) async {
      await _form(
        tester,
        record: () => 'duty_attach',
        onSave: (_) => fx('evidence_saved', 201),
      );
      expect(find.text('سارٍ حتى'), findsOneWidget);
      expect(find.text('الموعد القادم للالتزام'), findsNothing);
    });

    testWidgets('سجل لا يُقرأ: خارج النطاق', (tester) async {
      await openOps(
        tester,
        '/$_duty',
        {},
        wire: (t) => t.on('GET $_duty', (_) => fx('duty_404', 404)),
      );
      expect(find.text('غير موجود أو خارج نطاقك'), findsOneWidget);
    });

    testWidgets(
      'لا يُرسل بلا ملف ولا تاريخ، ثم بحقوله ومفتاحه، ويعود محدّثاً',
      (tester) async {
        var saved = false;
        final (h, files) = await _form(
          tester,
          record: () => saved ? 'evidence_saved' : 'duty',
          onSave: (_) {
            saved = true;
            return fx('evidence_saved', 201);
          },
        );
        await _send(tester);
        expect(find.text('اختر الملف أولاً'), findsWidgets);
        expect(
          find.text('اختر تاريخ الوثيقة أو تاريخ انتهائها'),
          findsOneWidget,
        );
        expect(h.transport.sent(_attach), isEmpty);

        await _pickFile(tester);
        expect(files.asked, [FileOrigin.document]);
        expect(has('رخصة'), findsWidgets);
        await _day(tester, 'تاريخ الوثيقة');
        await _day(tester, 'الموعد القادم للالتزام', next: true);
        await tester.enterText(_box('ملاحظة'), 'النسخة المختومة');
        await _send(tester);

        final sent = h.transport.sent(_attach).single;
        expect(sent.headers['Content-Type'], startsWith('multipart/form-data'));
        expect(_key(sent), isNotEmpty);
        final parts = _parts(sent);
        expect(parts['file'], 'رخصة 2027.pdf|%PDF-1');
        expect(parts['issued_at'], isoDay(DateTime.now()));
        expect(
          DateTime.parse(parts['next_due']!).isAfter(DateTime.now()),
          isTrue,
        );
        expect(parts['note'], 'النسخة المختومة');
        expect(parts.containsKey('valid_until'), isFalse);
        // الصفحة تُقرأ من جديد: الحال بعد الدليل.
        expect(find.byType(EvidenceForm), findsNothing);
        expect(find.text('ملتزم'), findsOneWidget);
      },
    );

    testWidgets('رد ضائع: المفتاح نفسه، فإن تغير شيء فمفتاح جديد', (
      tester,
    ) async {
      final (h, _) = await _form(
        tester,
        onSave: (r) => throw http.ClientException('انقطع', r.url),
      );
      await _pickFile(tester);
      await _day(tester, 'تاريخ الوثيقة');
      await _send(tester);
      final first = {for (final r in h.transport.sent(_attach)) _key(r)};
      expect(first, hasLength(1));
      expect(find.byType(EvidenceForm), findsOneWidget);
      expect(has('رخصة'), findsWidgets);
      await _send(tester);
      expect({for (final r in h.transport.sent(_attach)) _key(r)}, first);
      await tester.enterText(_box('ملاحظة'), 'بعد التجديد');
      await _send(tester);
      expect(_key(h.transport.sent(_attach).last), isNot(first.single));
    });

    testWidgets('رفض الخادم عند حقوله بالعربية، والملف باقٍ', (tester) async {
      await _form(tester, onSave: (_) => fx('evidence_422_day', 422));
      await _pickFile(tester);
      await _day(tester, 'تاريخ الوثيقة');
      await _send(tester);
      expect(has('today'), findsNothing);
      expect(find.text('لا يكون بعد اليوم'), findsWidgets);
      expect(find.text('يكون بعد اليوم'), findsOneWidget);
      expect(find.text('اختر غيره'), findsOneWidget);
    });

    testWidgets('الملف نفسه مرتين: رسالة الخادم عند الملف', (tester) async {
      await _form(tester, onSave: (_) => fx('evidence_same', 422));
      await _pickFile(tester);
      await _day(tester, 'تاريخ الوثيقة');
      await _send(tester);
      expect(has('هذا الملفُّ نفسُه مُسنَدٌ إلى السجلّ'), findsWidgets);
    });

    testWidgets('سُحب الحق: منع بـcode، والصفحة تُقرأ من جديد', (tester) async {
      var gone = false;
      await _form(
        tester,
        record: () => gone ? 'duty_reader' : 'duty',
        onSave: (_) {
          gone = true;
          return fx('evidence_403', 403);
        },
      );
      await _pickFile(tester);
      await _day(tester, 'تاريخ الوثيقة');
      await _send(tester);
      expect(find.text(_denied), findsOneWidget);
      expect(find.text('أسند الملف'), findsNothing);
    });

    testWidgets('سُحب نقل الموعد وبقي الإسناد: الموعد المختار لا يُرسل', (
      tester,
    ) async {
      var gone = false;
      final (h, _) = await _form(
        tester,
        record: () => gone ? 'duty_attach' : 'duty',
        onSave: (_) {
          final first = !gone;
          gone = true;
          return first ? fx('evidence_403', 403) : fx('evidence_saved', 201);
        },
      );
      await _pickFile(tester);
      await _day(tester, 'تاريخ الوثيقة');
      await _day(tester, 'الموعد القادم للالتزام', next: true);
      await _send(tester);
      expect(find.text('الموعد القادم للالتزام'), findsNothing);
      await _send(tester);
      final sent = h.transport.sent(_attach).map(_parts).toList();
      expect(sent.first.keys, contains('next_due'));
      expect(sent.last.keys, isNot(contains('next_due')));
      expect(sent.last['issued_at'], isoDay(DateTime.now()));
    });

    testWidgets('إذن الكاميرا مرفوض، وملف أكبر مما يُرسل: يُقال', (
      tester,
    ) async {
      final (h, files) = await _form(
        tester,
        onSave: (_) => fx('evidence_saved', 201),
      );
      files.allowed = false;
      await tapOn(tester, find.text('الكاميرا'));
      expect(files.asked, [FileOrigin.camera]);
      expect(has('تحقق من إذن التطبيق'), findsOneWidget);
      files
        ..allowed = true
        ..next = (
          name: 'تصوير.mov',
          data: XFile.fromData(Uint8List(1), length: 65 << 20),
        );
      await _pickFile(tester);
      expect(has('الملف أكبر مما يُرفع دفعة واحدة'), findsOneWidget);
      expect(find.text('اختر غيره'), findsNothing);
      expect(h.transport.sent(_attach), isEmpty);
    });

    testWidgets('دليل الخطر: التاريخ اختياري، ولا موعد يُنقل', (tester) async {
      var saved = false;
      final (h, _) = await _form(
        tester,
        path: _risk,
        record: () => saved ? 'evidence_risk' : 'risk',
        onSave: (_) {
          saved = true;
          return fx('evidence_risk', 201);
        },
      );
      expect(find.text('الموعد القادم للالتزام'), findsNothing);
      await _pickFile(tester);
      await _send(tester);
      expect(_parts(h.transport.sent('POST $_risk/evidence').single).keys, [
        'file',
      ]);
      expect(has('عقد مورّد ثانٍ'), findsOneWidget);
    });

    testWidgets('الخروج بملف مختار يسأل أولاً', (tester) async {
      await _form(tester, onSave: (_) => fx('evidence_saved', 201));
      await _pickFile(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(EvidenceForm), findsOneWidget);
    });
  });

  group('خطط الاستمرارية', () {
    testWidgets('كل خطة بحالها وتمرينها وما يبطئها', (tester) async {
      await openOps(tester, '/ops/continuity', {
        'ops/continuity': 'continuity',
        _plan: 'continuity_plan',
      });
      expect(find.text('لم تُتمرَّن في مدّتها'), findsOneWidget);
      expect(
        has('كان موعد تمرينها 13 فبراير 2027، منذ 25 يوماً'),
        findsOneWidget,
      );
      expect(find.text('اعتمادية واحدة أبطأ من الخطة'), findsOneWidget);
      // المسودة: لا موعد ولا تمرين يُخترع لها.
      expect(find.text('لم تُعتمد'), findsOneWidget);
      await tapOn(tester, find.text('خطة تعطل المتجر'));
      expect(find.byType(ContinuityPlanScreen), findsOneWidget);
    });

    testWidgets('لأكثر من شركة: الاختيار يُرسل للخادم', (tester) async {
      final two = (fxData('continuity_two')['companies'] as List).last as Map;
      final h = await openOps(tester, '/ops/continuity', {
        'ops/continuity': 'continuity_two',
      });
      await tapOn(tester, find.text('صيدليات الواحة'));
      await tapOn(tester, find.text('${two['label']}').last);
      expect(
        h.transport
            .sent('GET ops/continuity')
            .last
            .url
            .queryParameters['company'],
        two['key'],
      );
    });

    testWidgets('فارغة، ومحجوبة، وبلا اتصال', (tester) async {
      var down = true;
      await openOps(tester, '/ops/continuity', {
        'ops/continuity': 'continuity_empty',
      });
      expect(find.text('لا خطة استمرارية لهذه الشركة.'), findsOneWidget);
      expect(
        find.text('تُكتب الخطة وتُعتمد في Hub على الويب.'),
        findsOneWidget,
      );
      await openOps(
        tester,
        '/ops/continuity',
        {},
        wire: (t) =>
            t.on('GET ops/continuity', (_) => fx('continuity_403', 403)),
      );
      expect(find.text(_denied), findsOneWidget);
      await openOps(
        tester,
        '/ops/continuity',
        {},
        wire: (t) =>
            t.on('GET ops/continuity', flaky('continuity', () => down)),
      );
      expect(find.text('خطة تعطل المتجر'), findsNothing);
      down = false;
      await tapOn(tester, find.text('إعادة المحاولة'));
      expect(find.text('خطة تعطل المتجر'), findsOneWidget);
    });

    testWidgets('المتابعة بمهمة من شاشتها', (tester) async {
      const create = 'POST ops/continuity/followup';
      final h = await openOps(tester, '/ops/continuity', {
        'ops/continuity': 'continuity',
      }, wire: (t) => t.on(create, (_) => fx('continuity_followup', 201)));
      await tapOn(tester, find.text('راجعها واعتمدها'));
      await tapOn(tester, find.text('أنشئ المهمة'));
      expect(
        h.transport.sent(create).single.jsonBody['company'],
        fxData('continuity')['company'],
      );
    });

    testWidgets('الخطة: زمنها، وما هو أبطأ منها، وما لم يُكتب زمنه', (
      tester,
    ) async {
      await openOps(tester, '/$_plan', {_plan: 'continuity_plan'});
      expect(find.text('زمن التعافي'), findsOneWidget);
      expect(find.text('4 ساعات'), findsOneWidget);
      expect(find.text('أبطأ من الخطة'), findsOneWidget);
      expect(find.text('زمن التعافي: 12 ساعة'), findsOneWidget);
      expect(find.text('زمن تعافيها غير مكتوب'), findsOneWidget);
      expect(
        find.text('زمن العودة: 3 ساعات و30 دقيقة، ضمن زمن الخطة'),
        findsOneWidget,
      );
      expect(find.byType(ScaleBar), findsNWidgets(2));
    });

    testWidgets('تمرين تجاوز زمن الخطة: يُقال، وما كشفه', (tester) async {
      final id =
          (fxData('continuity_plan_failed')['plan'] as Map)['id'] as String;
      await openOps(tester, '/ops/continuity/$id', {
        'ops/continuity/$id': 'continuity_plan_failed',
      });
      expect(
        find.text('زمن العودة: 9 ساعات، أبطأ من زمن الخطة'),
        findsOneWidget,
      );
      expect(has('ما كشفه: المولد لم يعمل'), findsOneWidget);
    });

    testWidgets('ما حُجب من الخطة يُقال محجوباً، لا صفراً ولا «لم يُربط»', (
      tester,
    ) async {
      final id =
          (fxData('continuity_plan_masked')['plan'] as Map)['id'] as String;
      await openOps(tester, '/ops/continuity/$id', {
        'ops/continuity/$id': 'continuity_plan_masked',
      });
      expect(find.text('محجوب عنك'), findsNWidgets(3));
      expect(find.text('ما كشفه: محجوب عنك'), findsOneWidget);
      expect(has('•••'), findsNothing);
      expect(find.text('لم يُربط بها شيء.'), findsNothing);
      // لم يُقس: لا يُقال إنه أسرع ولا أبطأ.
      expect(find.text('زمن العودة: 9 ساعات'), findsOneWidget);
      expect(find.text('سجّل تمريناً'), findsNothing);
    });

    testWidgets('المسودة لا يُسجَّل عليها تمرين وإن أُذن', (tester) async {
      final id =
          (fxData('continuity_plan_draft')['plan'] as Map)['id'] as String;
      await openOps(tester, '/ops/continuity/$id', {
        'ops/continuity/$id': 'continuity_plan_draft',
      });
      expect(has('لم تُعتمد بعد'), findsOneWidget);
      expect(find.text('سجّل تمريناً'), findsNothing);
      expect(find.text('زمن التعافي'), findsNothing);
      goBack(tester);
      await openOps(tester, '/ops/continuity/$id/exercise', {
        'ops/continuity/$id': 'continuity_plan_draft',
      });
      expect(find.text('سجّل النتيجة'), findsNothing);
    });
  });

  group('التمرين', () {
    testWidgets('يُطلب ما لا يصح بلاه، ثم يُرسل زمنه بالدقائق', (tester) async {
      var done = false;
      final h = await _drill(
        tester,
        plan: () => done ? 'continuity_plan_reader' : 'continuity_plan',
        onSave: (_) {
          done = true;
          return fx('exercise_plain', 201);
        },
      );
      await _submit(tester);
      expect(find.text('اختر النوع'), findsWidgets);
      expect(find.text('اختر النتيجة'), findsOneWidget);
      expect(h.transport.sent(_record), isEmpty);
      await tapOn(tester, find.text('تمرين كامل'));
      await tapOn(tester, find.text('نجح'));
      // أرقام لوحة عربية: ٦ و٤٠.
      await tester.enterText(_box('ساعات'), '٦');
      await tester.enterText(_box('دقائق'), '٤٠');
      await _submit(tester);
      final sent = h.transport.sent(_record).single;
      expect(sent.jsonBody, {
        'day': isoDay(DateTime.now()),
        'kind': 'full',
        'outcome': 'passed',
        'took_minutes': 400,
      });
      expect(_key(sent), isNotEmpty);
      expect(find.byType(ExerciseForm), findsNothing);
      expect(find.text('سُجّل التمرين'), findsOneWidget);
      expect(find.text('نجح جزئيّاً'), findsOneWidget);
    });

    testWidgets('رد الخادم على حقل يصل التركيز إليه بعد الحفظ', (tester) async {
      await _drill(
        tester,
        onSave: (_) => apiError(
          'VALIDATION_FAILED',
          422,
          message: 'اكتب ما وجدتم.',
          details: {
            'found': ['اكتب ما وجدتم.'],
          },
        ),
      );
      await tapOn(tester, find.text('تمرين كامل'));
      await tapOn(tester, find.text('نجح'));
      await _submit(tester);
      final at = FocusManager.instance.primaryFocus?.context;
      expect(
        at?.findAncestorWidgetOfExactType<TextField>()?.focusNode?.hasFocus,
        isTrue,
      );
    });

    testWidgets('على الطاولة لا زمن، وما لم ينجح يُكتب، ومهمته تُفتح', (
      tester,
    ) async {
      final h = await _drill(tester, onSave: (_) => fx('exercise_saved', 201));
      await tester.enterText(_box('ساعات'), '3');
      await tapOn(tester, find.text('على الطاولة'));
      expect(_box('ساعات'), findsNothing);
      expect(find.text('تمرين الطاولة لا يقيس زمن التعافي.'), findsOneWidget);
      await tapOn(tester, find.text('نجح جزئيّاً'));
      await _submit(tester);
      expect(find.text('اكتب ما الذي لم ينجح'), findsWidgets);
      expect(h.transport.sent(_record), isEmpty);
      await tester.enterText(_box('ما كشفه'), 'رقم المورّد قديم');
      await tapOn(tester, find.text('افتح مهمة لما كشفه'));
      await _submit(tester);
      final body = h.transport.sent(_record).single.jsonBody;
      expect(body.containsKey('took_minutes'), isFalse);
      expect(body['found'], 'رقم المورّد قديم');
      expect(body['open_task'], true);
      expect(body.containsKey('assignee_id'), isFalse);
      expect(
        body['task_due'],
        isoDay(DateTime.now().add(const Duration(days: 14))),
      );
      expect(find.text('سُجّل التمرين وفُتحت مهمة لما كشفه'), findsOneWidget);
      expect(find.text('فتح'), findsOneWidget);
    });

    testWidgets('بلا حق المهام: لا تُعرض مهمة', (tester) async {
      await _drill(
        tester,
        plan: () => 'continuity_plan_notask',
        onSave: (_) => fx('exercise_plain', 201),
      );
      expect(find.text('افتح مهمة لما كشفه'), findsNothing);
    });

    testWidgets('رفض الخادم عند حقله، والمكتوب باقٍ', (tester) async {
      await _drill(tester, onSave: (_) => fx('exercise_422_day', 422));
      await tapOn(tester, find.text('تمرين كامل'));
      await tapOn(tester, find.text('لم ينجح'));
      await tester.enterText(_box('ما كشفه'), 'لم يعمل المولد');
      await _submit(tester);
      expect(
        find.descendant(
          of: find.byType(DayField).first,
          matching: find.text('لم تكن للخطّة نسخةٌ معتمدةٌ في ذلك اليوم.'),
        ),
        findsOneWidget,
      );
      expect(find.text('لم يعمل المولد'), findsOneWidget);
    });

    testWidgets('سُحب الحق: منع، والنموذج يغيب', (tester) async {
      var gone = false;
      await _drill(
        tester,
        plan: () => gone ? 'continuity_plan_reader' : 'continuity_plan',
        onSave: (_) {
          gone = true;
          return fx('exercise_403', 403);
        },
      );
      await tapOn(tester, find.text('تمرين كامل'));
      await tapOn(tester, find.text('نجح'));
      await _submit(tester);
      expect(find.text(_denied), findsOneWidget);
      expect(find.text('سجّل النتيجة'), findsNothing);
    });

    testWidgets('رسالة الانقطاع فوق زر الحفظ لا عليه: يُعاد في الحال', (
      tester,
    ) async {
      var down = true;
      final h = await _drill(
        tester,
        onSave: (r) => down
            ? throw http.ClientException('انقطع', r.url)
            : fx('exercise_plain', 201),
      );
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('تمرين كامل'));
      await tapOn(tester, find.text('نجح'));
      await tester.tap(find.text('سجّل النتيجة'));
      for (var i = 0; i < 40 && find.byType(SnackBar).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.pump(const Duration(milliseconds: 600));
      final button = find.widgetWithText(FilledButton, 'سجّل النتيجة');
      expect(
        tester.getRect(find.byType(SnackBar)).bottom,
        lessThanOrEqualTo(tester.getRect(button).top),
      );
      down = false;
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(ExerciseForm), findsNothing);
      expect({
        for (final r in h.transport.sent(_record)) _key(r),
      }, hasLength(1));
    });

    testWidgets('سُحب حق المهام: ما اختير منها لا يُرسل', (tester) async {
      var gone = false;
      final h = await _drill(
        tester,
        plan: () => gone ? 'continuity_plan_notask' : 'continuity_plan',
        onSave: (_) {
          final first = !gone;
          gone = true;
          return first ? fx('exercise_403', 403) : fx('exercise_plain', 201);
        },
      );
      await tapOn(tester, find.text('تمرين كامل'));
      await tapOn(tester, find.text('نجح'));
      await tester.enterText(_box('ما كشفه'), 'رقم المورّد قديم');
      await tapOn(tester, find.text('افتح مهمة لما كشفه'));
      await _submit(tester);
      await _submit(tester);
      final sent = h.transport.sent(_record);
      expect(sent.first.jsonBody['open_task'], true);
      expect(sent.last.jsonBody.keys, isNot(contains('open_task')));
      expect(sent.last.jsonBody.keys, isNot(contains('task_due')));
    });

    testWidgets('تمرين قديم: موعد مهمته يُختار من اليوم فصاعداً', (
      tester,
    ) async {
      final h = await _drill(tester, onSave: (_) => fx('exercise_saved', 201));
      final now = DateTime.now();
      final old = DateTime(now.year - 5, 6, 10);
      final due = DateTime(now.year, now.month, now.day + 3);
      Future<void> pick(String label, DateTime day) async {
        await tapOn(tester, find.widgetWithText(DayField, label));
        tester
            .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
            .onDateChanged(day);
        await tester.tap(find.text('حسنًا'));
        await tester.pumpAndSettle();
      }

      await pick('يوم التمرين', old);
      await tapOn(tester, find.text('تمرين كامل'));
      await tapOn(tester, find.text('نجح'));
      await tester.enterText(_box('ما كشفه'), 'رقم المورّد قديم');
      await tapOn(tester, find.text('افتح مهمة لما كشفه'));
      await pick('موعد المهمة', due);
      await _submit(tester);
      final body = h.transport.sent(_record).single.jsonBody;
      expect(body['day'], isoDay(old));
      expect(body['task_due'], isoDay(due));
    });

    testWidgets('رد ضائع: المكتوب باقٍ، والإعادة بالمفتاح نفسه', (
      tester,
    ) async {
      final h = await _drill(tester, onSave: (_) => fx('exercise_plain', 201));
      await tapOn(tester, find.text('تمرين كامل'));
      await tapOn(tester, find.text('نجح'));
      h.transport.failOnce.add(_record);
      await _submit(tester);
      if (find.byType(ExerciseForm).evaluate().isNotEmpty) {
        await _submit(tester);
      }
      final sent = h.transport.sent(_record);
      expect(sent.length, greaterThan(1));
      expect({for (final r in sent) _key(r)}, hasLength(1));
      expect(find.byType(ExerciseForm), findsNothing);
    });
  });

  group('صفحة السجل', () {
    Future<TestHarness> open(
      WidgetTester tester,
      String module,
      String id,
      String path,
      ScriptHandler answer,
    ) => openOps(
      tester,
      '/r/$module/$id',
      {},
      wire: (t) {
        final schema = schemaPayload();
        (schema['modules'] as List).add({
          'key': module,
          'label': 'السجلات',
          'can': {'v': true},
          'fields': [
            {'key': 'title', 'label': 'العنوان', 'type': 'text'},
            {'key': 'status', 'label': 'الحالة', 'type': 'text'},
          ],
        });
        t
          ..onData('GET schema', schema)
          ..onData('GET $module/$id', {
            'id': id,
            'title': 'سجل مفتوح',
            'status': 'ملتزم',
            'version': 1,
          })
          ..onData('GET $module/$id/actions', {'actions': <dynamic>[]})
          ..on('GET $path', answer);
      },
    );

    testWidgets('الحال كما يحكم بها الخادم فوق المكتوبة، وبابها', (
      tester,
    ) async {
      await open(tester, 'compliance', _dutyId, _duty, (_) => fx('duty'));
      expect(find.text('حاله الآن: متأخر'), findsOneWidget);
      expect(has('مكتوبٌ «ملتزم» بلا دليلٍ يثبته'), findsOneWidget);
      await tapOn(tester, find.text('حاله الآن: متأخر'));
      expect(find.byType(DutyScreen), findsOneWidget);
    });

    testWidgets('عرض 320 بنص 1.3: الحال والعنوان بلا قطع', (tester) async {
      await open(tester, 'compliance', _dutyId, _duty, (_) => fx('duty'));
      await squeeze(tester);
      expect(find.text('حاله الآن: متأخر'), findsOneWidget);
    });

    testWidgets('سياسة هي خطة استمرارية: حالها وموعد تمرينها', (tester) async {
      await open(
        tester,
        'policies',
        _planId,
        _plan,
        (_) => fx('continuity_plan'),
      );
      expect(find.text('حالها الآن: لم تُتمرَّن في مدّتها'), findsOneWidget);
      expect(has('كان موعد تمرينها 13 فبراير 2027'), findsOneWidget);
    });

    for (final (name, status) in [('duties_403', 403), ('duty_404', 404)]) {
      testWidgets('$status: لا يُقال شيء، والسجل مقروء', (tester) async {
        final h = await open(
          tester,
          'issues',
          _riskId,
          _risk,
          (_) => fx(name, status),
        );
        expect(h.transport.sent('GET $_risk'), hasLength(1));
        expect(has('الآن'), findsNothing);
        expect(find.text('سجل مفتوح'), findsWidgets);
      });
    }
  });

  group('عرض 320 بنص 1.3', () {
    for (final (path, key, name) in [
      (_list, 'ops/compliance', 'duties'),
      (_list, 'ops/compliance', 'duties_plans'),
      ('$_list?tab=duties', 'ops/compliance', 'duties'),
      ('$_list?tab=risks', 'ops/compliance', 'duties'),
      ('/$_duty', _duty, 'evidence_saved'),
      ('/$_duty/evidence', _duty, 'duty'),
      ('/$_risk', _risk, 'evidence_risk'),
      ('/ops/continuity', 'ops/continuity', 'continuity'),
      ('/$_plan', _plan, 'continuity_plan_reader'),
      ('/$_plan/exercise', _plan, 'continuity_plan'),
    ]) {
      for (final lang in ['ar', 'en']) {
        testWidgets('$path $name $lang', (tester) async {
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
