/// دفاتر الشركة ومخزونها وعملاؤها على الهاتف — على ردود الخادم v2.637.0 كما
/// خرجت منه (`test/fixtures/ops`، بيانات مصطنعة)، لا على شكل مخمن.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/core/api/api_envelope.dart';
import 'package:lynomia_hub_app/features/notifications/notification_repository.dart';
import 'package:lynomia_hub_app/features/ops/books_screens.dart';
import 'package:lynomia_hub_app/features/ops/company_parts.dart';
import 'package:lynomia_hub_app/features/ops/customers_screens.dart';
import 'package:lynomia_hub_app/features/ops/stock_screens.dart';

import '../fakes/fakes.dart';
import 'screens_test.dart' show openAt;

http.Response _fx(String name, [int status = 200]) => http.Response.bytes(
  File('test/fixtures/ops/$name.json').readAsBytesSync(),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, dynamic> _data(String name) =>
    (jsonDecode(File('test/fixtures/ops/$name.json').readAsStringSync())
            as Map<String, dynamic>)['data']
        as Map<String, dynamic>;

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle(const Duration(seconds: 5));
}

void _back(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();

/// القائمة تبني ما يظهر وحده: شاشة طويلة تكفي أطولها.
Future<TestHarness> _open(
  WidgetTester tester,
  String path,
  Map<String, String> answers, {
  void Function(ScriptedHttpClient t)? wire,
}) async {
  final h = await openAt(
    tester,
    path,
    wire: (t) {
      for (final e in answers.entries) {
        t.on('GET ${e.key}', (_) => _fx(e.value));
      }
      wire?.call(t);
    },
  );
  tester.view.physicalSize = const ui.Size(420, 5200);
  await tester.pumpAndSettle();
  return h;
}

Uri _last(TestHarness h, String key) => h.transport.sent('GET $key').last.url;

Finder _has(String s) => find.textContaining(s);

void main() {
  group('الأبواب', () {
    test('كل اسم خادمي إلى شاشته، والمجهول لا يفتح شيئاً', () {
      String? p(String name, [Map<String, dynamic> params = const {}]) =>
          screenPath({'name': name, 'params': params});
      expect(p('books'), '/ops/books');
      expect(
        p('books', {'view': 'index', 'company': 'c'}),
        '/ops/books?company=c',
      );
      expect(
        p('books', {'view': 'aging', 'company': 'c', 'side': 'payable'}),
        '/ops/books/aging?company=c&side=payable',
      );
      expect(p('books', {'view': 'lines'}), '/ops/books/lines');
      expect(p('books', {'view': 'receipts'}), '/ops/books/receipts');
      for (final k in ['profit', 'balance', 'trial', 'cashflow']) {
        expect(p('books', {'view': 'statement/$k'}), '/ops/books/statement/$k');
      }
      expect(p('stock', {'company': 'c'}), '/ops/stock?company=c');
      expect(p('stock_item', {'item': 'p:1'}), '/ops/stock/item?item=p%3A1');
      expect(p('customers'), '/ops/customers');
      expect(p('books', {'view': 'later'}), isNull);
      expect(p('books', {'view': 'statement/../x'}), isNull);
      expect(p('later'), isNull);
      expect(screenPath({'name': 7, 'params': 'x'}), isNull);
      expect(
        screenPath({'name': 'stock', 'params': <dynamic>[]}),
        '/ops/stock',
      );
    });

    test('إشعارات الخادم الفعلية تفتح شاشاتها', () {
      final paths = [
        for (final n in _data('notifications')['notifications'] as List)
          Uri.parse(
            HubNotificationItem.fromJson(n as Map<String, dynamic>).path!,
          ).path,
      ];
      expect(paths, [
        '/ops/stock/item',
        '/ops/stock/item',
        '/ops/books/aging',
        '/ops/customers',
      ]);
    });

    testWidgets('إشعار الصنف يفتح الصنف نفسه', (tester) async {
      final n = (_data('notifications')['notifications'] as List).first as Map;
      final h = await _open(
        tester,
        '/notifications',
        {'notifications': 'notifications', 'ops/stock/item': 'stock_item'},
        wire: (t) => t.onData('POST notifications/${n['id']}/read', {
          'read': true,
          'unread': 3,
          'target': null,
          'screen': n['screen'],
        }),
      );
      await _tap(tester, _has('كريم الشمس 50 مل').first);
      await _tap(tester, find.text('فتح'));
      expect(find.byType(StockItemScreen), findsOneWidget);
      expect(
        _last(h, 'ops/stock/item').queryParameters['item'],
        endsWith(':11'),
      );
    });

    testWidgets('«المجالات» تعرض ما أتاحه الخادم وحده', (tester) async {
      await _open(tester, '/domains', {'ops/overview': 'overview'});
      expect(find.text('دفاتر الشركة'), findsOneWidget);
      expect(find.text('ماذا سينفد ومتى'), findsOneWidget);
      expect(find.text('عملاؤنا ومن نخسره'), findsOneWidget);
    });

    testWidgets('وبلا إذن لا باب', (tester) async {
      final d = _data('overview');
      d['access'] = {
        for (final k in (d['access'] as Map).keys) k: k == 'stock',
      };
      await _open(
        tester,
        '/domains',
        {},
        wire: (t) {
          t.onData('GET ops/overview', d);
        },
      );
      expect(find.text('ماذا سينفد ومتى'), findsOneWidget);
      expect(find.text('دفاتر الشركة'), findsNothing);
      expect(find.text('عملاؤنا ومن نخسره'), findsNothing);
    });

    testWidgets('«اسأل Hub» يفتح الدفاتر بأرقامها', (tester) async {
      await openAt(
        tester,
        '/ask',
        wire: (t) => t
          ..on('GET ops/books/aging', (_) => _fx('aging_parties'))
          ..onStream(
            'POST ask/stream',
            () => Stream.value(
              sse('done', {
                'data': {
                  'ok': true,
                  'answer': 'ثلث المستحق متأخر.',
                  'figures': [
                    {
                      'can_follow_up': false,
                      'screen': {
                        'name': 'books',
                        'params': {
                          'view': 'aging',
                          'company': 'c1',
                          'side': 'receivable',
                        },
                      },
                      'items': [
                        {
                          'label': 'المستحق لنا',
                          'value': null,
                          'unit': 'currency',
                          'definition': 'لم يُستورد بعد',
                        },
                      ],
                    },
                    {
                      'can_follow_up': false,
                      'screen': {'name': 'later', 'params': <String, String>{}},
                      'items': <dynamic>[],
                    },
                  ],
                },
              }),
            ),
          ),
      );
      await tester.enterText(find.byType(EditableText).last, 'كم لنا؟');
      await tester.pump();
      await _tap(tester, find.byTooltip('إرسال'));
      expect(find.text('المستحق لنا: غير معلوم'), findsOneWidget);
      await _tap(
        tester,
        find.text('افتح الأرقام ومستنداتها'),
      ); // باب واحد: المجهول بلا باب
      expect(find.byType(BooksAgingScreen), findsOneWidget);
    });
  });

  group('دفاتر الشركة', () {
    testWidgets('الربح وطريقه، وما لنا وما علينا، والنقد والتحصيل', (
      tester,
    ) async {
      final h = await _open(tester, '/ops/books', {
        'ops/books': 'books',
        'ops/books/lines': 'lines',
        'ops/books/aging': 'aging_bucket',
      });
      expect(_has(ltr('5,510.250')), findsWidgets);
      expect(_has(ltr('+91.36%')), findsOneWidget);
      for (final v in ['14,540.750', '7,280.000', '1,750.500']) {
        expect(find.text(ltr(v)), findsOneWidget);
      }
      expect(find.text('كان ${ltr('2,879.500')}'), findsOneWidget);
      expect(find.text('منها متأخر ${ltr('6,240.250')}'), findsOneWidget);
      expect(find.text('صيدلية الواحة'), findsOneWidget);
      expect(_has(ltr('57,889.000')), findsOneWidget);
      expect(_has('بلا مقارنة'), findsOneWidget); // تحصيل بلا فترة مقابلة

      // رصيد الحساب من أول قيد، فلا تاريخ بدء يُخترع له.
      await _tap(tester, find.text('بنك الكويت الوطني'));
      expect(find.byType(BooksLinesScreen), findsOneWidget);
      final q = _last(h, 'ops/books/lines').queryParameters;
      expect(q.containsKey('from'), isFalse);
      expect(q['to'], '2026-12-30');
      expect(_has('من أول قيد حتى'), findsOneWidget);
      _back(tester);
      await tester.pumpAndSettle();

      await _tap(tester, find.text('أكثر من 90 يوماً'));
      expect(_last(h, 'ops/books/aging').queryParameters, {
        'company': _data('books')['filters']['company'],
        'period': 'month',
        'compare': 'previous',
        'side': 'receivable',
        'day': '2026-12-30',
        'bucket': 'older',
        'page': '1',
      });
    });

    testWidgets('الخسارة تُسمى خسارة بإشارتها', (tester) async {
      final d = _data('books');
      final p = d['profit'] as Map<String, dynamic>;
      p['figures'] = {
        ...p['figures'] as Map<String, dynamic>,
        'expenses': '8761.250',
        'net': '-1500.500',
        'previous': null,
        'delta': null,
        'pct': null,
      };
      p['comparison_reason'] = 'أول يوم مستورد 2026-11-18';
      await _open(
        tester,
        '/ops/books',
        {},
        wire: (t) {
          t.onData('GET ops/books', d);
        },
      );
      expect(find.text('خسارة في الدفاتر'), findsOneWidget);
      expect(_has(ltr('-1,500.500')), findsNWidgets(2));
      expect(
        find.text('بلا مقارنة: أول يوم مستورد ${ltr('2026-11-18')}'),
        findsOneWidget,
      );
      expect(_has('كان '), findsNothing);
    });

    testWidgets('المجهول بسببه، ولا صفر في الشاشة', (tester) async {
      await _open(tester, '/ops/books', {'ops/books': 'unknown_books'});
      expect(find.text('الربح في الدفاتر: غير متاح'), findsOneWidget);
      expect(find.text('المستحق لنا: غير متاح'), findsOneWidget);
      expect(find.text('النقد في الدفتر: غير متاح'), findsOneWidget);
      expect(find.text('التحصيل من العملاء: غير متاح'), findsOneWidget);
      expect(_has('لم يكتمل أوّلُ استيرادٍ'), findsNWidgets(5));
      expect(_has('0.000'), findsNothing);
    });

    testWidgets('الفارغ صفر مقروء، والنقد بلا حساب يُقال سببه', (tester) async {
      await _open(tester, '/ops/books', {'ops/books': 'empty_books'});
      expect(find.text('لا شيء مستحق لنا في ذلك اليوم.'), findsOneWidget);
      expect(find.text('لا شيء مستحق علينا في ذلك اليوم.'), findsOneWidget);
      expect(find.text('النقد في الدفتر: غير متاح'), findsOneWidget);
      expect(_has('لا تكلفة مبيعات مرحّلة'), findsOneWidget);
      expect(_has('+0.000'), findsNothing);
    });

    testWidgets('من لا يرى الأسماء يرى المجاميع والمستندات', (tester) async {
      final h = await _open(tester, '/ops/books', {
        'ops/books': 'blind_books',
        'ops/books/aging': 'blind_aging',
      });
      expect(_has(ltr('8,220.750')), findsOneWidget);
      expect(_has('أسماء الأطراف لا تظهر لحسابك'), findsNWidgets(2));
      expect(find.text('صيدلية الواحة'), findsNothing);
      await _tap(tester, find.text('افتح المستندات (5)'));
      expect(find.text(ltr('MOV9192')), findsOneWidget);
      expect(find.text('الأطراف'), findsNothing); // لا مبدل لما لا يُرى
      expect(h.transport.sent('GET ops/books/aging'), hasLength(1));
    });

    testWidgets('خارج الصلاحية رفض صريح، والعطل يُعاد', (tester) async {
      var answer = _fx('forbidden', 403);
      await _open(
        tester,
        '/ops/books',
        {},
        wire: (t) => t.on('GET ops/books', (_) => answer),
      );
      expect(find.text('لا صلاحية لك على هذه العملية'), findsOneWidget);
      expect(find.text('الربح في الدفاتر'), findsNothing);
      answer = apiError('INTERNAL', 500);
      await _tap(tester, find.text('إعادة المحاولة'));
      expect(find.text('الربح في الدفاتر'), findsNothing);
      answer = _fx('books');
      await _tap(tester, find.text('إعادة المحاولة'));
      expect(_has(ltr('5,510.250')), findsWidgets);
    });

    testWidgets('الفترة تُختار وتُطلب من الخادم', (tester) async {
      final h = await _open(tester, '/ops/books?company=c1', {
        'ops/books': 'books',
      });
      await _tap(tester, find.text('الشهر حتى أمس'));
      await _tap(tester, find.text('الشهر الماضي كاملاً'));
      final q = _last(h, 'ops/books').queryParameters;
      expect(q['period'], 'last_month');
      expect(q['company'], 'c1');
    });

    testWidgets('القائمة: الأقسام والمجاميع، والسطر يفتح قيوده', (
      tester,
    ) async {
      final h = await _open(tester, '/ops/books/statement/profit', {
        'ops/books/statement/profit': 'statement_profit',
        'ops/books/statement/trial': 'statement_trial',
        'ops/books/statement/balance': 'statement_balance',
        'ops/books/lines': 'lines',
      });
      expect(find.text('تكلفة البضاعة المباعة'), findsOneWidget);
      expect(find.text(ltr('7,260.750')), findsOneWidget);
      expect(
        find.text('الفترة السابقة\u00A0${ltr('6,940.000')}'),
        findsOneWidget,
      );
      await _tap(tester, find.text('إيراد الدفاتر'));
      expect(_last(h, 'ops/books/lines').queryParameters, {
        'company': _data('statement_profit')['filters']['company'],
        'section': 'income',
        'from': '2026-12-01',
        'to': '2026-12-30',
        'page': '1',
      });
      expect(find.text(ltr('MOV9170')), findsOneWidget);
      _back(tester);
      await tester.pumpAndSettle();

      await _tap(tester, find.text('ميزان المراجعة'));
      expect(find.text(ltr('-68,970.750')), findsOneWidget);
      expect(find.text('مدين\u00A0${ltr('7,950.000')}'), findsOneWidget);
      await _tap(tester, find.text('الميزانية العمومية'));
      expect(find.text('مجموع الأصول'), findsOneWidget);
      expect(_has('في نهاية'), findsOneWidget);
    });

    testWidgets('حركة النقد تفتح الأطراف المقابلة', (tester) async {
      final h = await _open(tester, '/ops/books/statement/cashflow', {
        'ops/books/statement/cashflow': 'statement_cashflow',
        'ops/books/lines': 'lines',
      });
      await _tap(tester, find.text('من العملاء'));
      expect(_last(h, 'ops/books/lines').queryParameters['cash'], '1');
      expect(_has('الأطراف المقابلة لقيود النقد'), findsOneWidget);
    });

    testWidgets('قائمة مجهولة بسببها، وميزان بلا حسابات', (tester) async {
      await _open(tester, '/ops/books/statement/profit', {
        'ops/books/statement/profit': 'unknown_statement',
        'ops/books/statement/trial': 'empty_statement',
      });
      expect(find.text('قائمة الدخل: غير متاح'), findsOneWidget);
      await _tap(tester, find.text('ميزان المراجعة'));
      expect(_has('لا حساب عليه رصيد'), findsOneWidget);
    });

    testWidgets('الذمم: الأطراف بأعمارها، ثم مستندات الطرف', (tester) async {
      final h = await _open(
        tester,
        '/ops/books/aging?company=c1&side=receivable&day=2026-12-30',
        {},
        wire: (t) => t.on(
          'GET ops/books/aging',
          (r) => _fx(
            (r.url.queryParameters['party'] ?? '').isEmpty
                ? 'aging_parties'
                : 'aging_party',
          ),
        ),
      );
      expect(find.text(ltr('3,000.250')), findsOneWidget);
      expect(find.text('متأخر منذ 101 يوم، مستند واحد'), findsOneWidget);
      expect(_has('السالب دفعة أو إشعار'), findsOneWidget);
      await _tap(tester, find.text('صيدلية الواحة'));
      expect(
        _last(h, 'ops/books/aging').queryParameters['party'],
        endsWith(':7'),
      );
      expect(find.text(ltr('MOV9185')), findsOneWidget);
      expect(find.text('من أصل ${ltr('4,200.250')}'), findsOneWidget);
      // مجموع الشركة لا يعلو مستندات طرف واحد.
      expect(_has(ltr('8,220.750')), findsNothing);
      await _tap(tester, find.text('عرض الكل'));
      expect(find.text('مجمع السالمية الطبي'), findsOneWidget);
      await _tap(tester, find.text('علينا'));
      expect(_last(h, 'ops/books/aging').queryParameters['side'], 'payable');
      expect(find.text('المستحق علينا'), findsOneWidget);
    });

    testWidgets('الذمم المجهولة بسببها، والفارغة بقولها', (tester) async {
      await _open(tester, '/ops/books/aging', {
        'ops/books/aging': 'unknown_aging',
      });
      expect(find.text('المستحق لنا: غير متاح'), findsOneWidget);
      expect(_has('لم يكتمل أوّلُ استيرادٍ'), findsOneWidget);
    });

    testWidgets('لا شيء مستحق', (tester) async {
      await _open(tester, '/ops/books/aging', {
        'ops/books/aging': 'empty_aging',
      });
      expect(find.text('لا شيء مستحق لنا في ذلك اليوم.'), findsOneWidget);
    });

    testWidgets('السطور: مدين ناقص دائن، والصفحة التالية تُلحق', (
      tester,
    ) async {
      final h = await _open(
        tester,
        '/ops/books/lines?company=c1&section=income&from=2026-12-01&to=2026-12-30',
        {},
        wire: (t) => t.on('GET ops/books/lines', (r) {
          final d = _data('lines')..['pages'] = 2;
          if (r.url.queryParameters['page'] == '2') {
            final one = Map<String, dynamic>.of(
              (d['items'] as List).first as Map<String, dynamic>,
            )..['name'] = 'MOV0002';
            d['items'] = [one];
          }
          return okData(d);
        }),
      );
      expect(_has(ltr('-14,540.750')), findsOneWidget);
      expect(find.text('مدين ناقص دائن'), findsOneWidget);
      expect(find.text(ltr('6,600.000')), findsOneWidget);
      await _tap(tester, find.text('تحميل المزيد'));
      expect(find.text(ltr('MOV0002')), findsOneWidget);
      expect(find.text(ltr('MOV9195')), findsOneWidget);
      expect(find.text('تحميل المزيد'), findsNothing);
      expect(h.transport.sent('GET ops/books/lines'), hasLength(2));
    });

    testWidgets('لا سطور بهذه الشروط', (tester) async {
      await _open(tester, '/ops/books/lines?section=income&to=2026-12-30', {
        'ops/books/lines': 'empty_lines',
      });
      expect(find.text('لا سطور مرحّلة بهذه الشروط.'), findsOneWidget);
    });

    testWidgets('التحصيل يوماً بيوم، وما قد يكون تحويلاً يُقال', (
      tester,
    ) async {
      await _open(tester, '/ops/books/receipts', {
        'ops/books/receipts': 'receipts',
      });
      expect(_has(ltr('1,350.000')), findsOneWidget);
      expect(find.text('متجر ليان'), findsOneWidget);
      expect(_has('قد تكون تحويلاً داخلياً'), findsOneWidget);
    });

    testWidgets('تحصيل فارغ صفر مقروء، والمجهول مجهول', (tester) async {
      var known = true;
      await _open(
        tester,
        '/ops/books/receipts',
        {},
        wire: (t) {
          t.on(
            'GET ops/books/receipts',
            (_) => _fx(known ? 'empty_receipts' : 'unknown_receipts'),
          );
        },
      );
      expect(_has('هذا صفر مقروء من المصدر'), findsOneWidget);
      known = false;
      GoRouter.of(tester.element(find.byType(BooksReceiptsScreen)))
          .pushReplacement('/ops/books/receipts?period=year');
      await tester.pumpAndSettle();
      expect(find.text('التحصيل من العملاء: غير متاح'), findsOneWidget);
      expect(_has('هذا صفر مقروء من المصدر'), findsNothing);
    });
  });

  group('المخزون', () {
    testWidgets('ما يحتاج قراراً بأيامه وتوريده ومقترحه', (tester) async {
      final h = await _open(tester, '/ops/stock?company=c1', {
        'ops/stock': 'stock',
        'ops/stock/item': 'stock_item',
      });
      expect(find.text('3 أصناف تحتاج قراراً'), findsOneWidget);
      expect(find.text('لا رصيد'), findsOneWidget);
      expect(find.text('5 أيام'), findsOneWidget);
      expect(find.text('اطلب نحو ${ltr('47')}'), findsOneWidget);
      expect(_has('في الطريق ${ltr('200')} تصل'), findsOneWidget);
      await _tap(tester, _has('غير معلومة ولم يُحكم عليها'));
      expect(_last(h, 'ops/stock').queryParameters['state'], 'unknown');
      await _tap(tester, find.text('سيروم فيتامين سي'));
      expect(
        _last(h, 'ops/stock/item').queryParameters['item'],
        endsWith(':13'),
      );
    });

    testWidgets('الكميات المجهولة لا تُقرأ «لا صنف يحتاج قراراً»', (
      tester,
    ) async {
      await _open(tester, '/ops/stock', {'ops/stock': 'unknown_stock'});
      expect(find.text('الكميات غير معلومة'), findsOneWidget);
      expect(_has('لم يكتمل أوّلُ استيرادٍ'), findsOneWidget);
      expect(find.text('لا صنف يحتاج قراراً الآن'), findsNothing);
    });

    testWidgets('بلا أصناف', (tester) async {
      await _open(tester, '/ops/stock', {'ops/stock': 'empty_stock'});
      expect(_has('لا أصناف مخزنية في المصدر'), findsOneWidget);
    });

    testWidgets('403', (tester) async {
      await _open(
        tester,
        '/ops/stock',
        {},
        wire: (t) {
          t.on('GET ops/stock', (_) => _fx('forbidden', 403));
        },
      );
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      expect(_has('أصناف تحتاج'), findsNothing);
    });

    testWidgets('الاعتماد يُرسل مرة وإن ضُغط مرتين، والإعادة بمفتاحها', (
      tester,
    ) async {
      var done = false, down = true;
      final keys = <String?>[];
      Map<String, dynamic>? body;
      final h = await _open(
        tester,
        '/ops/stock',
        {},
        wire: (t) => t
          ..on('GET ops/stock', (_) {
            final d = _data('stock');
            if (done) {
              d['followup'] = Map<String, dynamic>.of(_data('stock_created'))
                ..remove('created');
            }
            return okData(d);
          })
          ..on('POST ops/stock/followup', (r) {
            if (down) throw http.ClientException('انقطع', r.url);
            keys.add(r.headers['Idempotency-Key']);
            body = r.jsonBody;
            done = true;
            return _fx('stock_created', 201);
          }),
      );
      // انقطع الرد الأول: المهمة قد تكون أُنشئت، فالإعادة بالمفتاح نفسه.
      await _tap(tester, find.text('راجعها واعتمدها'));
      await _tap(tester, find.text('أنشئ المهمة'));
      final lost = h.transport.sent('POST ops/stock/followup').first;
      expect(find.text('راجعها واعتمدها'), findsOneWidget);
      down = false;

      await _tap(tester, find.text('راجعها واعتمدها'));
      final send = find.text('أنشئ المهمة');
      await tester.ensureVisible(send);
      await tester.tap(send);
      await tester.tap(send, warnIfMissed: false);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      expect(keys, [lost.headers['Idempotency-Key']]);
      expect(keys.single, isNotEmpty);
      expect(body, {
        'company': _data('stock')['company'],
        'title': 'توفير أصناف تنفد في شركة ألف (2)',
        'due': body!['due'],
      });
      expect(find.byType(StockScreen), findsOneWidget); // الورقة وحدها أُغلقت
      expect(_has('اتصل بالمورّد'), findsOneWidget);
      expect(find.text('راجعها واعتمدها'), findsNothing);
    });

    testWidgets('الرفض بسبب، وردّ الخادم يُقال كما هو', (tester) async {
      final sent = <Map<String, dynamic>>[];
      await _open(
        tester,
        '/ops/stock',
        {'ops/stock': 'stock'},
        wire: (t) => t.on('POST ops/stock/followup/reject', (r) {
          sent.add(r.jsonBody);
          return sent.length == 1 ? _fx('followup_422', 422) : okData({});
        }),
      );
      Future<void> reject(String why) async {
        await tester.tap(find.text('ارفض الاقتراح'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), why);
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'ارفض الاقتراح'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      await reject('موسم');
      expect(find.text('لم يُرفض: لا اقتراحَ مفتوحاً'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await reject('طُلبت بالهاتف');
      expect(_has('رُفض الاقتراح'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(sent.last, {
        'company': _data('stock')['company'],
        'reason': 'طُلبت بالهاتف',
      });
    });

    testWidgets('الصنف: متى ينفد، والفجوة قبل التوريد، والحساب', (
      tester,
    ) async {
      final h = await _open(tester, '/ops/stock/item?company=c1&item=p1', {
        'ops/stock/item': 'stock_item',
      });
      expect(find.text('ينفد نحو 5 يناير 2027'), findsOneWidget);
      // من يوم النفاد 5 يناير إلى الوصول 15 يناير.
      expect(find.text('10 أيام بلا رصيد قبل وصول التوريد'), findsOneWidget);
      expect(find.text(ltr('180')), findsOneWidget);
      expect(_has('ما في الطريق يكفي إن وصل'), findsOneWidget);
      expect(find.text('وصل ${ltr('40')} من ${ltr('240')}'), findsOneWidget);
      expect(find.text('رفّ 8'), findsOneWidget);
      expect(_last(h, 'ops/stock/item').queryParameters, {
        'company': 'c1',
        'item': 'p1',
      });
    });

    testWidgets('صنف كميته مجهولة: لا رقم مكانها', (tester) async {
      final d = _data('stock_item');
      for (final k in ['on_hand', 'reserved', 'free', 'cover', 'runs_out']) {
        d[k] = null;
      }
      d['state'] = 'unknown';
      d['stock'] = _data('unknown_stock')['stock'];
      d['records'] = {'levels': <dynamic>[], 'purchases': <dynamic>[]};
      await _open(
        tester,
        '/ops/stock/item?company=c1&item=p1',
        {},
        wire: (t) {
          t.onData('GET ops/stock/item', d);
        },
      );
      expect(find.text('الكميات غير معلومة'), findsOneWidget);
      expect(find.text('غير معلوم'), findsNWidgets(3));
    });

    testWidgets('صنف خارج ما يظهر', (tester) async {
      await _open(
        tester,
        '/ops/stock/item?company=c1&item=x',
        {},
        wire: (t) {
          t.on(
            'GET ops/stock/item',
            (_) => apiError('RESOURCE_NOT_FOUND', 404),
          );
        },
      );
      expect(find.text('إعادة المحاولة'), findsOneWidget);
    });
  });

  group('العملاء', () {
    testWidgets('من توقف بإيقاعه، والشرائح، والاشتراكات', (tester) async {
      final h = await _open(tester, '/ops/customers?company=c1', {
        'ops/customers': 'customers',
        'ops/customers/list': 'customers_segment',
        'ops/sales/evidence': 'empty_list',
      });
      expect(find.text('عميلان توقفا عن الشراء بعد انتظام'), findsOneWidget);
      expect(find.text('منهم 1 من الأكبر شراءً'), findsOneWidget);
      expect(find.text('59 يوماً'), findsOneWidget);
      expect(_has('وكان كل 10 أيام'), findsOneWidget);
      expect(find.text('5 عملاء اشتروا في السنة'), findsOneWidget);
      expect(_has('بلا عملاء الآن: الأفضل'), findsOneWidget);
      expect(_has(ltr('120.000')), findsWidgets);
      expect(find.text('الجارية'), findsOneWidget); // بلا السابقة المكررة
      await _tap(tester, find.text('الأوفياء'));
      expect(_last(h, 'ops/customers/list').queryParameters['list'], 'loyal');
      expect(find.byType(CustomerListScreen), findsOneWidget);
      _back(tester);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('عيادة النور للجلدية'));
      final q = _last(h, 'ops/sales/evidence').queryParameters;
      expect(q['by'], 'customer');
      expect(q['group'], endsWith(':8'));
      expect(q['from'], '2024-12-31');
    });

    testWidgets('المجهول مجهول: لا «لم يتوقف أحد»', (tester) async {
      await _open(tester, '/ops/customers', {
        'ops/customers': 'unknown_customers',
      });
      expect(find.text('من توقف عن الشراء: غير معلوم'), findsOneWidget);
      expect(find.text('شرائح العملاء: غير متاحة'), findsOneWidget);
      expect(find.text('اشتراكات أودو شهرياً'), findsOneWidget);
      expect(_has('لم يتوقف أحد'), findsNothing);
      expect(_has('لم يشترِ أحد'), findsNothing);
    });

    testWidgets('الفارغ يُقال فارغاً، والاشتراكات غير المعلنة بسببها', (
      tester,
    ) async {
      await _open(tester, '/ops/customers', {
        'ops/customers': 'empty_customers',
      });
      expect(find.text('لم يتوقف أحد ممن يشترون بانتظام'), findsOneWidget);
      expect(_has('لا أوامر بيع مؤكدة باسم عميل'), findsOneWidget);
      expect(_has('لا تعلن اشتراكات'), findsOneWidget);
    });

    testWidgets('بلا أسماء: الأعداد بلا قوائم خلفها', (tester) async {
      final h = await _open(tester, '/ops/customers', {
        'ops/customers': 'blind_customers',
      });
      expect(find.text('عميلان توقفا عن الشراء بعد انتظام'), findsOneWidget);
      expect(_has('أسماء العملاء محجوبة عن حسابك'), findsOneWidget);
      expect(find.text('صيدلية الواحة'), findsNothing);
      await _tap(tester, find.text('الأوفياء'));
      expect(h.transport.sent('GET ops/customers/list'), isEmpty);
    });

    testWidgets('المتابعة تُرسل مرة، والرفض بسبب', (tester) async {
      final sent = <String>[];
      await _open(
        tester,
        '/ops/customers',
        {'ops/customers': 'customers'},
        wire: (t) => t
          ..on('POST ops/customers/followup', (r) {
            expect(r.headers['Idempotency-Key'], isNotEmpty);
            sent.add('create ${r.jsonBody['company']}');
            return _fx('customers_created', 201);
          })
          ..on('POST ops/customers/followup/reject', (r) {
            sent.add('reject ${r.jsonBody['reason']}');
            return okData({});
          }),
      );
      await _tap(tester, find.text('راجعها واعتمدها'));
      await _tap(tester, find.text('أنشئ المهمة'));
      await _tap(tester, find.text('ارفض الاقتراح'));
      await tester.enterText(find.byType(TextField), 'اتصلنا بهم');
      await tester.pump();
      await _tap(tester, find.widgetWithText(FilledButton, 'ارفض الاقتراح'));
      expect(sent, [
        'create ${_data('customers')['company']}',
        'reject اتصلنا بهم',
      ]);
    });

    testWidgets('403', (tester) async {
      await _open(
        tester,
        '/ops/customers',
        {},
        wire: (t) {
          t.on('GET ops/customers', (_) => _fx('forbidden', 403));
        },
      );
      expect(find.text('إعادة المحاولة'), findsOneWidget);
    });

    testWidgets('القوائم: من توقف، والاشتراكات، والفارغة', (tester) async {
      await _open(
        tester,
        '/ops/customers/list?list=x',
        {},
        wire: (t) {
          t.on(
            'GET ops/customers/list',
            (r) => _fx(switch (r.url.queryParameters['list']) {
              'subs_active' => 'customers_subs',
              'lapsed' => 'customers_lapsed',
              _ => 'empty_list',
            }),
          );
        },
      );
      expect(find.text('لا شيء في هذه القائمة الآن.'), findsOneWidget);
      final router = GoRouter.of(
        tester.element(find.byType(CustomerListScreen)),
      );
      router.push('/ops/customers/list?list=lapsed');
      await tester.pumpAndSettle();
      expect(find.text('122 يوماً'), findsOneWidget);
      router.push('/ops/customers/list?list=subs_active');
      await tester.pumpAndSettle();
      expect(find.text('غير معلوم'), findsOneWidget); // بلا مبلغ في المصدر
      expect(_has(ltr('120.000')), findsOneWidget);
    });
  });

  testWidgets('المبيعات بحسب العميل كما أتاحها الخادم', (tester) async {
    final h = await _open(tester, '/ops/sales?by=customer', {
      'ops/sales': 'sales_customer',
      'ops/sales/evidence': 'empty_list',
    });
    expect(find.text('العميل'), findsOneWidget);
    expect(find.text(ltr('-5,000.000')), findsOneWidget);
    await _tap(tester, find.text('صيدلية الواحة'));
    final q = _last(h, 'ops/sales/evidence').queryParameters;
    expect(q['by'], 'customer');
    expect(q['group'], isNotEmpty);
    _back(tester);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('القناة'));
    expect(_last(h, 'ops/sales').queryParameters['by'], 'channel');
  });

  testWidgets('الأرقام والأسماء لا تهبط القرص ولا السجل', (tester) async {
    final log = <String>[];
    final old = debugPrint;
    debugPrint = (m, {wrapWidth}) => log.add(m ?? '');
    try {
      final h = await _open(tester, '/ops/books', {
        'ops/books': 'books',
        'ops/stock': 'stock',
        'ops/customers': 'customers',
      });
      final router = GoRouter.of(tester.element(find.byType(BooksScreen)));
      router.push('/ops/stock');
      await tester.pumpAndSettle();
      router.push('/ops/customers');
      await tester.pumpAndSettle();
      expect(find.text('صيدلية الواحة'), findsWidgets);

      const secrets = ['5510.250', '57889', 'صيدلية الواحة', 'كريم الشمس'];
      for (final s in secrets) {
        expect(log.where((m) => m.contains(s)), isEmpty);
        expect(
          h.secureStore.values.values.where((v) => v.contains(s)),
          isEmpty,
        );
        final bytes = utf8.encode(s);
        for (final f in h.tempDir.listSync(recursive: true).whereType<File>()) {
          expect(
            _contains(f.readAsBytesSync(), bytes),
            isFalse,
            reason: '$s في ${f.path}',
          );
        }
      }
    } finally {
      debugPrint = old;
    }
  });

  group('عرض 360 بنص 1.3', () {
    for (final (path, key, name) in [
      ('/ops/books', 'ops/books', 'books'),
      (
        '/ops/books/statement/trial',
        'ops/books/statement/trial',
        'statement_trial',
      ),
      ('/ops/books/aging', 'ops/books/aging', 'aging_parties'),
      ('/ops/books/aging?bucket=older', 'ops/books/aging', 'aging_bucket'),
      ('/ops/books/lines?to=2026-12-30', 'ops/books/lines', 'lines'),
      ('/ops/books/receipts', 'ops/books/receipts', 'receipts'),
      ('/ops/stock', 'ops/stock', 'stock_all'),
      ('/ops/stock/item', 'ops/stock/item', 'stock_item'),
      ('/ops/customers', 'ops/customers', 'customers'),
      ('/ops/customers/list', 'ops/customers/list', 'customers_lapsed'),
      ('/ops/customers/list', 'ops/customers/list', 'customers_subs'),
      ('/ops/sales?by=customer', 'ops/sales', 'sales_customer'),
    ]) {
      testWidgets(name, (tester) async {
        tester.platformDispatcher
          ..textScaleFactorTestValue = 1.3
          ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
            disableAnimations: true,
          );
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await _open(tester, path, {key: name});
        tester.view.physicalSize = const ui.Size(360, 6000);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // المال لا يُقص بنقاط.
        for (final p in tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        )) {
          if (p.text.toPlainText().contains('\u2066') &&
              p.text.toPlainText().contains('.')) {
            expect(p.didExceedMaxLines, isFalse, reason: p.text.toPlainText());
          }
        }
      });
    }
  });
}

bool _contains(List<int> hay, List<int> needle) {
  for (var i = 0; i + needle.length <= hay.length; i++) {
    if (listEquals(hay.sublist(i, i + needle.length), needle)) return true;
  }
  return false;
}
