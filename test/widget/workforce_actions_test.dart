/// أفعال الموظفين الرقميين من الهاتف: الشروط ببصمة ما قُرئ، والإسناد والسحب
/// والإعادة والمتابعة. والمحجوب لا يُقال عنه «ليست عنده». ردود v2.650.0.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/features/ops/workforce_screens.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

String _id(String fixture, String of) =>
    (fxData(fixture)[of] as Map)['id'] as String;

Future<TestHarness> _task(
  WidgetTester tester,
  String fixture, {
  void Function(ScriptedHttpClient t, String id)? wire,
}) {
  final id = _id(fixture, 'task');
  return openOps(tester, '/ops/workforce/tasks/$id', {
    'ops/workforce/tasks/$id': fixture,
  }, wire: (t) => wire?.call(t, id));
}

Future<TestHarness> _staff(
  WidgetTester tester,
  String fixture, {
  void Function(ScriptedHttpClient t, String path)? wire,
}) {
  final id = _id(fixture, 'employee');
  return openOps(tester, '/ops/workforce/$id', {
    'ops/workforce/$id': fixture,
  }, wire: (t) => wire?.call(t, 'ops/workforce/$id'));
}

void main() {
  group('الشروط المنتظرة', () {
    final draft = fxData('wf2_draft_mine')['draft'] as Map;
    String door(String path) => 'POST $path/terms/${draft['id']}';

    testWidgets('تُقرأ وتُعتمد ببصمة ما قُرئ بعد تأكيد الهوية', (tester) async {
      var asked = 0;
      final h = await _staff(
        tester,
        'wf2_draft_mine',
        wire: (t, p) => t
          ..on(
            door(p),
            (_) => asked++ == 0 ? fx('wf2_terms_428', 428) : fx('wf2_terms_ok'),
          )
          ..onData('POST auth/step-up', {'ok': true}),
      );
      expect(has('ما سينفد من المخزون ومتى'), findsOneWidget);
      expect(has('مسؤول المخزون'), findsWidgets);
      await tapOn(tester, find.text('اعتماد الشروط'));
      expect(has('اعتماد النسخة 1؟'), findsOneWidget);
      await tapOn(tester, find.text('اعتماد الشروط').last);
      await tester.enterText(find.byType(TextField).last, 'x');
      await tester.pumpAndSettle();
      await tapOn(tester, find.byType(FilledButton).last);
      final posts = h.transport.requests
          .where((r) => r.url.path.contains('/terms/'))
          .toList();
      expect(posts, hasLength(2));
      expect(
        h.transport
            .sent(door('ops/workforce/${_id('wf2_draft_mine', 'employee')}'))
            .last
            .jsonBody,
        {'decision': 'approve', 'seal': draft['seal']},
      );
    });

    testWidgets('تغيرت بعد القراءة: يُقال ويُعاد ما فيها الآن', (tester) async {
      late String path;
      final h = await _staff(
        tester,
        'wf2_draft_mine',
        wire: (t, p) {
          path = p;
          t.on(door(p), (_) => fx('wf2_terms_409', 409));
        },
      );
      final before = h.transport.sent('GET $path').length;
      await tapOn(tester, find.text('اعتماد الشروط'));
      await tester.tap(find.text('اعتماد الشروط').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(has('تغيّرت الشروط بعد أن فتحت'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(h.transport.sent('GET $path').length, before + 1);
    });

    testWidgets('الرفض بسببه، ومن لا يفتحه بعده يعود', (tester) async {
      late String path;
      final h = await _staff(
        tester,
        'wf2_draft_mine',
        wire: (t, p) {
          path = p;
          t.onData(door(p), {
            'terms': {...draft, 'state': 'rejected'},
            'employee': null,
          });
        },
      );
      await tapOn(tester, find.text('رفض الشروط'));
      await tester.enterText(find.byType(TextField), 'السقف عال');
      await tester.pumpAndSettle();
      await tapOn(tester, find.widgetWithText(FilledButton, 'رفض'));
      expect(h.transport.sent(door(path)).single.jsonBody, {
        'decision': 'reject',
        'why': 'السقف عال',
      });
      expect(h.transport.sent('GET $path'), hasLength(1));
    });

    testWidgets('كاتبها يقرؤها ويُقال له لماذا لا يعتمدها', (tester) async {
      await _staff(tester, 'wf2_draft_writer');
      expect(has('كتبتها أنت، فيعتمدها غيرك'), findsOneWidget);
      expect(find.text('اعتماد الشروط'), findsNothing);
      expect(find.text('أسند إليه عملاً'), findsNothing);
    });

    testWidgets('خادم أقدم: خبرها بلا نصها، وبلا زر', (tester) async {
      final d = fxData('wf2_draft_mine')
        ..remove('draft')
        ..remove('give');
      final id = (d['employee'] as Map)['id'];
      await openOps(
        tester,
        '/ops/workforce/$id',
        const {},
        wire: (t) => t.onData('GET ops/workforce/$id', d),
      );
      expect(has('تُقرأ وتُعتمد في Hub على الويب'), findsOneWidget);
      expect(find.text('اعتماد الشروط'), findsNothing);
    });
  });

  group('العمل', () {
    testWidgets('عمل جديد بمشروعه، ورفض الخادم في حقله', (tester) async {
      final work = fxData('wf2_given');
      final task = (work['task'] as Map)['id'];
      var n = 0;
      late String path;
      final h = await _staff(
        tester,
        'wf2_employee',
        wire: (t, p) {
          path = p;
          t
            ..on(
              'POST $p/tasks',
              (_) => n++ == 0 ? fx('wf2_give_422', 422) : fx('wf2_given', 201),
            )
            ..onData('GET ops/workforce/tasks/$task', work);
        },
      );
      final give = fxData('wf2_employee')['give'] as Map;
      final project = (give['projects'] as List).first as Map;
      await tapOn(tester, find.text('أسند إليه عملاً'));
      await tester.enterText(find.byType(TextField).first, 'ماذا سينفد؟');
      await tester.pumpAndSettle();
      final send = find.widgetWithText(FilledButton, 'إسناد');
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      await tapOn(tester, find.byType(DropdownButtonFormField<String>));
      await tapOn(tester, find.text('${project['name']}').last);
      await tapOn(tester, send);
      expect(find.text('اختر المشروع'), findsOneWidget);
      await tapOn(tester, send);
      expect(h.transport.sent('POST $path/tasks').last.jsonBody, {
        'title': 'ماذا سينفد؟',
        'project': project['id'],
      });
      expect(find.byType(WorkforceTaskScreen), findsOneWidget);
    });

    testWidgets('السحب بتأكيد', (tester) async {
      late String id;
      final h = await _task(
        tester,
        'wf2_blocked',
        wire: (t, x) {
          id = x;
          t.on('POST ops/workforce/tasks/$x/take', (_) => fx('wf2_taken'));
        },
      );
      await tapOn(tester, find.text('اسحبها منه'));
      expect(h.transport.sent('POST ops/workforce/tasks/$id/take'), isEmpty);
      await tapOn(tester, find.text('اسحبها منه').last);
      expect(
        h.transport.sent('POST ops/workforce/tasks/$id/take'),
        hasLength(1),
      );
    });

    testWidgets('المتوقفة تُعاد، وعند خادم أقدم يُقال أين', (tester) async {
      final d = fxData('wf2_blocked');
      final run = ((d['rounds'] as List).first as Map)['id'];
      final again = 'POST ops/workforce/runs/$run/again';
      final h = await _task(
        tester,
        'wf2_blocked',
        wire: (t, _) => t.on(again, (_) => fx('wf2_again')),
      );
      await tapOn(tester, find.text('أعد تشغيلها'));
      expect(h.transport.sent(again), hasLength(1));

      final id = (d['task'] as Map)['id'];
      d
        ..remove('can_take')
        ..remove('give_to');
      await openOps(
        tester,
        '/ops/workforce/tasks/$id',
        const {},
        wire: (t) => t.onData('GET ops/workforce/tasks/$id', d),
      );
      expect(find.text('أعد تشغيلها'), findsNothing);
      expect(has('يُعاد تشغيلها في Hub على الويب'), findsOneWidget);
    });

    testWidgets('مهمة قائمة تُسند لمن اختير', (tester) async {
      final to = (fxData('wf2_free')['give_to'] as List).single as Map;
      final post = 'POST ops/workforce/${to['id']}/tasks';
      final h = await _task(
        tester,
        'wf2_free',
        wire: (t, _) => t.on(post, (_) => fx('wf2_given', 201)),
      );
      await tapOn(tester, find.text('أسندها إلى موظف رقمي'));
      await tapOn(tester, find.text('${to['name']}'));
      expect(h.transport.sent(post).single.jsonBody, {
        'task': _id('wf2_free', 'task'),
      });
    });

    testWidgets('مسؤول محجوب: لا يُقال إنها ليست عند موظف رقمي', (
      tester,
    ) async {
      await _task(tester, 'wf2_masked');
      expect(has('محجوب عن دورك'), findsOneWidget);
      expect(has('ليست عند موظف رقمي'), findsNothing);
    });
  });

  group('المتابعة المقترحة', () {
    final run =
        ((fxData('wf2_follow')['rounds'] as List).first as Map)['id'] as String;

    testWidgets('تُعتمد بتأكيد وتُرفض بسبب', (tester) async {
      final yes = 'POST ops/workforce/runs/$run/followup';
      final h = await _task(
        tester,
        'wf2_follow',
        wire: (t, _) => t
          ..on(yes, (_) => fx('wf2_follow_done'))
          ..on('$yes/reject', (_) => fx('wf2_follow_done')),
      );
      await tapOn(tester, find.text('افتح مهمتها'));
      await tapOn(tester, find.text('افتح مهمتها').last);
      expect(h.transport.sent(yes), hasLength(1));
      await tapOn(tester, find.text('رفض المتابعة'));
      await tester.enterText(find.byType(TextField), 'طُلب أمس');
      await tester.pumpAndSettle();
      await tapOn(tester, find.widgetWithText(FilledButton, 'رفض المتابعة'));
      expect(h.transport.sent('$yes/reject').single.jsonBody, {
        'reason': 'طُلب أمس',
      });
    });

    testWidgets('من لا يملك الحكم يقرؤها بلا زر', (tester) async {
      final d = fxData('wf2_follow');
      (((d['rounds'] as List).first as Map)['followup'] as Map)['can_decide'] =
          false;
      final id = (d['task'] as Map)['id'];
      await openOps(
        tester,
        '/ops/workforce/tasks/$id',
        const {},
        wire: (t) => t.onData('GET ops/workforce/tasks/$id', d),
      );
      expect(has('مراجعة طلب كريم الشمس'), findsOneWidget);
      expect(find.text('افتح مهمتها'), findsNothing);
      expect(has('في Hub على الويب'), findsNothing);
    });
  });

  for (final f in ['wf2_draft_mine', 'wf2_employee']) {
    testWidgets('$f ضيقاً وبخط كبير وبالإنجليزية', (tester) async {
      await _staff(tester, f);
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });
  }
  testWidgets('المهمة ضيقاً وبالإنجليزية', (tester) async {
    await _task(tester, 'wf2_follow');
    await squeeze(tester);
    await squeeze(tester, locale: 'en');
  });
}
