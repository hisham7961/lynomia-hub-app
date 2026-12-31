/// الموافقات على الهاتف: ما يُعرض قبل القرار، وما يُرسل معه، ومتى لا يُختم.
/// الردود كما خرجت من الخادم v2.644.0.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/design/shapes.dart';
import 'package:lynomia_hub_app/features/approvals/approval_sheet.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';

const _list = 'approvals';
const _path = '/approvals/a1';
const _show = 'approvals/a1';
const _yes = 'POST approvals/a1/approve';
const _no = 'POST approvals/a1/reject';

Map<String, dynamic> _sheet(String fixture) =>
    fxData(fixture)['approval'] as Map<String, dynamic>;

final _approve = find.widgetWithText(FilledButton, 'اعتماد');
final _reject = find.widgetWithText(OutlinedButton, 'رفض');

/// القائمتان: ما ينتظر قراري، وما قدمته أنا.
ScriptHandler _queues(String queue, String mine) =>
    (r) => fx(r.url.queryParameters['mine'] == '1' ? mine : queue);

/// ورقة تتبدل بعد أن يُقبل فعل عليها.
void _then(
  ScriptedHttpClient t,
  String action,
  String answer,
  String after, [
  int status = 200,
]) => t.on(action, (_) {
  t.on('GET $_show', (_) => fx(after));
  return fx(answer, status);
});

