/// مبيعات الشركة على الهاتف: الرقم وتفسيره، والقرار بمتابعته مرة واحدة.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/core/api/api_envelope.dart';
import 'package:lynomia_hub_app/features/notifications/notification_repository.dart';
import 'package:lynomia_hub_app/features/ops/sales_screens.dart';

import '../fakes/fakes.dart';
import 'screens_test.dart' show openAt;

Map<String, dynamic> _answer({Map<String, dynamic> over = const {}}) => {
  'state': 'ok',
  'reason': null,
  'metric': 'sales.confirmed',
  'label': 'المبيعات المؤكدة',
  'definition': 'مجموع بنود أوامر البيع المؤكدة',
  'currency': 'KWD',
  'period': {'from': '2026-08-18', 'to': '2026-09-14'},
  'comparison': {'mode': 'previous', 'from': '2026-07-21', 'to': '2026-08-17'},
  'current': '6000.125',
  'previous': '10000.250',
  'delta': '-4000.125',
  'pct': '-40.00',
  'direction': 'down',
  'by': 'product',
  'groups': [
    {
      'key': 'p1',
      'kind': 'group',
      'label': 'كريم الشمس',
      'current': '1000.000',
      'previous': '5000.125',
      'delta': '-4000.125',
    },
  ],
  'complete_through': null,
  'notes': <String>[],
  ...over,
};

Map<String, dynamic> _screen({
  Map<String, dynamic>? answer,
  Map<String, dynamic>? followup,
}) => {
  'companies': [
    {'key': 'c1', 'label': 'شركة ألف'},
  ],
  'metrics': [
    {
      'key': 'sales.confirmed',
      'label': 'المبيعات المؤكدة',
      'by': ['product'],
    },
  ],
  'periods': [
    {'key': 'month', 'label': 'الشهر حتى أمس'},
  ],
  'comparisons': [
    {'key': 'previous', 'label': 'الفترة السابقة'},
  ],
  'dimensions': [
    {'key': 'product', 'label': 'المنتج'},
  ],
  'filters': {
    'company': 'c1',
    'metric': 'sales.confirmed',
    'period': 'month',
    'compare': 'previous',
    'by': 'product',
    'from': '2026-08-18',
    'to': '2026-09-14',
  },
  'filter_error': null,
  'currency_label': 'د.ك',
  'answer': answer ?? _answer(),
  'followup': followup ?? _proposal,
};

const _proposal = {
  'task': null,
  'taken': false,
  'proposed': true,
  'can_decide': true,
  'draft': {
    'title': 'انخفاض مبيعات ألف 40.0%',
    'due': '2099-01-02',
    'metric': 'sales.confirmed',
    'from': '2026-08-18',
    'to': '2026-09-14',
    'comparison': 'previous',
    'body': 'لم يُقس السبب.',
  },
  'assignees': [
    {'id': 'u2', 'name': 'سارة'},
  ],
};

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle(const Duration(seconds: 5));
}

