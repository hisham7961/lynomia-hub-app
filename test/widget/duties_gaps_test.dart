/// ما أضافه خادم v2.650.0 إلى الامتثال: الموعد المحجوب لا يُقال معه «لا شيء
/// متأخر»، والمخاطر كلها، والإجراءات، والدليل يُفتح ويُسحب ويُربط سجلاً.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/features/ops/continuity_screens.dart';
import 'package:lynomia_hub_app/features/ops/evidence_form.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

const _list = '/ops/compliance', _get = 'ops/compliance';

String _of(String fixture) {
  final d = fxData(fixture);
  return 'ops/compliance/${d['module']}/${d['id']}';
}

void main() {
  group('هذا الأسبوع', () {
    testWidgets('موعد محجوب: لا يُقال «لا شيء متأخر»، والسطر يفتح مرشحه', (
      tester,
    ) async {
      final h = await openOps(tester, _list, {_get: 'dg_withheld'});
      expect(has('لا شيء متأخر'), findsNothing);
      expect(has('وبعض المواعيد محجوب عنك'), findsOneWidget);
      expect(has('ولم يُسجَّل لهذه الشركة'), findsNothing);
      expect(has('المطلوب: اسأل عنها'), findsOneWidget);
      await tapOn(tester, has('موعدُها محجوبٌ عنك'));
      expect(
        h.transport.sent('GET $_get').last.url.queryParameters['state'],
        'withheld',
      );
      expect(has('لا يظهر لك'), findsWidgets);
    });

    testWidgets('ما لا يملكه القارئ يُقال إنه لغيره', (tester) async {
      await openOps(tester, _list, {_get: 'dg_board_reader'});
      expect(has('المطلوب ممن يملكه: جدّده'), findsOneWidget);
      expect(has('المطلوب: '), findsNothing);
    });

    testWidgets('السطر الجامع يفتح ما عدّه هو', (tester) async {
      final h = await openOps(tester, _list, {_get: 'dg_board'});
      await tapOn(tester, has('بلا دليل: التزامان'));
      expect(
        h.transport.sent('GET $_get').last.url.queryParameters['state'],
        'none',
      );
    });
  });

  testWidgets('المسؤول: باسمه، ومحجوب، وبلا مسؤول', (tester) async {
    await openOps(tester, '$_list?tab=duties', {_get: 'dg_board'});
    expect(has('بلا مسؤول'), findsWidgets);
    await openOps(tester, '$_list?tab=duties', {_get: 'dg_board_dark'});
    expect(has('بلا مسؤول'), findsNothing);
    expect(has('المسؤول: لا يظهر لك'), findsWidgets);
    // خادم أقدم لا يقول أهو محجوب: لا يُقال شيء.
    await openOps(tester, '$_list?tab=duties', {_get: 'duties'});
    expect(has('بلا مسؤول'), findsNothing);
  });

  group('المخاطر', () {
    testWidgets('الصفحة التالية من نقطتها، والقديم بلا زر', (tester) async {
      final d = fxData('dg_board')..['risks_count'] = 4;
      final h = await openOps(
        tester,
        '$_list?tab=risks',
        const {},
        wire: (t) => t
          ..onData('GET $_get', d)
          ..on('GET $_get/risks', (_) => fx('dg_risks')),
      );
      expect(has('يظهر 2 من 4'), findsOneWidget);
      await tapOn(tester, find.text('تحميل المزيد'));
      expect(
        h.transport.sent('GET $_get/risks').single.url.queryParameters['page'],
        '2',
      );
      expect(has('يظهر 2 من 4'), findsNothing);

      final old = fxData('duties')..['risks_count'] = 90;
      await openOps(
        tester,
        '$_list?tab=risks',
        const {},
        wire: (t) => t.onData('GET $_get', old),
      );
      expect(find.text('تحميل المزيد'), findsNothing);
    });

    testWidgets('ما أُغلق بلا دليل يُعرض ويفتح، ودرجته في صفحته', (
      tester,
    ) async {
      final one = _of('dg_risk_closed');
      await openOps(tester, '$_list?tab=risks', {
        _get: 'dg_board',
        one: 'dg_risk_closed',
      });
      expect(has('أُغلقت بلا دليل قائم'), findsOneWidget);
      await tapOn(tester, has('أُغلق بلا دليل'));
      expect(has('خطر مغلق'), findsOneWidget);
      expect(has('مغلقٌ بلا دليلٍ قائم'), findsOneWidget);
    });

    testWidgets('درجة وحال محجوبتان: لا «لم يُقيَّم» ولا «مفتوح»', (
      tester,
    ) async {
      await openOps(tester, '$_list?tab=risks', {_get: 'dg_board_dark'});
      expect(has('لم يُقيَّم'), findsNothing);
      expect(has('درجته لا تظهر لك'), findsWidgets);
      expect(has('قد يكون مغلقاً'), findsWidgets);
      expect(has('فيه ما قد يكون أُغلق'), findsOneWidget);
      await openOps(tester, '/${_of('dg_risk_dark')}', {
        _of('dg_risk_dark'): 'dg_risk_dark',
      });
      expect(has('درجته لا تظهر لك'), findsOneWidget);
      expect(has('خطر مغلق'), findsNothing);
    });
  });

  testWidgets('إجراءات العمل بنسختها وما ينتظر، والقديم يقول إنها في الويب', (
    tester,
  ) async {
    await openOps(tester, _list, {_get: 'dg_board'});
    await tapOn(tester, find.text('الإجراءات'));
    expect(has('إجراءُ الصرف'), findsOneWidget);
    expect(has('نسخة تنتظر الاعتماد'), findsOneWidget);
    expect(has('كانت مراجعته'), findsOneWidget);
    expect(has('بلا نسخة معتمدة'), findsOneWidget);
    await openOps(tester, _list, {_get: 'duties'});
    expect(find.text('الإجراءات'), findsNothing);
    expect(has('إجراءات العمل والتقويم في Hub على الويب'), findsOneWidget);
  });

  group('الدليل', () {
    final duty = _of('dg_duty');
    final evidence = (fxData('dg_duty')['evidence'] as List).cast<Map>();

    testWidgets('يُسحب بعد سؤال، ثم تُقرأ الحال', (tester) async {
      var gone = false;
      final h = await openOps(
        tester,
        '/$duty',
        const {},
        wire: (t) => t
          ..on('GET $duty', (_) => fx(gone ? 'dg_withdrawn' : 'dg_duty'))
          ..on('POST $duty/evidence/${evidence.first['id']}/withdraw', (_) {
            gone = true;
            return fx('dg_withdrawn');
          }),
      );
      expect(find.text('افتح الملف'), findsOneWidget);
      await tapOn(tester, find.text('اسحب الدليل').first);
      expect(has('يبقى الملف في مرفقات السجل'), findsOneWidget);
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(gone, isFalse);
      await tapOn(tester, find.text('اسحب الدليل').first);
      await tester.tap(find.text('اسحب الدليل').last);
      await tester.pumpAndSettle();
      expect(
        h.transport
            .sent('POST $duty/evidence/${evidence.first['id']}/withdraw')
            .single
            .headers['Idempotency-Key'],
        isNotEmpty,
      );
      expect(find.text('افتح الملف'), findsNothing);
    });

    testWidgets('دليل خطر مغلق لا يُسحب: سبب الخادم كما هو', (tester) async {
      final risk = _of('dg_risk_proved');
      final id =
          ((fxData('dg_risk_proved')['evidence'] as List).first as Map)['id'];
      await openOps(
        tester,
        '/$risk',
        {risk: 'dg_risk_proved'},
        wire: (t) => t.on(
          'POST $risk/evidence/$id/withdraw',
          (_) => fx('dg_withdraw_422', 422),
        ),
      );
      await tapOn(tester, find.text('اسحب الدليل'));
      await tester.tap(find.text('اسحب الدليل').last);
      await tester.pumpAndSettle();
      expect(has('الخطرُ مغلقٌ بهذا الدليل'), findsOneWidget);
      expect(find.text('سُحب الدليل'), findsNothing);
    });

    testWidgets('سجل يُربط دليلاً: من وحدة يسمح بها الخادم', (tester) async {
      var status = 422;
      final h = await openOps(
        tester,
        '/$duty',
        {duty: 'dg_duty', 'files': 'dg_files'},
        wire: (t) => t
          ..onData('GET schema', {
            'modules': [
              {
                'key': 'files',
                'label': 'الملفات والمستندات',
                'fields': [
                  {'key': 'name', 'label': 'الاسم', 'type': 'text'},
                ],
              },
            ],
          })
          ..on(
            'POST $duty/evidence/link',
            (_) => status == 422 ? fx('dg_link_422', 422) : fx('dg_duty', 201),
          ),
      );
      await tapOn(tester, find.text('اربط سجلاً دليلاً'));
      expect(find.byType(EvidenceLinkForm), findsOneWidget);
      await tapOn(tester, find.text('اربط السجل'));
      expect(has('اختر السجل أولاً'), findsWidgets);
      expect(h.transport.sent('POST $duty/evidence/link'), isEmpty);
      await tapOn(tester, find.text('الملفات والمستندات'));
      await tapOn(tester, find.text('شهادةُ الدفاع المدني'));
      await tapOn(tester, find.text('اربط السجل'));
      expect(has('ألصق رابط صفحة السجل'), findsWidgets);
      expect(find.text('شهادةُ الدفاع المدني'), findsOneWidget);
      status = 201;
      await tapOn(tester, find.text('اربط السجل'));
      expect(find.byType(EvidenceLinkForm), findsNothing);
      expect(h.transport.sent('POST $duty/evidence/link').last.jsonBody, {
        'link': 'm/files/${(evidence.last['record'] as Map)['id']}',
      });
    });

    testWidgets('سقف الملف من الخادم', (tester) async {
      final files = FakeFileSource()..put('كبير.pdf', List.filled(3 << 20, 1));
      await openOps(tester, '/$duty', {
        duty: 'dg_duty',
      }, harness: TestHarness.create(fileSource: files));
      await tapOn(tester, find.text('أسند دليلاً'));
      await tapOn(tester, find.text('المستندات'));
      expect(has('أكبر مما يُرفع دفعة واحدة'), findsWidgets);
    });

    testWidgets('خادم أقدم: لا سحب ولا ربط، ويُقال أين هما', (tester) async {
      final old = _of('duty');
      await openOps(tester, '/$old', {old: 'duty'});
      expect(find.text('اسحب الدليل'), findsNothing);
      expect(find.text('اربط سجلاً دليلاً'), findsNothing);
      expect(has('من Hub على الويب'), findsOneWidget);
    });
  });

  group('الاستمرارية', () {
    testWidgets('زمن محجوب: لا «أبطأ» ولا «غير مكتوب»', (tester) async {
      final id = (fxData('dg_plan')['plan'] as Map)['id'];
      await openOps(tester, '/ops/continuity/$id', {
        'ops/continuity/$id': 'dg_plan_dep_dark',
      });
      expect(has('زمن تعافيها لا يظهر لك'), findsOneWidget);
      expect(has('زمن تعافيها غير مكتوب'), findsNothing);
      await openOps(tester, '/ops/continuity', {
        'ops/continuity': 'dg_cont_dark',
      });
      expect(has('أبطأ من الخطة'), findsNothing);
      expect(find.byType(ContinuityScreen), findsOneWidget);
    });
  });

  testWidgets('ضيقة وبخط كبير وبالإنجليزية', (tester) async {
    final duty = _of('dg_duty'), risk = _of('dg_risk_dark');
    for (final (path, get, f) in [
      (_list, _get, 'dg_board'),
      ('$_list?tab=risks', _get, 'dg_board_dark'),
      ('$_list?tab=procedures', _get, 'dg_board'),
      ('/$duty', duty, 'dg_duty'),
      ('/$duty/link', duty, 'dg_duty'),
      ('/$risk', risk, 'dg_risk_dark'),
    ]) {
      await openOps(tester, path, {get: f});
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    }
  });
}