void main() {
  group('القائمتان', () {
    testWidgets('طلباتي لمن لا ينتظر أحد قراره، ومعها عند من الدور', (
      tester,
    ) async {
      final h = await openOps(
        tester,
        '/approvals',
        const {},
        wire: (t) =>
            t.on('GET $_list', _queues('approvals_none', 'approvals_mine')),
      );
      expect(find.text('طلباتي 2'), findsOneWidget);
      expect(find.text('تجديد عقد المستودع'), findsOneWidget);
      expect(has('الدور عند يوسف الراشد (الخطوة 1 من 3)'), findsOneWidget);
      // معرّف صاحب الطلب ليس اسماً.
      expect(
        has(_sheet('approval_turn')['requested_by'] as String),
        findsNothing,
      );
      await tapOn(tester, find.text('بانتظار قراري 0'));
      expect(find.text('لا طلبات معلقة'), findsOneWidget);
      expect(
        h.transport
            .sent('GET $_list')
            .map((r) => r.url.queryParameters['mine'])
            .toSet(),
        {null, '1'},
      );
    });

    testWidgets('خادم لا يعرف «طلباتي» يعيد الطابور نفسه: لا يُعرض عليها', (
      tester,
    ) async {
      await openOps(tester, '/approvals', {_list: 'approvals'});
      expect(find.text('تجديد عقد المستودع'), findsOneWidget);
      expect(has('طلباتي'), findsNothing);
    });

    testWidgets('طلب بمهلة يقول متى تنتهي', (tester) async {
      await openOps(
        tester,
        '/approvals',
        const {},
        wire: (t) =>
            t.on('GET $_list', _queues('approvals_none', 'approvals_expiring')),
      );
      expect(has('إن لم يُحسم'), findsOneWidget);
    });
  });

  group('القرار', () {
    testWidgets('يحمل ما قرأه صاحبه، والخطوة لا تُختم اعتماداً', (
      tester,
    ) async {
      final h = await openOps(tester, _path, {
        _show: 'approval_turn',
      }, wire: (t) => _then(t, _yes, 'approval_step', 'approval_after_step'));
      expect(find.text('طلبه مريم الخالد'), findsOneWidget);
      expect(find.text('الموافقون بالترتيب'), findsOneWidget);
      expect(find.text('الدور هنا'), findsOneWidget);
      expect(find.text('لم يحن الدور بعد'), findsNWidgets(2));
      await tapOn(tester, _approve);

      final a = _sheet('approval_turn');
      expect(h.transport.sent(_yes).single.jsonBody, {
        'seen_digest': a['content_digest'],
        'seen_step': 1,
      });
      expect(find.text('وافقت على خطوتك، وينتظر نورة العلي'), findsOneWidget);
      expect(find.byType(Stamp), findsNothing);
      expect(_approve, findsNothing);
      expect(find.text('استرجاع موافقتي'), findsOneWidget);
    });

    testWidgets('آخر خطوة وحدها تختم', (tester) async {
      await openOps(tester, _path, {
        _show: 'approval_last',
      }, wire: (t) => _then(t, _yes, 'approval_done', 'approval_approved'));
      await tapOn(tester, _approve);
      expect(find.widgetWithText(Stamp, 'معتمد'), findsOneWidget);
      expect(has('وافقت على خطوتك'), findsNothing);
    });

    testWidgets('من لم يصله الدور: لا يعتمد، والسبب بجملة الخادم', (
      tester,
    ) async {
      await openOps(tester, _path, {_show: 'approval_early'});
      final a = _sheet('approval_early');
      expect(a['can_decide'], isFalse);
      expect(_approve, findsNothing);
      expect(_reject, a['can_reject'] == true ? findsOneWidget : findsNothing);
      expect(has('لم يصل إليك الدور'), findsOneWidget);
    });

    testWidgets('خطوة غيره لا تؤخذ إلا بعد أن يعرف لمن هي', (tester) async {
      final h = await openOps(tester, _path, {
        _show: 'approval_owner',
      }, wire: (t) => _then(t, _yes, 'approval_step', 'approval_owner_after'));
      expect(
        find.text('الدور عند يوسف الراشد. موافقتك هنا تأخذ هذه الخطوة.'),
        findsOneWidget,
      );
      await tapOn(tester, _approve);
      await tapOn(tester, find.text('إلغاء'));
      expect(h.transport.sent(_yes), isEmpty);
      await tapOn(tester, _approve);
      expect(find.text('توافق مكان يوسف الراشد؟'), findsOneWidget);
      await tapOn(tester, find.text('وافق على هذه الخطوة'));
      expect(h.transport.sent(_yes).single.jsonBody['seen_step'], 1);
      // من وافق في الخطوة، لا صاحبها.
      expect(find.text('الموافقة من هشام المالك'), findsNothing);
      expect(has('الموافقة من هشام المالك'), findsOneWidget);
    });

    testWidgets('تغير ما قرأه: يُقال ما قاله الخادم، وتُقرأ الورقة من جديد', (
      tester,
    ) async {
      final h = await openOps(tester, _path, {
        _show: 'approval_turn',
      }, wire: (t) => t.on(_yes, (_) => fx('approval_409', 409)));
      final before = h.transport.sent('GET $_show').length;
      await tester.ensureVisible(_approve);
      await tester.tap(_approve);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(has('تغيّر ما عُرض عليك من هذا الطلب'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(h.transport.sent('GET $_show').length, before + 1);
      expect(find.byType(Stamp), findsNothing);
    });

    testWidgets('تأكيد الهوية بغرضه، ثم يمضي القرار نفسه', (tester) async {
      var asked = false;
      final h = await openOps(
        tester,
        _path,
        {_show: 'approval_plain'},
        wire: (t) => t
          ..on(_yes, (_) {
            if (!asked) {
              asked = true;
              return fx('approval_428', 428);
            }
            t.on('GET $_show', (_) => fx('approval_approved'));
            return fx('approval_done');
          })
          ..onData('POST auth/step-up', {'granted': true}),
      );
      await tapOn(tester, _approve);
      await tester.enterText(find.byType(TextField), 'Secret!1');
      await tapOn(tester, find.text('تأكيد'));
      expect(h.transport.sent('POST auth/step-up').single.jsonBody, {
        'purpose': 'action:approvals:approve',
        'credential': 'Secret!1',
      });
      expect(h.transport.sent(_yes), hasLength(2));
      expect(find.byType(Stamp), findsOneWidget);
    });

    testWidgets('رفض بسببه، والختم يقول رُفض', (tester) async {
      final h = await openOps(tester, _path, {
        _show: 'approval_plain',
      }, wire: (t) => _then(t, _no, 'approval_reject', 'approval_rejected'));
      await tapOn(tester, _reject);
      await tester.enterText(find.byType(TextField), 'لدينا برنامج مثله');
      await tapOn(tester, find.widgetWithText(FilledButton, 'رفض'));
      expect(
        h.transport.sent(_no).single.jsonBody['note'],
        'لدينا برنامج مثله',
      );
      expect(find.widgetWithText(Stamp, 'مرفوض'), findsOneWidget);
      expect(has('لدينا برنامج يفعل الشيء نفسه'), findsWidgets);
    });

    testWidgets('لا يُعدّان شخصين: السبب ظاهر، ولا زر اعتماد', (tester) async {
      await openOps(tester, _path, {_show: 'approval_one_person'});
      expect(has('وضع مُقدِّمُه كلمةَ مرورك'), findsOneWidget);
      expect(_approve, findsNothing);
    });

    testWidgets('رد 403 يقول سببه المسمى لا «خارج صلاحيتك» وحدها', (
      tester,
    ) async {
      await openOps(tester, _path, {
        _show: 'approval_plain',
      }, wire: (t) => t.on(_yes, (_) => fx('approval_403', 403)));
      await tester.ensureVisible(_approve);
      await tester.tap(_approve);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(has('وضع مُقدِّمُه كلمةَ مرورك'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('ما سيتغير', () {
    testWidgets('الآن وما يصير، ولماذا لا يُكتب، وكم حقلاً لا يظهر', (
      tester,
    ) async {
      await openOps(tester, _path, {_show: 'approval_edit'});
      expect(find.text('ما سيتغير'), findsOneWidget);
      expect(find.text('تركيب الأرفف والإضاءة'), findsOneWidget);
      expect(find.text('حقل آخر لا يظهر لك'), findsOneWidget);
      expect(has('المستودع الجديد'), findsNothing);
      final why =
          (_sheet('approval_edit')['changes'] as List)
                  .cast<Map<String, dynamic>>()
                  .firstWhere((c) => c['why'] != null)['why']
              as String;
      expect(has(why), findsOneWidget);
    });

    testWidgets('الحذف يُقال أنه حذف', (tester) async {
      await openOps(tester, _path, {_show: 'approval_delete'});
      expect(find.text('يحذف السجل عند الاعتماد'), findsOneWidget);
      expect(find.text('ما سيتغير'), findsNothing);
    });
  });

  group('السحب والاسترجاع', () {
    testWidgets('صاحب الطلب يسحبه، ويُختم «مسحوب»', (tester) async {
      final h = await openOps(
        tester,
        _path,
        {_show: 'approval_own'},
        wire: (t) => _then(
          t,
          'POST approvals/a1/withdraw',
          'approval_withdraw',
          'approval_withdrawn',
        ),
      );
      expect(_approve, findsNothing);
      await tapOn(tester, find.text('سحب الطلب'));
      await tester.enterText(find.byType(TextField), 'اشتريناها من المخزن');
      await tapOn(tester, find.widgetWithText(FilledButton, 'سحب الطلب'));
      expect(h.transport.sent('POST approvals/a1/withdraw').single.jsonBody, {
        'note': 'اشتريناها من المخزن',
      });
      expect(find.widgetWithText(Stamp, 'مسحوب'), findsOneWidget);
      expect(find.text('سحب الطلب'), findsNothing);
    });

    testWidgets('الاسترجاع بسبب، والطلب يعود ينتظر', (tester) async {
      final h = await openOps(
        tester,
        _path,
        {_show: 'approval_after_step'},
        wire: (t) => _then(
          t,
          'POST approvals/a1/take-back',
          'approval_back',
          'approval_turn',
        ),
      );
      await tapOn(tester, find.text('استرجاع موافقتي'));
      final go = find.widgetWithText(FilledButton, 'استرجاع موافقتي');
      await tapOn(tester, go);
      expect(h.transport.sent('POST approvals/a1/take-back'), isEmpty);
      await tester.enterText(find.byType(TextField), 'السعر للسنة الماضية');
      await tapOn(tester, go);
      expect(h.transport.sent('POST approvals/a1/take-back').single.jsonBody, {
        'reason': 'السعر للسنة الماضية',
      });
      expect(_approve, findsOneWidget);
    });

    testWidgets('قرار نُفذ لا يُسترجع، ويُقال لماذا', (tester) async {
      await openOps(tester, _path, {_show: 'approval_edit_after'});
      expect(has('نُفّذ هذا الطلب لحظةَ اعتماده'), findsOneWidget);
      expect(has('استرجاع القرار'), findsNothing);
    });

    testWidgets('حل محله أحدث: يفتحه', (tester) async {
      final newer =
          (_sheet('approval_superseded')['closed'] as Map)['superseded_by'];
      final h = await openOps(tester, _path, {
        _show: 'approval_superseded',
        'approvals/$newer': 'approval_plain',
      });
      expect(find.widgetWithText(Stamp, 'حل محله أحدث'), findsOneWidget);
      await tapOn(tester, find.text('فتح الطلب الأحدث'));
      expect(find.byType(ApprovalDetailScreen), findsOneWidget);
      expect(h.transport.sent('GET approvals/$newer'), hasLength(1));
    });

    testWidgets('انتهت مهلته: لا قرار ولا سحب', (tester) async {
      await openOps(tester, _path, {_show: 'approval_expired'});
      expect(find.widgetWithText(Stamp, 'انتهت مهلته'), findsOneWidget);
      expect(_approve, findsNothing);
      expect(_reject, findsNothing);
      expect(find.text('سحب الطلب'), findsNothing);
    });
  });

  testWidgets('مبلغ محجوب يُقال في القائمة والورقة: ليس طلباً بلا مبلغ', (
    tester,
  ) async {
    final a = {
      ..._sheet('approval_plain'),
      'amount': null,
      'masked': ['amount', 'currency'],
    };
    await openOps(
      tester,
      '/approvals',
      const {},
      wire: (t) => t
        ..on('GET $_list', (_) => okList([a]))
        ..onData('GET approvals/${a['id']}', {'approval': a}),
    );
    expect(find.text('المبلغ لا يظهر لك'), findsOneWidget);
    await tapOn(tester, find.text(a['title'] as String));
    expect(find.byType(ApprovalDetailScreen), findsOneWidget);
    expect(find.text('المبلغ لا يظهر لك'), findsWidgets);
  });

  testWidgets('سيرة الطلب: من فعل ماذا، والمحاولة المردودة بسببها', (
    tester,
  ) async {
    await openOps(tester, _path, {_show: 'approval_approved'});
    expect(find.text('سيرة الطلب'), findsOneWidget);
    final n = (_sheet('approval_approved')['history'] as List).length;
    expect(n, greaterThan(5));
    await tapOn(tester, find.text('عرض السيرة كاملة ($n)'));
    expect(has('يوسف الراشد'), findsWidgets);
  });

  testWidgets('خادم أقدم لا يعرف السلسلة ولا الفروق: ورقته كما كانت', (
    tester,
  ) async {
    final h = await openOps(
      tester,
      _path,
      const {},
      wire: (t) => t
        ..onData('GET $_show', {
          'approval': {
            'id': 'a1',
            'title': 'مصروف استضافة',
            'status': 'معلّق',
            'amount': '95',
            'currency': 'KWD',
            'requested_by': '8c1f0a52-0000-0000-0000-000000000000',
            'can_decide': true,
          },
        })
        ..on(_yes, (_) {
          t.onData('GET $_show', {
            'approval': {
              'id': 'a1',
              'title': 'مصروف استضافة',
              'status': 'معتمد',
              'can_decide': false,
            },
          });
          return okData({'code': 'approved', 'message': 'اعتُمد'});
        }),
    );
    expect(has('8c1f0a52'), findsNothing);
    expect(find.text('سيرة الطلب'), findsNothing);
    expect(find.text('الموافقون بالترتيب'), findsNothing);
    expect(_reject, findsOneWidget);
    await tapOn(tester, _approve);
    expect(h.transport.sent(_yes).single.jsonBody, isEmpty);
    expect(find.widgetWithText(Stamp, 'معتمد'), findsOneWidget);
  });

  group('التنبيه والإقرار', () {
    Map<String, dynamic> alert(
      String status, {
      bool can = false,
      String? by,
      bool escalated = false,
    }) => {
      'notifications': [
        {
          'id': 'n1',
          'kind': 'alert',
          'text': 'يُتوقع أن ينزل نقد لينوميا للتجارة عن الحد في الأسبوع 4',
          'read': false,
          'created_at': '2026-12-20T07:00:00+03:00',
          'target': null,
          'screen': null,
          'escalated': escalated,
          'alert': {
            'status': status,
            'acknowledged_by': by,
            'acknowledged_at': by == null ? null : '2026-12-20T08:00:00+03:00',
            'can_acknowledge': can,
          },
        },
      ],
      'unread': 1,
      'cursor': {'next': null, 'has_more': false, 'per': 25},
    };

    testWidgets('«أتابعه» يُرسل مرة ويقول من يتابعه', (tester) async {
      final h = await openOps(
        tester,
        '/notifications',
        const {},
        wire: (t) => t
          ..onData(
            'GET notifications',
            alert('triggered', can: true, escalated: true),
          )
          ..onData('POST notifications/n1/acknowledge', {
            'id': 'n1',
            'read': true,
            'unread': 0,
            'alert': {
              'status': 'acknowledged',
              'acknowledged_by': 'هشام المالك',
              'acknowledged_at': DateTime.now().toIso8601String(),
              'can_acknowledge': false,
            },
          }),
      );
      expect(find.text('صعد إليك'), findsOneWidget);
      await tapOn(tester, has('ينزل نقد'));
      expect(has('لم يصعد إلى من فوقك'), findsOneWidget);
      await tapOn(tester, find.text('أتابعه'));
      expect(
        h.transport.sent('POST notifications/n1/acknowledge'),
        hasLength(1),
      );
      expect(has('يتابعه هشام المالك'), findsOneWidget);
      expect(find.text('أتابعه'), findsNothing);
    });

    for (final (name, body, say) in [
      (
        'سبقه غيره',
        alert('acknowledged', by: 'نورة العلي'),
        'يتابعه نورة العلي',
      ),
      ('زال سببه', alert('resolved'), 'زال سبب هذا التنبيه'),
    ]) {
      testWidgets('$name: يُقال، ولا زر', (tester) async {
        await openOps(
          tester,
          '/notifications',
          const {},
          wire: (t) => t.onData('GET notifications', body),
        );
        await tapOn(tester, has('ينزل نقد'));
        expect(has(say), findsOneWidget);
        expect(find.text('أتابعه'), findsNothing);
      });
    }

    testWidgets('الشبكة انقطعت: يبقى الزر', (tester) async {
      await openOps(
        tester,
        '/notifications',
        const {},
        wire: (t) => t
          ..onData('GET notifications', alert('triggered', can: true))
          ..on(
            'POST notifications/n1/acknowledge',
            (r) => throw http.ClientException('انقطع', r.url),
          ),
      );
      await tapOn(tester, has('ينزل نقد'));
      await tapOn(tester, find.text('أتابعه'));
      expect(find.text('أتابعه'), findsOneWidget);
    });
  });

  for (final (name, fixture) in [
    ('الدور لي', 'approval_turn'),
    ('تعديل بحقول محجوبة', 'approval_edit'),
    ('معتمد بسيرته', 'approval_approved'),
  ]) {
    testWidgets('$name: لا فيض على 320 بنص أكبر، بالعربية والإنجليزية', (
      tester,
    ) async {
      await openOps(tester, _path, {_show: fixture});
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });
  }
}
