/// التطبيق الكامل بما أعيد وصله: الروابط قبل الدخول، والدفع، والاستئناف،
/// والخبيئة دون اتصال، والمثبتات، والإصدار والدعم، والمظهر المحفوظ.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/app.dart';
import 'package:lynomia_hub_app/app/bootstrap/launch_controller.dart';
import 'package:lynomia_hub_app/core/push/fcm_push_provider.dart';
import 'package:lynomia_hub_app/core/push/push_message.dart';
import 'package:lynomia_hub_app/features/auth/login_screen.dart';
import 'package:lynomia_hub_app/features/portal/client_home_screen.dart';
import 'package:lynomia_hub_app/features/records/record_screen.dart';

import '../fakes/fakes.dart';
import '../features/client_experience_test.dart' show clientBootstrapPayload;
import 'rtl_app_test.dart' show appConfigPayload, wireAuthenticatedRoutes;
import 'screens_test.dart' show openAt;

Future<void> _pumpApp(WidgetTester tester, TestHarness h) async {
  addTearDown(h.dispose);
  await tester.pumpWidget(
    LynomiaApp(container: h.container, listenAppLinks: false),
  );
  await tester.pumpAndSettle();
}

void _openLink(WidgetTester tester, String url) =>
    // الحالة خاصة، وفتح الرابط مكشوف للاختبار وحده.
    // ignore: avoid_dynamic_calls
    (tester.state(find.byType(LynomiaApp)) as dynamic).openLink(Uri.parse(url));

/// ملفات الخبيئة المشفرة تحتاج وقتاً حقيقياً داخل الوقت المزيف.
Future<void> _settleIo(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder f) =>
    tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);

Map<String, dynamic> _prefs(List<String> pinned, {int max = 12}) {
  final targets = [
    for (final (token, label) in [('tasks', 'المهام'), ('crm', 'العملاء')])
      {
        'token': 'm:$token',
        'label': label,
        'module': token,
        'pinned': pinned.contains('m:$token'),
      },
  ];
  return {
    'notify': {'mute': <String>[], 'muteable': <dynamic>[]},
    'pins': {
      'pinned': [
        for (final t in targets)
          if (t['pinned']! as bool) t,
      ],
      'targets': targets,
      'max': max,
    },
  };
}

