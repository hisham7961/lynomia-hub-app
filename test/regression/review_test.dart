/// ما أثبتته المراجعة المستقلة قبل الدمج: كل اختبار يصف السلوك الصحيح لعيب كان قائماً.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/core/api/json.dart';
import 'package:lynomia_hub_app/design/icons.dart';

import '../fakes/fakes.dart';
import '../widget/screens_test.dart' show openAt;

Finder _button(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle(const Duration(seconds: 5));
}

Map<String, dynamic> _schema(String module, List<Map<String, dynamic>> f) {
  final s = schemaPayload();
  (s['modules'] as List).add({
    'key': module,
    'label': module,
    'can': {'v': true, 'e': true},
    'fields': f,
  });
  return s;
}

const _title = {'key': 'title', 'label': 'العنوان', 'type': 'text'};

Future<TestHarness> _record(
  WidgetTester tester,
  String module,
  Map<String, dynamic> row,
  void Function(ScriptedHttpClient t) wire, {
  bool actionsTab = true,
}) async {
  final h = await openAt(
    tester,
    '/r/$module/x1',
    wire: (t) {
      t
        ..onData('GET schema', _schema(module, [_title]))
        ..onData('GET $module/x1', {'id': 'x1', 'version': 1, ...row})
        ..onData('GET $module/x1/actions', {'actions': <dynamic>[]});
      wire(t);
    },
  );
  if (actionsTab) {
    await tester.tap(find.text('الإجراءات'));
    await tester.pumpAndSettle();
  }
  return h;
}

String? _key(RecordedRequest r) => {
  for (final e in r.headers.entries) e.key.toLowerCase(): e.value,
}['idempotency-key'];

Future<TestHarness> _edit(
  WidgetTester tester,
  List<Map<String, dynamic>> fields,
  Map<String, dynamic> row,
) async {
  final h = await openAt(
    tester,
    '/r/meetings/x1/edit',
    wire: (t) => t
      ..onData('GET schema', _schema('meetings', [_title, ...fields]))
      ..onData('GET meetings/x1', {
        'id': 'x1',
        'version': 1,
        'title': 'اجتماع',
        ...row,
      })
      ..onData('PATCH meetings/x1', {'id': 'x1', 'version': 2}),
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'اجتماع'),
    'اجتماع معدل',
  );
  await _tap(tester, find.text('حفظ'));
  return h;
}

