/// سلوك شاشات العمل: ما يُرسل، وما ينتظر التأكيد، وما تقرره أهلية الخادم.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fakes.dart';
import 'screens_test.dart' show openAt;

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

/// سجل وحدة أعمال مفتوح على تبويب إجراءاته.
Future<TestHarness> _record(
  WidgetTester tester,
  String module,
  Map<String, dynamic> row,
  void Function(ScriptedHttpClient t) wire,
) async {
  final h = await openAt(
    tester,
    '/r/$module/x1',
    wire: (t) {
      final schema = schemaPayload();
      (schema['modules'] as List).add({
        'key': module,
        'label': module,
        'status': 'status',
        'can': {'v': true, 'e': true},
        'fields': [
          {'key': 'title', 'label': 'العنوان', 'type': 'text'},
          {
            'key': 'status',
            'label': 'الحالة',
            'type': 'sel',
            'options': ['مسودة', 'معتمد', 'مرسلة'],
          },
        ],
      });
      t
        ..onData('GET schema', schema)
        ..onData('GET $module/x1', {'id': 'x1', 'version': 1, ...row})
        ..onData('GET $module/x1/actions', {'actions': <dynamic>[]});
      wire(t);
    },
  );
  final tab = find.text('الإجراءات');
  if (tab.evaluate().isNotEmpty) {
    await tester.tap(tab);
    await tester.pumpAndSettle();
  }
  return h;
}

