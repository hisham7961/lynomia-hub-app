/// سلوك الشاشات المعاد تركيبها: ما يُرسل، وما يُحجب، وما لا يُخترع.
library;

import 'dart:ui' as ui;

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lynomia_hub_app/app/app.dart';
import 'package:lynomia_hub_app/core/api/json.dart';
import 'package:lynomia_hub_app/design/shapes.dart';
import 'package:lynomia_hub_app/design/theme.dart';
import 'package:lynomia_hub_app/features/portal/portal_models.dart';
import 'package:lynomia_hub_app/features/portal/portal_screens.dart';
import 'package:lynomia_hub_app/features/search/message_path.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart' show uncut;
import '../features/client_experience_test.dart' show clientBootstrapPayload;
import 'rtl_app_test.dart' show appConfigPayload, wireAuthenticatedRoutes;

Future<TestHarness> openAt(
  WidgetTester tester,
  String path, {
  void Function(ScriptedHttpClient t)? wire,
  bool client = false,
  TestHarness? harness,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const ui.Size(420, 1600);
  addTearDown(tester.view.reset);
  final h = harness ?? TestHarness.create();
  addTearDown(h.dispose);
  await h.seedSession();
  if (client) {
    h.transport
      ..onData('GET app-config', appConfigPayload())
      ..onData('GET bootstrap', clientBootstrapPayload())
      ..onData('GET portal/home', {'projects': <dynamic>[]});
  } else {
    wireAuthenticatedRoutes(h);
  }
  wire?.call(h.transport);
  await tester.pumpWidget(
    LynomiaApp(container: h.container, listenAppLinks: false),
  );
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push(path);
  await tester.pumpAndSettle();
  return h;
}

const _secret = 'sk-should-never-appear';

void main() {
  group('نموذج السجل', () {
    testWidgets('التعديل يرسل ما تغير وحده بنسخته، والسر لا يُعرض ولا يُرسل', (
      tester,
    ) async {
      final h = await openAt(
        tester,
        '/r/tasks/t1/edit',
        wire: (t) {
          final schema = schemaPayload();
          final fields =
              ((schema['modules'] as List).first as Map)['fields'] as List;
          (fields.last as Map).remove('readonly');
          t
            ..onData('GET schema', schema)
            ..onData('GET tasks/t1', {
              'id': 't1',
              'title': 'تجهيز العرض',
              'details': 'تفاصيل المهمة',
              'status': 'جارية',
              'api_key': _secret,
              'version': 3,
            })
            ..onData('PATCH tasks/t1', {'id': 't1', 'version': 4});
        },
      );
      expect(find.textContaining(_secret), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'تجهيز العرض'),
        'تجهيز العرض النهائي',
      );
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      final sent = h.transport.sent('PATCH tasks/t1').single;
      expect(sent.jsonBody, {'title': 'تجهيز العرض النهائي'});
      expect(
        sent.headers['If-Match'] ?? sent.headers['if-match'],
        contains('3'),
      );
    });

    testWidgets('بلا تغيير لا يُرسل شيء', (tester) async {
      final h = await openAt(tester, '/r/tasks/t1/edit');
      await tester.tap(find.text('حفظ'));
      await tester.pump();
      expect(find.text('لا تغييرات للحفظ'), findsOneWidget);
      expect(h.transport.sent('PATCH tasks/t1'), isEmpty);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('ورقة القرار', () {
    Map<String, dynamic> card(String status, {bool can = true}) => {
      'approval': {
        'id': 'a1',
        'title': 'مصروف استضافة',
        'type': 'مصروف',
        'status': status,
        'amount': '2458.500',
        'currency': 'KWD',
        'can_decide': can,
        'created_at': '2026-09-01T08:00:00Z',
      },
    };

    testWidgets('الاعتماد يختم الورقة، والمبلغ بمنازله كما بُث', (
      tester,
    ) async {
      final h = await openAt(
        tester,
        '/approvals/a1',
        wire: (t) {
          t.onData('GET approvals/a1', card('معلق'));
          t.on('POST approvals/a1/approve', (_) {
            t.onData('GET approvals/a1', card('معتمد', can: false));
            return okData(card('معتمد', can: false));
          });
        },
      );
      expect(find.textContaining('2,458.500'), findsOneWidget);
      expect(find.byType(Stamp), findsNothing);

      await tester.tap(find.text('اعتماد'));
      await tester.pumpAndSettle();
      expect(find.byType(Stamp), findsOneWidget);
      expect(find.text('معتمد'), findsOneWidget);
      final sent = h.transport.sent('POST approvals/a1/approve').single;
      expect(
        sent.headers.keys.map((k) => k.toLowerCase()),
        contains('idempotency-key'),
      );
    });

    testWidgets('التقادم لا يختم، ومن لا قرار له لا يرى الزرين', (
      tester,
    ) async {
      await openAt(
        tester,
        '/approvals/a1',
        wire: (t) {
          t.onData('GET approvals/a1', card('معلق'));
          t.on('POST approvals/a1/approve', (_) {
            t.onData('GET approvals/a1', card('معلق', can: false));
            return apiError('VERSION_CONFLICT', 409);
          });
        },
      );
      await tester.tap(find.text('اعتماد'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('الطلب تقادم'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(find.byType(Stamp), findsNothing);
      expect(find.text('اعتماد'), findsNothing);
      expect(find.text('رفض'), findsNothing);
    });
  });

  testWidgets('مرفقات السجل: المصاب محجوب، والحذف بتأكيد ولمن يملكه', (
    tester,
  ) async {
    final h = await openAt(
      tester,
      '/r/tasks/t1',
      wire: (t) {
        Map<String, dynamic> file(
          String id,
          String name,
          bool del,
          String av,
        ) => {
          'id': id,
          'original_name': name,
          'av_status': av,
          'can': {'download': true, 'delete': del},
        };
        t
          ..onData('GET attachments', {
            'files': [
              file('f1', 'عرض.pdf', true, 'clean'),
              file('f2', 'فيروس.exe', false, 'infected'),
            ],
          })
          ..onData('DELETE attachments/f1', {'deleted': true});
      },
    );
    await tester.ensureVisible(find.text('المرفقات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرفقات'));
    await tester.pumpAndSettle();
    expect(find.text('محجوب: ملف مصاب'), findsOneWidget);
    await tester.tap(find.text('فيروس.exe'));
    await tester.pumpAndSettle();
    expect(h.transport.sent('GET files/f2/download'), isEmpty);

    expect(find.byTooltip('حذف الملف'), findsOneWidget);
    await tester.tap(find.byTooltip('حذف الملف'));
    await tester.pumpAndSettle();
    expect(h.transport.sent('DELETE attachments/f1'), isEmpty);
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    expect(h.transport.sent('DELETE attachments/f1'), hasLength(1));
  });

  testWidgets('رفع مرفق: أجزاؤه بترتيبها كما في الجهاز، والإذن المرفوض يُقال', (
    tester,
  ) async {
    final files = FakeFileSource()..allowed = false;
    final bytes = List.generate(150 * 1024, (i) => i % 251);
    const session = 'files/upload-session';
    final h = await openAt(
      tester,
      '/r/tasks/t1',
      harness: TestHarness.create(fileSource: files),
      wire: (t) => t
        ..onData('GET attachments', {'files': <dynamic>[]})
        ..onData('POST $session', {'token': 'u1', 'chunk_size': 1024})
        ..onData('PUT $session/u1/chunk', {'received': true})
        ..onData('POST $session/u1/complete', {'files': <dynamic>[]}),
    );
    await tester.ensureVisible(find.text('المرفقات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرفقات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الكاميرا'));
    await tester.pumpAndSettle();
    expect(find.text('تعذر الرفع'), findsOneWidget);
    expect(h.transport.sent('POST $session'), isEmpty);

    files
      ..allowed = true
      ..put('عرض.pdf', bytes);
    await tester.tap(find.text('المستندات'));
    await tester.pumpAndSettle();
    final start = h.transport.sent('POST $session').single.jsonBody;
    expect(start['filename'], 'عرض.pdf');
    expect(start['size'], bytes.length);
    final parts = h.transport.sent('PUT $session/u1/chunk');
    expect(
      [for (final p in parts) String.fromCharCodes(p.formParts['i']!)],
      ['0', '1', '2'],
    );
    expect([for (final p in parts) ...p.formParts['chunk']!], bytes);
    expect(
      h.transport.sent('POST $session/u1/complete').single.jsonBody['parts'],
      3,
    );
  });

  testWidgets('قائمة الوحدة: مرشح الحالة يُسأل عنه الخادم لا الصفحة المحلية', (
    tester,
  ) async {
    final h = await openAt(tester, '/m/tasks');
    await tester.ensureVisible(find.text('منجزة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('منجزة').first);
    await tester.pumpAndSettle();
    expect(
      h.transport.sent('GET tasks').last.url.queryParameters['status'],
      'منجزة',
    );
  });

  testWidgets('إجازة: القرار يظهر بأهلية الخادم وحدها', (tester) async {
    for (final can in [true, false]) {
      final h = await openAt(
        tester,
        '/r/leaves/l1',
        wire: (t) {
          final schema = schemaPayload();
          (schema['modules'] as List).add({
            'key': 'leaves',
            'label': 'الإجازات',
            'can': {'v': true},
            'fields': [
              {'key': 'name', 'label': 'الاسم', 'type': 'text'},
            ],
          });
          t
            ..onData('GET schema', schema)
            ..onData('GET leaves/l1', {
              'id': 'l1',
              'name': 'سنوية',
              'version': 1,
            })
            ..onData('GET leaves/l1/actions', {'actions': <dynamic>[]})
            ..onData('GET leaves/l1/decision', {
              'can_decide': can,
              'can_approve': can,
              'can_reject': can,
            })
            ..onData('POST leaves/l1/decide', {'ok': true});
        },
      );
      await tester.tap(find.text('الإجراءات'));
      await tester.pumpAndSettle();
      expect(
        find.text('الموافقة على الإجازة'),
        can ? findsOneWidget : findsNothing,
      );
      if (can) {
        await tester.tap(find.text('الموافقة على الإجازة'));
        await tester.pumpAndSettle(const Duration(seconds: 5));
        expect(
          h.transport.sent('POST leaves/l1/decide').single.jsonBody['decision'],
          'approve',
        );
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('كتم نوع إشعار يرسل القائمة كاملة بلا إسقاط المكتوم قبله', (
    tester,
  ) async {
    final h = await openAt(
      tester,
      '/notifications',
      wire: (t) => t
        ..onData('GET notifications', {
          'notifications': <dynamic>[],
          'unread': 0,
          'cursor': {'next': null, 'has_more': false},
        })
        ..onData('GET prefs', {
          'notify': {
            'mute': ['task'],
            'muteable': [
              {'key': 'task', 'label': 'المهام', 'muted': true},
              {'key': 'comment', 'label': 'التعليقات', 'muted': false},
            ],
          },
        })
        ..onData('PUT prefs', {'ok': true})
        ..onData('PATCH prefs', {'ok': true}),
    );
    await tester.tap(find.byTooltip('ما الذي يصلك'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'التعليقات'));
    await tester.pumpAndSettle(const Duration(seconds: 5));
    final sent = h.transport.requests.lastWhere(
      (r) => r.apiPath == 'prefs' && r.method != 'GET',
    );
    expect(sent.body, allOf(contains('task'), contains('comment')));
  });

  testWidgets('يوم العمل بلا ملف موظف: حالة صادقة لا زر حضور', (tester) async {
    await openAt(
      tester,
      '/workday',
      wire: (t) => t
        ..on(
          'GET attendance/today',
          (_) => apiError(
            'NOT_FOUND',
            404,
            details: {'reason': 'no_employee_profile'},
          ),
        )
        ..on('GET work/today', (_) => apiError('NOT_FOUND', 404)),
    );
    expect(find.textContaining('حسابك غير مربوط بملف موظف'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('طلب دعم مكرر: يُعرض القائم، والتأكيد طلب جديد بمفتاح جديد', (
    tester,
  ) async {
    final h = await openAt(
      tester,
      '/portal/tickets',
      client: true,
      wire: (t) => t
        ..onData('GET portal/tickets', {
          'tickets': <dynamic>[],
          'projects': <dynamic>[],
          'clients': <dynamic>[],
          'priorities': ['عادية'],
        })
        ..on(
          'POST portal/tickets',
          (_) => apiError(
            'CONFLICT',
            409,
            details: {
              'reason': 'duplicate_ticket',
              'duplicate': {'id': 't9', 'subject': 'الدفع متوقف'},
            },
          ),
        ),
    );
    await tester.tap(find.text('طلب جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'الدفع يتوقف');
    await tester.enterText(find.byType(TextFormField).at(1), 'تفاصيل');
    await tester.tap(find.text('إرسال'));
    await tester.pumpAndSettle();
    expect(find.text('الدفع متوقف'), findsOneWidget);
    await tester.tap(find.text('إرسال كطلب مختلف'));
    await tester.pumpAndSettle();

    final sent = h.transport.sent('POST portal/tickets');
    expect(sent, hasLength(2));
    expect(sent.first.jsonBody.containsKey('force'), isFalse);
    expect(sent.last.jsonBody['force'], true);
    String? key(RecordedRequest r) => r.headers.entries
        .where((e) => e.key.toLowerCase() == 'idempotency-key')
        .firstOrNull
        ?.value;
    expect(key(sent.first), isNotNull);
    expect(key(sent.last), isNot(key(sent.first)));
  });

  testWidgets('محادثة من رابط بالمعرّف وحده تحمل اسم صاحبها من الخادم', (
    tester,
  ) async {
    await openAt(
      tester,
      '/messages/u-2',
      wire: (t) => t.onData('GET dm/threads/u-2/messages', {
        'user': {'id': 'u-2', 'name': 'سارة العلي'},
        'messages': <dynamic>[],
      }),
    );
    expect(find.text('سارة العلي'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('مسار مجهول: رسالة مفهومة لا صفحة خام', (tester) async {
    await openAt(tester, '/no/such/place');
    expect(find.textContaining('Page Not Found'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('خط المدة: عدد الأيام كامل، وينزل سطراً إن ضاق عنه', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<Rect> at(double width) async {
      tester.view.physicalSize = Size(width, 400);
      await tester.pumpWidget(
        MaterialApp(
          theme: lynTheme(Brightness.light),
          home: Scaffold(
            body: DateLine(
              from: DateTime(2026, 12, 30),
              to: DateTime(2028, 3),
              fromLabel: '30 ديسمبر 2026',
              toLabel: '1 مارس 2028',
              note: 'بعد 427 يوماً',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(uncut(tester, find.text('بعد 427 يوماً')), isTrue);
      return tester.getRect(find.text('بعد 427 يوماً'));
    }

    final day = find.text('30 ديسمبر 2026');
    final wide = await at(800);
    expect(wide.center.dy, closeTo(tester.getRect(day).center.dy, 4));
    final narrow = await at(320);
    expect(narrow.top, greaterThanOrEqualTo(tester.getRect(day).bottom));
  });

  testWidgets('تقليل الحركة: لا متحرك حجم، والواجهة بحالها النهائية', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await openAt(tester, '/m/tasks');
    expect(find.byType(AnimatedSize), findsNothing);
    expect(find.text('تجهيز العرض'), findsOneWidget);
  });

  test('المتبقي من الفاتورة عشري دقيق بمنازل الأصل', () {
    const i = PortalInvoice(
      id: 'i',
      total: '2400.500',
      paid: '900.000',
      currency: 'KWD',
    );
    expect(invoiceLeft(i), Decimal.parse('1500.5'));
    expect(portalMoney(i, invoiceLeft(i)), '1,500.500 KWD');
  });

  test('وجهة نتيجة الرسائل من هدف الخادم', () {
    expect(messagePath(J({'user_id': 'u1'})), '/messages/u1');
    expect(
      messagePath(J({'module': 'channel', 'record_id': 'c1'})),
      '/channels/c1',
    );
    expect(
      messagePath(J({'module': 'tasks', 'record_id': 't1'})),
      '/r/tasks/t1?tab=comments',
    );
    expect(messagePath(J(const {})), isNull);
  });
}