void main() {
  group('العهدة: العقد يلزم at', () {
    void wire(ScriptedHttpClient t) => t
      ..onData('GET custody/x1/abilities', {
        'can_handover': true,
        'can_recover': true,
      })
      ..on(
        'GET ops/options/users',
        (_) => okData({
          'items': [
            {'id': 'u9', 'name': 'سارة'},
          ],
        }),
      )
      ..onData('POST custody/x1/handover', {'ok': true})
      ..onData('POST custody/x1/recover', {'ok': true});

    testWidgets('التسليم', (tester) async {
      final h = await _record(tester, 'assets', {'title': 'لابتوب'}, wire);
      await _tap(tester, _button('تسليم لموظف آخر'));
      await _tap(tester, find.text('سارة'));
      await _tap(tester, find.text('تأكيد'));
      final body = h.transport.sent('POST custody/x1/handover').single.jsonBody;
      expect(body.keys, contains('at'), reason: 'أُرسل: $body');
    });

    testWidgets('الاسترجاع', (tester) async {
      final h = await _record(tester, 'assets', {'title': 'لابتوب'}, wire);
      await _tap(tester, _button('استرجاع العهدة'));
      await _tap(tester, find.text('استرجاع العهدة').last);
      final sent = h.transport.sent('POST custody/x1/recover').single;
      final body = sent.body.isEmpty ? <String, dynamic>{} : sent.jsonBody;
      expect(body.keys, contains('at'), reason: 'أُرسل: $body');
    });
  });

  testWidgets('الدفعة: إعادة المستخدم بعد ضياع الرد تحمل المفتاح نفسه', (
    tester,
  ) async {
    var recorded = 0;
    final seen = <String>{};
    final h = await _record(tester, 'fin', {'title': 'فاتورة'}, (t) {
      t
        ..onData('GET fin/x1/pay-options', {
          'can_pay': true,
          'remaining': '1000.000',
          'currency': 'KWD',
          'banks': <dynamic>[],
        })
        // الخادم يسجل الدفعة مرة لكل مفتاح، ويضيع رده في المحاولات الأولى.
        ..on('POST fin/x1/pay', (r) {
          if (seen.add(_key(r)!)) recorded++;
          if (t.sent('POST fin/x1/pay').length <= 3) {
            throw http.ClientException('انقطع قبل الرد', r.url);
          }
          return okData({'ok': true});
        });
    });
    for (var i = 0; i < 2; i++) {
      await _tap(tester, _button('تسجيل دفعة').first);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'المبلغ'),
        '100.000',
      );
      await _tap(tester, _button('تسجيل دفعة').last);
    }
    expect(h.transport.sent('POST fin/x1/pay').length, greaterThan(3));
    expect(recorded, 1, reason: 'سُجلت الدفعة نفسها $recorded مرة');
  });

  testWidgets('التعديل لا يمحو خياراً محفوظاً خارج القائمة', (tester) async {
    final h = await _edit(
      tester,
      [
        {
          'key': 'status',
          'label': 'الحالة',
          'type': 'sel',
          'options': ['مجدول', 'انعقد'],
        },
      ],
      {'status': 'قيمة قديمة'},
    );
    expect(h.transport.sent('PATCH meetings/x1').single.jsonBody, {
      'title': 'اجتماع معدل',
    });
  });

  testWidgets('التعديل لا يعيد إرسال موعد لم يُمس', (tester) async {
    final h = await _edit(
      tester,
      [
        {'key': 'dt', 'label': 'الموعد', 'type': 'dt'},
      ],
      // صيغة Laravel كما يرسلها الخادم لعمود datetime.
      {'dt': '2026-01-05T06:00:00.000000Z'},
    );
    expect(h.transport.sent('PATCH meetings/x1').single.jsonBody, {
      'title': 'اجتماع معدل',
    });
  });

  testWidgets('الموعد الذي يختاره المستخدم يُرسل بمنطقته صراحة', (
    tester,
  ) async {
    final h = await openAt(
      tester,
      '/r/meetings/x1/edit',
      wire: (t) => t
        ..onData(
          'GET schema',
          _schema('meetings', [
            _title,
            {'key': 'dt', 'label': 'الموعد', 'type': 'dt'},
          ]),
        )
        ..onData('GET meetings/x1', {
          'id': 'x1',
          'version': 1,
          'title': 'اجتماع',
          'dt': '2026-01-05T06:00:00.000000Z',
        })
        ..onData('PATCH meetings/x1', {'id': 'x1', 'version': 2}),
    );
    await _tap(tester, find.byIcon(LynIcons.close).first);
    await _tap(tester, find.text('الموعد').first);
    await _tap(tester, find.byType(TextButton).last);
    await _tap(tester, find.byType(TextButton).last);
    await _tap(tester, find.text('حفظ'));
    final dt =
        h.transport.sent('PATCH meetings/x1').single.jsonBody['dt'] as String;
    expect(dt, matches(RegExp(r'^\d{4}-\d\d-\d\dT\d\d:\d\d:00[+-]\d\d:\d\d$')));
  });

  testWidgets('سجل النسخ: لا استعادة لمن لم يتحها له الخادم', (tester) async {
    await _record(
      tester,
      'quotes',
      {'title': 'عرض'},
      (t) => t.onData('GET quotes/x1/versions', {
        'versions': [
          {'version': 1, 'restorable': true, 'changed': <dynamic>[]},
        ],
      }),
      actionsTab: false,
    );
    await _tap(tester, find.byTooltip('المزيد'));
    await _tap(tester, find.text('سجل النسخ'));
    expect(find.text('سجل النسخ'), findsOneWidget);
    expect(find.byIcon(LynIcons.archiveRestore), findsNothing);
  });

  testWidgets('سجل النسخ من القائمة: «استعادة» ترسل طلباً', (tester) async {
    final h = await _record(
      tester,
      'quotes',
      {'title': 'عرض'},
      (t) => t
        ..onData('GET quotes/x1/actions', {
          'actions': [
            {
              'action': 'restore-version',
              'label': 'استعادة نسخة سابقة',
              'needs': ['version'],
            },
          ],
        })
        ..onData('GET quotes/x1/versions', {
          'versions': [
            {'version': 2, 'current': true, 'changed': <dynamic>[]},
            {'version': 1, 'restorable': true, 'changed': <dynamic>[]},
          ],
        })
        ..onData('POST quotes/x1/actions/restore-version', {'ok': true}),
      actionsTab: false,
    );
    await _tap(tester, find.byTooltip('المزيد'));
    await _tap(tester, find.text('سجل النسخ'));
    final restore = find.byType(IconButton).last;
    final label = tester.widget<IconButton>(restore).tooltip!;
    await _tap(tester, restore);
    await _tap(tester, _button(label).last);
    expect(find.text('سجل النسخ'), findsNothing, reason: 'أُغلقت الورقة');
    expect(
      h.transport.sent('POST quotes/x1/actions/restore-version'),
      hasLength(1),
    );
  });

  group('حمولة PHP الفارغة []', () {
    test('J.o لا يرمي على قائمة', () {
      expect(
        () => const J({'counts': <dynamic>[]}).o('counts'),
        returnsNormally,
      );
    });
    test('J.l لا يرمي على كائن', () {
      expect(
        () => const J({'items': <String, dynamic>{}}).l('items'),
        returnsNormally,
      );
    });
    testWidgets('جلسة جرد بلا أصول تُفتح', (tester) async {
      await openAt(
        tester,
        '/inventory/s1',
        wire: (t) => t.onData('GET inventory/sessions/s1', {
          'session': {'id': 's1', 'open': true, 'counts': <dynamic>[]},
          'can': {'scan': true},
          'total': 0,
          'items': <dynamic>[],
          'scans': <dynamic>[],
          'last_page': 1,
        }),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('الجرد: اسم من مسح لا خريطة خام', (tester) async {
    await openAt(
      tester,
      '/inventory/s1',
      wire: (t) => t.onData('GET inventory/sessions/s1', {
        'session': {
          'id': 's1',
          'open': true,
          'counts': {'موجود': 1},
        },
        'can': {'scan': true},
        'total': 1,
        'items': <dynamic>[],
        'scans': [
          {
            'code': 'LYN-1',
            'result': 'موجود',
            'by': {'id': 'uuid-raw-7', 'name': 'سارة'},
          },
        ],
        'last_page': 1,
      }),
    );
    expect(find.textContaining('uuid-raw-7'), findsNothing);
  });

  test('أرشفة القناة: ضياع الرد لا يعكسها', () async {
    final h = TestHarness.create();
    addTearDown(h.dispose);
    await h.seedSession();
    var archived = false;
    h.transport.on('POST conversations/c1/archive', (r) {
      archived = !archived; // الخادم يبدّل، ولا يقرأ Idempotency-Key هنا.
      if (h.transport.sent('POST conversations/c1/archive').length == 1) {
        throw http.ClientException('ضاع الرد', r.url);
      }
      return okData({'archived': archived});
    });
    await h.container.channels.archive('c1').then((_) {}, onError: (_) {});
    expect(archived, isTrue);
  });

  testWidgets('الاعتمادات: فشل «تحميل المزيد» لا يقفز فوق صفحة', (
    tester,
  ) async {
    Map<String, dynamic> card(String id) => {'id': id, 'title': 'طلب $id'};
    var down = true;
    final h = await openAt(
      tester,
      '/approvals',
      wire: (t) => t.on('GET approvals', (r) {
        final p = r.url.queryParameters['page'] ?? '1';
        if (p == '2' && down) throw http.ClientException('قطع', r.url);
        return okList([card('p$p')], total: 3, page: int.parse(p));
      }),
    );
    await _tap(tester, find.text('تحميل المزيد'));
    down = false;
    await _tap(tester, find.text('تحميل المزيد'));
    expect(
      h.transport.sent('GET approvals').last.url.queryParameters['page'],
      '2',
    );
    expect(find.text('طلب p2'), findsOneWidget);
  });

  group('حساب بعد حساب', () {
    testWidgets('إبطال الجلسة يمحو سياق المستخدم السابق', (tester) async {
      final h = await openAt(tester, '/approvals');
      h.container.viewContext.setCompany('c-1', name: 'شركة الأول');
      h.transport.on('GET home', (_) => apiError('SESSION_REVOKED', 401));
      await h.container.home.fetch().then((_) {}, onError: (_) {});
      await tester.pumpAndSettle();
      expect(h.container.session.hasSession, isFalse);
      expect(h.container.viewContext.companyId, isNull);
      expect(h.container.account.user, isNull);
    });
  });
}