void main() {
  group('الروابط', () {
    testWidgets('رابط قبل الدخول يُحفظ ويُفتح بعده', (tester) async {
      final h = TestHarness.create();
      wireAuthenticatedRoutes(h);
      await _pumpApp(tester, h);
      expect(find.byType(LoginScreen), findsOneWidget);

      _openLink(tester, 'https://hub.example.com/app/tasks/t1');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(h.transport.sent('GET tasks/t1'), isEmpty);

      await h.seedSession();
      await h.container.launch.start();
      await tester.pumpAndSettle();
      expect(find.byType(RecordScreen), findsOneWidget);
      expect(h.transport.sent('GET tasks/t1'), isNotEmpty);
    });

    testWidgets('رابط التفعيل يُفتح قبل الدخول، والغريب يُتجاهل', (
      tester,
    ) async {
      final h = TestHarness.create();
      h.transport
        ..onData('GET app-config', appConfigPayload())
        ..on(
          'GET activation/tok-1',
          (_) => apiError('RESOURCE_NOT_FOUND', 404),
        );
      await _pumpApp(tester, h);
      _openLink(tester, 'https://hub.example.com/admin/secrets');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(h.container.inbox.hasPending, isFalse);

      _openLink(tester, 'https://hub.example.com/app/activate/tok-1');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('رابط داخلي لحساب عميل: بيته لا سجل داخلي', (tester) async {
      final h = TestHarness.create();
      await h.seedSession();
      h.transport
        ..onData('GET app-config', appConfigPayload())
        ..onData('GET bootstrap', clientBootstrapPayload())
        ..onData('GET portal/home', {'projects': <dynamic>[]});
      await _pumpApp(tester, h);
      _openLink(tester, 'https://hub.example.com/m/tasks/t1');
      await tester.pumpAndSettle();
      expect(find.byType(ClientHomeScreen), findsOneWidget);
      expect(h.transport.sent('GET tasks/t1'), isEmpty);
    });
  });

  group('الدفع', () {
    Future<(TestHarness, FakeMessagingAdapter)> pump(
      WidgetTester tester,
    ) async {
      final adapter = FakeMessagingAdapter(token: 'fcm-w1');
      final h = TestHarness.create(pushProvider: FcmPushProvider(adapter));
      await h.seedSession();
      wireAuthenticatedRoutes(h);
      h.transport
        ..onData('POST push/register', {'registered': true})
        ..onData('GET notifications/unread-count', {'unread': 2});
      await _pumpApp(tester, h);
      return (h, adapter);
    }

    testWidgets('في المقدمة: شريط يفتح السجل، والشارة من الحمولة', (
      tester,
    ) async {
      final (h, adapter) = await pump(tester);
      expect(
        h.transport.sent('POST push/register').single.jsonBody['token'],
        'fcm-w1',
      );
      adapter.foreground.add(
        const PushMessage(
          title: 'مهمة مسندة إليك',
          data: {'unread': '5', 'module': 'tasks', 'id': 't1'},
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(h.container.account.unreadNotifications, 5);
      expect(find.textContaining('مهمة مسندة إليك'), findsOneWidget);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SnackBarAction, 'فتح'));
      await tester.pumpAndSettle();
      expect(find.byType(RecordScreen), findsOneWidget);
    });

    testWidgets('التجريبي يُعرض بلا زر ولا ملاحة', (tester) async {
      final (_, adapter) = await pump(tester);
      adapter.opened.add(const PushMessage(data: {'category': 'test'}));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('وصل إشعار تجريبي من مركز منصة الجوال'), findsOneWidget);
      expect(find.byType(SnackBarAction), findsNothing);
      expect(find.byType(RecordScreen), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('بلا مزود: الحساب يقول «غير مهيأة» ولا يُطلب تسجيل', (
      tester,
    ) async {
      final h = await openAt(tester, '/account');
      expect(find.textContaining('غير مهيأة'), findsOneWidget);
      expect(h.transport.sent('POST push/register'), isEmpty);
    });
  });

  group('الاستئناف', () {
    Future<TestHarness> pump(WidgetTester tester) async {
      final h = TestHarness.create();
      await h.seedSession();
      wireAuthenticatedRoutes(h);
      await _pumpApp(tester, h);
      return h;
    }

    testWidgets('صيانة أثناء الاستعمال تحجب، وانتهاؤها يعيد', (tester) async {
      final h = await pump(tester);
      h.transport.onData('GET health', {
        'status': 'maintenance',
        'maintenance': true,
      });
      await h.container.resume.checkHealth(force: true);
      await tester.pumpAndSettle();
      expect(h.container.launch.state, isA<LaunchMaintenance>());
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(h.container.launch.state, isA<LaunchReady>());
    });

    testWidgets('الإغلاق برمزه 503 LOCKDOWN', (tester) async {
      final h = await pump(tester);
      h.transport.on('GET health', (_) => apiError('LOCKDOWN', 503));
      await h.container.resume.checkHealth(force: true);
      await tester.pumpAndSettle();
      expect((h.container.launch.state as LaunchMaintenance).lockdown, isTrue);
    });
  });

  group('الخبيئة دون اتصال', () {
    Future<TestHarness> list(
      WidgetTester tester,
      String module,
      String syncClass,
    ) => openAt(
      tester,
      '/m/$module',
      wire: (t) {
        final schema = schemaPayload();
        (schema['modules'] as List)
          ..removeWhere((m) => (m as Map)['key'] == module)
          ..add({
            'key': module,
            'label': module,
            'sync_class': syncClass,
            'can': {'v': true},
            'fields': [
              {'key': 'title', 'label': 'العنوان', 'type': 'text'},
            ],
          });
        t
          ..onData('GET schema', schema)
          ..on(
            'GET $module',
            (_) => okList([
              {'id': 'x1', 'title': 'سجل حي', 'version': 1},
            ]),
          )
          ..onData('GET sync/$module', {
            'module': module,
            'sync_class': syncClass,
            'cacheable': true,
            'records': [
              {'id': 'x9', 'title': 'سجل مخبأ', 'version': 1},
            ],
            'tombstones': <dynamic>[],
            'has_tombstones': true,
            'next_cursor': 'c1',
            'has_more': false,
            'sync_version': 'v1',
          });
      },
    );

    Future<void> reopenOffline(
      WidgetTester tester,
      TestHarness h,
      String module,
    ) async {
      h.transport.on(
        'GET $module',
        (_) => throw http.ClientException('offline'),
      );
      final router = GoRouter.of(tester.element(find.byType(Scaffold).last))
        ..pop();
      await tester.pumpAndSettle();
      router.push('/m/$module');
      await _settleIo(tester);
    }

    testWidgets('القابل: فتح القائمة يملؤها، والانقطاع يعرضها بتاريخها', (
      tester,
    ) async {
      final h = await list(tester, 'tasks', 'CACHEABLE_INCREMENTAL');
      await _settleIo(tester);
      expect(find.text('سجل حي'), findsOneWidget);
      await reopenOffline(tester, h, 'tasks');
      expect(find.text('سجل مخبأ'), findsOneWidget);
      expect(find.textContaining('آخر مزامنة'), findsOneWidget);
      expect(find.text('سجل حي'), findsNothing);
    });

    testWidgets('الحساس: لا مزامنة ولا أثر، والانقطاع خطأ صادق', (
      tester,
    ) async {
      final h = await list(tester, 'vault', 'SENSITIVE_NO_PERSIST');
      await _settleIo(tester);
      expect(h.transport.sent('GET sync/vault'), isEmpty);
      expect(
        await tester.runAsync(() => h.container.sync.hasDiskTrace('vault')),
        isFalse,
      );
      await reopenOffline(tester, h, 'vault');
      expect(find.text('سجل مخبأ'), findsNothing);
      expect(find.text('سجل حي'), findsNothing);
    });
  });

  group('المثبتات', () {
    testWidgets('التثبيت من شاشته يظهر على الرئيسية ويفتح وحدته', (
      tester,
    ) async {
      var pinned = <String>[];
      final h = await openAt(
        tester,
        '/pins',
        wire: (t) => t
          ..on('GET prefs', (_) => okData(_prefs(pinned)))
          ..on('POST prefs/pin', (r) {
            pinned = [r.jsonBody['token'] as String];
            return okData({'pinned': true, 'pins': pinned});
          }),
      );
      expect(find.text('مثبت 0 من 12'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('pin-m:tasks')),
          matching: find.byType(Switch),
        ),
      );
      await tester.pumpAndSettle();
      final sent = h.transport.sent('POST prefs/pin').single;
      expect(sent.jsonBody['token'], 'm:tasks');
      expect(sent.headers['Idempotency-Key'], isNotEmpty);
      expect(find.text('مثبت 1 من 12'), findsOneWidget);

      GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();
      expect(find.text('المثبتات'), findsOneWidget);
      await tester.tap(find.text('المهام').first);
      await tester.pumpAndSettle();
      expect(find.text('مراجعة العقد'), findsOneWidget);
    });

    testWidgets('عند السقف لا يُثبَّت جديد، ويبقى الإلغاء', (tester) async {
      await openAt(
        tester,
        '/pins',
        wire: (t) => t.onData('GET prefs', _prefs(['m:tasks'], max: 1)),
      );
      Switch at(String token) => tester.widget<Switch>(
        find.descendant(
          of: find.byKey(Key('pin-$token')),
          matching: find.byType(Switch),
        ),
      );
      expect(at('m:tasks').onChanged, isNotNull);
      expect(at('m:crm').onChanged, isNull);
    });
  });

  group('الإصدار والدعم والمظهر', () {
    testWidgets('إصدار أحدث ودعم مهيآن يظهران، وغيابهما لا يترك سطراً', (
      tester,
    ) async {
      final cfg = appConfigPayload();
      cfg['version_gate'] = {
        'android': {'min': '', 'latest': '99.0.0'},
        'force_update': false,
      };
      cfg['support_url'] = 'https://support.example.com/help';
      await openAt(
        tester,
        '/account',
        wire: (t) => t.onData('GET app-config', cfg),
      );
      await _scrollTo(tester, find.byKey(const Key('account-support')));
      expect(find.byKey(const Key('account-update-available')), findsOneWidget);
    });

    testWidgets('بلا إعداد: لا سطر تحديث ولا دعم', (tester) async {
      await openAt(tester, '/account');
      await _scrollTo(tester, find.text('إصدار التطبيق'));
      expect(find.byKey(const Key('account-update-available')), findsNothing);
      expect(find.byKey(const Key('account-support')), findsNothing);
    });

    testWidgets('المظهر المختار هو المحفوظ لا سطوع الجهاز', (tester) async {
      final h = await openAt(tester, '/account');
      BuildContext ctx() => tester.element(find.byType(Scaffold).last);
      expect(ctx().appThemeMode, ThemeMode.system);
      await tester.tap(find.text('داكن'));
      await tester.pumpAndSettle();
      expect(ctx().appThemeMode, ThemeMode.dark);
      expect(
        await tester.runAsync(() => h.container.prefs.get('theme')),
        'dark',
      );
    });
  });

  group('الإشعارات', () {
    testWidgets('المقروء يُحل بـtarget، وبلا وجهة يقولها ويبقى', (
      tester,
    ) async {
      // سجل كان وجهة ثم زال: القائمة تحمله، والخادم عند الفتح يقول لا.
      Map<String, dynamic> n(String id, String text, bool read) => {
        'id': id,
        'kind': 'react',
        'text': text,
        'read': read,
        'target': {'module': 'tasks', 'id': 't1', 'action': 'show'},
        'created_at': '2026-09-08T10:00:00Z',
      };
      final h = await openAt(
        tester,
        '/notifications',
        wire: (t) => t
          ..onData('GET notifications', {
            'notifications': [
              n('n1', 'مهمة قديمة', true),
              n('n2', 'تنبيه عام', false),
            ],
            'unread': 5,
            'cursor': {'next': null, 'has_more': false, 'per': 25},
          })
          ..onData('GET notifications/n1/target', {
            'id': 'n1',
            'target': {'module': 'tasks', 'id': 't1', 'action': 'show'},
          })
          ..onData('POST notifications/n2/read', {
            'id': 'n2',
            'read': true,
            'unread': 4,
            'target': null,
          }),
      );
      expect(h.container.account.unreadNotifications, 5);
      Future<void> open(String text) async {
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
        await tester.tap(find.text('فتح'));
        await tester.pumpAndSettle();
      }

      await open('تنبيه عام');
      expect(find.text('لا وجهة لهذا الإشعار'), findsOneWidget);
      expect(h.container.account.unreadNotifications, 4);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      await open('مهمة قديمة');
      expect(h.transport.sent('POST notifications/n1/read'), isEmpty);
      expect(find.byType(RecordScreen), findsOneWidget);
    });
  });
}