void main() {
  testWidgets(
    'مراجعة التقرير: طلب التعديل يحمل سببه، ومن لا يراجع لا يرى زراً',
    (tester) async {
      Map<String, dynamic> entry(String id, bool can) => {
        'id': id,
        'author': {'name': 'سارة'},
        'review_status': 'pending_review',
        'can_review': can,
      };
      final h = await openAt(
        tester,
        '/reports',
        wire: (t) => t
          ..onData('GET reports/daily', {
            'summary': {'total': 2, 'pending': 2, 'accepted': 0},
            'entries': [entry('r1', true), entry('r2', false)],
            'compliance': <dynamic>[],
          })
          ..onData('POST reports/daily/r1/review', {'ok': true}),
      );
      expect(find.text('قبول'), findsOneWidget);
      await _tap(tester, _button('طلب تعديل'));
      expect(h.transport.sent('POST reports/daily/r1/review'), isEmpty);
      await tester.enterText(find.byType(EditableText).last, 'أضف الأرقام');
      await tester.pumpAndSettle();
      await _tap(tester, _button('طلب تعديل').last);
      final sent = h.transport.sent('POST reports/daily/r1/review').single;
      expect(sent.jsonBody, {
        'action': 'needs_revision',
        'feedback': 'أضف الأرقام',
      });
    },
  );

  testWidgets('التقويم يطلب الشهر كاملاً، والشهر التالي يُسأل عنه الخادم', (
    tester,
  ) async {
    final h = await openAt(
      tester,
      '/agenda',
      wire: (t) => t.onData('GET calendar', {'days': <dynamic>[]}),
    );
    final first = h.transport.sent('GET calendar').single.url.queryParameters;
    expect(first['from'], endsWith('-01'));
    await _tap(tester, find.byTooltip('الشهر التالي'));
    final next = h.transport.sent('GET calendar').last.url.queryParameters;
    expect(next['from'], isNot(first['from']));
    expect(next['from']!.compareTo(first['to']!), greaterThan(0));
  });

  testWidgets('عهدتي: تأكيد الاستلام يُرسل على السجل المنتظر نفسه', (
    tester,
  ) async {
    final h = await openAt(
      tester,
      '/custody',
      wire: (t) => t
        ..onData('GET me/custody', {
          'pending_receipts': [
            {'module': 'assets', 'id': 'a7', 'title': 'لابتوب'},
          ],
          'assets': <dynamic>[],
        })
        ..onData('GET me/documents', {'items': <dynamic>[]})
        ..onData('POST assets/a7/actions/ack', {'ok': true}),
    );
    await _tap(tester, _button('تأكيد الاستلام'));
    expect(h.transport.sent('POST assets/a7/actions/ack'), hasLength(1));
  });

  testWidgets('الجرد: الرمز اليدوي يُرسل، والإغلاق لا يقع بلا تأكيد', (
    tester,
  ) async {
    final h = await openAt(
      tester,
      '/inventory/s1',
      wire: (t) => t
        ..onData('GET inventory/sessions/s1', {
          'session': {
            'id': 's1',
            'open': true,
            'counts': {'موجود': 1},
            'total': 3,
          },
          'can': {'scan': true, 'close': true},
          'items': <dynamic>[],
          'scans': <dynamic>[],
          'last_page': 1,
        })
        ..onData('POST inventory/sessions/s1/scan', {
          'result_key': 'known',
          'message': 'أصل معروف',
          'asset': {'name': 'شاشة'},
        })
        ..onData('POST inventory/sessions/s1/close', {'ok': true}),
    );
    expect(find.text('عُثر على 1 من 3'), findsOneWidget);
    expect(find.text('مطابقة'), findsNothing);

    await _tap(tester, find.byTooltip('أدخل الرمز يدوياً'));
    await tester.enterText(find.byType(EditableText).last, ' LYN-9 ');
    await tester.pumpAndSettle();
    await _tap(tester, _button('مسح أصل').last);
    final scan = h.transport.sent('POST inventory/sessions/s1/scan').single;
    expect(scan.jsonBody['code'], 'LYN-9');
    expect(find.text('أصل معروف · شاشة'), findsOneWidget);

    await _tap(tester, find.text('إغلاق الجلسة'));
    expect(h.transport.sent('POST inventory/sessions/s1/close'), isEmpty);
    await _tap(tester, find.text('إلغاء'));
    expect(h.transport.sent('POST inventory/sessions/s1/close'), isEmpty);
  });

  testWidgets('اسأل: الإجابة المحجوبة لا يُعرض نصها', (tester) async {
    await openAt(
      tester,
      '/ask?q=%D9%83%D9%85',
      wire: (t) => t.onStream(
        'POST ask/stream',
        () => Stream.value(
          sse('done', {
            'data': {
              'ok': true,
              'hidden': true,
              'answer': 'نص سري',
              'sources': <dynamic>[],
            },
          }),
        ),
      ),
    );
    expect(find.text('أُخفيت هذه الإجابة لتغير صلاحياتك'), findsOneWidget);
    expect(find.text('نص سري'), findsNothing);
  });

  testWidgets('القناة: الرسالة تُنشر على قناتها', (tester) async {
    final h = await openAt(
      tester,
      '/channels/c1?name=%D8%B9%D8%A7%D9%85',
      wire: (t) => t
        ..onData('GET comments', {'comments': <dynamic>[]})
        ..onData('GET conversations/c1/members', {
          'members': <dynamic>[],
          'can_post': true,
        })
        ..onData('POST comments', {'comment': <String, dynamic>{}}),
    );
    await tester.enterText(find.byType(EditableText).last, 'صباح الخير');
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('إرسال'));
    final sent = h.transport.sent('POST comments').single.jsonBody;
    expect(sent['body'], 'صباح الخير');
    expect(sent['module'], 'channel');
    expect(sent['record'], 'c1');
    await tester.pumpWidget(const SizedBox());

    await openAt(
      tester,
      '/channels/c1',
      wire: (t) => t
        ..onData('GET comments', {'comments': <dynamic>[]})
        ..onData('GET conversations/c1/members', {'can_post': false}),
    );
    expect(find.byType(EditableText), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('المسار: الإيقاف بعد تأكيد، والتشغيل فوراً', (tester) async {
    Map<String, dynamic> flow(String id, bool on) => {
      'id': id,
      'name': 'مسار $id',
      'enabled': on,
      'actions': <dynamic>[],
    };
    final h = await openAt(
      tester,
      '/ops/flows',
      wire: (t) => t
        ..onData('GET ops/flows', {
          'items': [flow('f1', true), flow('f2', false)],
          'enabled': 1,
          'total': 2,
          'daily': <String, dynamic>{},
        })
        ..onData('PUT ops/flows/f1', {'ok': true})
        ..onData('PUT ops/flows/f2', {'ok': true}),
    );
    await _tap(tester, find.byType(Switch).first);
    expect(h.transport.sent('PUT ops/flows/f1'), isEmpty);
    await _tap(tester, find.text('إيقاف المسار').last);
    expect(h.transport.sent('PUT ops/flows/f1').single.jsonBody, {
      'enabled': false,
    });
    await _tap(tester, find.byType(Switch).last);
    expect(h.transport.sent('PUT ops/flows/f2').single.jsonBody, {
      'enabled': true,
    });
  });

  testWidgets('الأمن: التجميد لا يسري قبل تأكيده', (tester) async {
    final h = await openAt(
      tester,
      '/ops/security',
      wire: (t) => t
        ..onData('GET ops/security', {
          'freezes': [
            {'key': 'api', 'label': 'مفاتيح API', 'on': false},
          ],
          'checks': <dynamic>[],
          'sessions': <dynamic>[],
        })
        ..onData('PUT ops/security/freeze/api', {'ok': true}),
    );
    await _tap(tester, find.byType(Switch));
    expect(h.transport.sent('PUT ops/security/freeze/api'), isEmpty);
    await _tap(tester, find.text('تجميد').last);
    expect(h.transport.sent('PUT ops/security/freeze/api').single.jsonBody, {
      'on': true,
    });
  });

  group('أفعال السجل', () {
    testWidgets('الدفعة: فوق المتبقي لا تُرسل، والمبلغ نص بمنازله', (
      tester,
    ) async {
      final h = await _record(
        tester,
        'fin',
        {'title': 'فاتورة', 'status': 'مرسلة'},
        (t) => t
          ..onData('GET fin/x1/pay-options', {
            'can_pay': true,
            'remaining': '1500.500',
            'currency': 'KWD',
            'banks': <dynamic>[],
          })
          ..onData('POST fin/x1/pay', {'ok': true}),
      );
      await _tap(tester, _button('تسجيل دفعة'));
      final amount = find.widgetWithText(TextFormField, 'المبلغ');
      await tester.enterText(amount, '1500.501');
      await _tap(tester, _button('تسجيل دفعة').last);
      expect(find.text('المبلغ أكبر من المتبقي'), findsOneWidget);
      expect(h.transport.sent('POST fin/x1/pay'), isEmpty);

      await tester.enterText(amount, '1500.500');
      await _tap(tester, _button('تسجيل دفعة').last);
      final sent = h.transport.sent('POST fin/x1/pay').single;
      expect(sent.jsonBody['amount'], '1500.500');
      expect(
        sent.headers.keys.map((k) => k.toLowerCase()),
        contains('idempotency-key'),
      );
    });

    testWidgets('العرض: ما أُحيل للاعتماد لا يُقال عنه أُرسل', (tester) async {
      final h = await _record(tester, 'quotes', {
        'title': 'عرض',
        'status': 'مسودة',
      }, (t) => t.onData('POST quotes/x1/send', {'outcome': 'escalated'}));
      await tester.tap(_button('إرسال العرض'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(h.transport.sent('POST quotes/x1/send'), hasLength(1));
      expect(find.text('تجاوز حد الإرسال فأُحيل للاعتماد'), findsOneWidget);
      expect(find.text('أُرسل العرض'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('المشتريات: الاستلام بتأكيد، وقبل الاعتماد لا زر', (
      tester,
    ) async {
      final h = await _record(tester, 'purchases', {
        'title': 'شراء',
        'status': 'معتمد',
      }, (t) => t.onData('POST purchases/x1/receive', {'ok': true}));
      await _tap(tester, _button('استلام المشتريات'));
      expect(h.transport.sent('POST purchases/x1/receive'), isEmpty);
      await _tap(tester, find.text('تأكيد'));
      expect(h.transport.sent('POST purchases/x1/receive'), hasLength(1));
      await tester.pumpWidget(const SizedBox());

      await _record(tester, 'purchases', {
        'title': 'شراء',
        'status': 'مسودة',
      }, (_) {});
      expect(find.text('شراء'), findsWidgets);
      expect(find.text('استلام المشتريات'), findsNothing);
    });
  });
}