void main() {
  test('وجهة الإشعار: شاشة المبيعات بمفاتيحها، والمجهول لا وجهة', () {
    expect(
      screenPath({
        'name': 'sales',
        'params': {'company': 'c1', 'from': '2026-08-18'},
      }),
      '/ops/sales?company=c1&from=2026-08-18',
    );
    expect(screenPath({'name': 'later', 'params': {}}), isNull);
    expect(screenPath(null), isNull);
    final n = HubNotificationItem.fromJson({
      'id': 'n1',
      'target': null,
      'screen': {'name': 'sales', 'params': <String, dynamic>{}},
    });
    expect(n.path, '/ops/sales');
  });

  testWidgets('الرقم بدقته، والاعتماد يرسل الاقتراح مرة ويعرض المهمة', (
    tester,
  ) async {
    var done = false;
    Map<String, dynamic>? sent;
    final task = {
      ..._proposal,
      'proposed': false,
      'can_decide': false,
      'draft': null,
      'task': {
        'id': 't1',
        'title': 'متابعة ألف',
        'status': 'جديدة',
        'open': true,
      },
    };
    await openAt(
      tester,
      '/ops/sales?company=c1&period=month',
      wire: (t) => t
        ..on('GET ops/sales', (r) {
          expect(r.url.queryParameters['company'], 'c1');
          return okData(_screen(followup: done ? task : null));
        })
        ..on('POST ops/sales/followup', (r) {
          expect(r.headers['Idempotency-Key'], isNotEmpty);
          sent = r.jsonBody;
          done = true;
          return okData({'created': true, ...task});
        }),
    );
    expect(find.textContaining(ltr('-4,000.125')), findsWidgets);
    expect(find.text('المبيعات المؤكدة نقصت'), findsOneWidget);
    await _tap(tester, find.text('راجعها واعتمدها'));
    await _tap(tester, find.text('أنشئ المهمة'));
    expect(sent!['title'], 'انخفاض مبيعات ألف 40.0%');
    expect(sent!['compare'], 'previous');
    expect(sent!.containsKey('assignee_id'), isFalse);
    expect(find.text('متابعة ألف'), findsOneWidget);
    expect(find.text('راجعها واعتمدها'), findsNothing);
  });

  testWidgets('رد محفوظ بلا created: لا يُقال «موجودة» ولا «أُنشئت»', (
    tester,
  ) async {
    await openAt(
      tester,
      '/ops/sales?company=c1&period=month',
      wire: (t) => t
        ..onData('GET ops/sales', _screen())
        ..onData('POST ops/sales/followup', {'id': 't1'}),
    );
    await _tap(tester, find.text('راجعها واعتمدها'));
    await tester.tap(find.text('أنشئ المهمة'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('المهمة محفوظة'), findsOneWidget);
  });

  testWidgets('الرفض بسبب', (tester) async {
    Map<String, dynamic>? sent;
    await openAt(
      tester,
      '/ops/sales',
      wire: (t) => t
        ..onData('GET ops/sales', _screen())
        ..on('POST ops/sales/followup/reject', (r) {
          sent = r.jsonBody;
          return okData({'rejected': true});
        }),
    );
    await _tap(tester, find.text('ارفض الاقتراح'));
    await tester.enterText(find.byType(TextField), 'موسم');
    await tester.pump();
    await _tap(tester, find.widgetWithText(FilledButton, 'ارفض الاقتراح'));
    expect(sent, {'company': 'c1', 'reason': 'موسم'});
  });

  testWidgets('المجهول يُقال مجهولاً ولا يظهر صفراً', (tester) async {
    await openAt(
      tester,
      '/ops/sales',
      wire: (t) => t.onData(
        'GET ops/sales',
        _screen(
          answer: _answer(
            over: {
              'state': 'never_synced',
              'reason': 'لم يكتمل أول استيراد',
              'current': null,
              'previous': null,
              'delta': null,
              'pct': null,
              'direction': 'unknown',
              'groups': <dynamic>[],
            },
          ),
          followup: {
            ..._proposal,
            'proposed': false,
            'can_decide': false,
            'draft': null,
          },
        ),
      ),
    );
    expect(find.text('لم يكتمل أول استيراد'), findsOneWidget);
    expect(find.textContaining('0.000'), findsNothing);
    expect(find.text('أنشئ المهمة'), findsNothing);
  });

  testWidgets('جواب المساعد: القياس بتعريفه وبابه إلى الأرقام والمتابعة', (
    tester,
  ) async {
    await openAt(
      tester,
      '/ask',
      wire: (t) => t
        ..onData('GET ops/sales', _screen())
        ..onStream(
          'POST ask/stream',
          () => Stream.value(
            sse('done', {
              'data': {
                'ok': true,
                'answer': 'نقصت.',
                'figures': [
                  {
                    'can_follow_up': true,
                    'screen': {
                      'name': 'sales',
                      'params': {'company': 'c1'},
                    },
                    'items': [
                      {
                        'label': 'المبيعات المؤكدة',
                        'value': '6000.125',
                        'unit': 'money',
                        'currency': 'د.ك',
                        'from': '2026-08-18',
                        'to': '2026-09-14',
                        'definition': 'بنود الأوامر المؤكدة',
                      },
                    ],
                  },
                ],
              },
            }),
          ),
        ),
    );
    await tester.enterText(find.byType(EditableText).last, 'ليش نقصت؟');
    await tester.pump();
    await _tap(tester, find.byTooltip('إرسال'));
    expect(find.textContaining(ltr('6,000.125')), findsOneWidget);
    expect(find.textContaining('بنود الأوامر المؤكدة'), findsOneWidget);
    await _tap(tester, find.text('راجع الأرقام وتابعها بمهمة'));
    expect(find.byType(SalesScreen), findsOneWidget);
  });
}
