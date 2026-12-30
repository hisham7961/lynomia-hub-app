/// ما أعيد وصله في شاشات العمل: موافقة موقع لكل ضغطة، ومحادثة تسأل «ما
/// الجديد؟» وهي ظاهرة فقط، ومجموعة تتوسع، وسبب الخادم، والماسح.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lynomia_hub_app/design/shapes.dart';
import 'package:lynomia_hub_app/design/theme.dart';
import 'package:lynomia_hub_app/features/scanner/scanner_screen.dart';

import '../fakes/fakes.dart';
import 'screens_test.dart' show openAt;

void _lifecycle(WidgetTester tester, AppLifecycleState s) =>
    tester.binding.handleAppLifecycleStateChanged(s);

void main() {
  group('الحضور', () {
    Map<String, dynamic> day(String state) => {
      'state': state,
      'attendance': {'time_in': '08:00', 'time_out': null},
      'can': {
        'check_in': state == 'not_checked_in',
        'check_out': state == 'checked_in',
      },
      'modes': ['مكتب'],
      'location': {'recorded_by_server': true},
    };

    testWidgets('الموافقة لضغطة واحدة: الانصراف بعدها بلا موقع', (
      tester,
    ) async {
      final place = FakeLocationSource()..here = FakeLocationSource.fix(1);
      final h = await openAt(
        tester,
        '/workday',
        harness: TestHarness.create(location: place),
        wire: (t) {
          t
            ..onData('GET attendance/today', day('not_checked_in'))
            ..on('POST attendance/check-in', (_) {
              t.onData('GET attendance/today', day('checked_in'));
              return okData({'message': 'ok'});
            })
            ..onData('POST attendance/check-out', {'message': 'ok'});
        },
      );
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تسجيل الحضور'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      final first = h.transport.sent('POST attendance/check-in').single;
      expect(first.jsonBody['location_consent'], isTrue);
      expect(first.jsonBody['lat'], place.here!.lat);

      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
      await tester.tap(find.text('تسجيل الانصراف'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      final out = h.transport.sent('POST attendance/check-out').single;
      expect(out.jsonBody.keys, isNot(contains('lat')));
      expect(out.jsonBody.keys, isNot(contains('location_consent')));
    });

    testWidgets('تعذر الموقع: يُسجَّل ويقال إنه بلا موقع', (tester) async {
      final h = await openAt(
        tester,
        '/workday',
        harness: TestHarness.create(location: FakeLocationSource()),
        wire: (t) => t
          ..onData('GET attendance/today', day('not_checked_in'))
          ..onData('POST attendance/check-in', {'message': 'ok'}),
      );
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تسجيل الحضور'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('سُجل بلا موقع: تعذرت قراءته'), findsOneWidget);
      expect(
        h.transport.sent('POST attendance/check-in').single.jsonBody.keys,
        isNot(contains('lat')),
      );
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('الرفض برمزه لا بنص الخادم، والشاشة تتحدث', (tester) async {
      final h = await openAt(
        tester,
        '/workday',
        wire: (t) => t
          ..onData('GET attendance/today', day('not_checked_in'))
          ..on(
            'POST attendance/check-in',
            (_) => apiError(
              'BUSINESS_RULE_VIOLATION',
              422,
              message: 'نص الخادم',
              details: {'reason': 'open_shift_previous_day'},
            ),
          ),
      );
      final before = h.transport.sent('GET attendance/today').length;
      await tester.tap(find.text('تسجيل الحضور'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('وردية مفتوحة من يوم سابق'), findsOneWidget);
      expect(find.text('نص الخادم'), findsNothing);
      expect(
        h.transport.sent('GET attendance/today').length,
        greaterThan(before),
      );
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('المحادثة المفتوحة', () {
    Map<String, dynamic> msg(String id, String body) => {
      'id': id,
      'mine': false,
      'read': true,
      'body': body,
      'created_at': '2026-09-08T10:00:00Z',
    };

    testWidgets(
      'تسأل بالمؤشر، وتحمّل عند الجديد، وتصمت في الخلفية وتحت غيرها',
      (tester) async {
        var messages = [msg('m1', 'الأولى')];
        var fresh = <Map<String, dynamic>>[];
        final h = await openAt(
          tester,
          '/messages/u2?name=x',
          wire: (t) => t
            ..on(
              'GET dm/threads/u2/messages',
              (_) => okData({
                'user': {'name': 'سارة'},
                'messages': messages,
                'cursor': 'c${messages.length}',
              }),
            )
            ..on(
              'GET dm/threads/u2/since',
              (r) => okData({
                'events': fresh,
                'cursor': r.url.queryParameters['cursor'],
                'typing': <String>[],
              }),
            ),
        );
        int since() => h.transport.sent('GET dm/threads/u2/since').length;
        int full() => h.transport.sent('GET dm/threads/u2/messages').length;
        Future<void> wait(int seconds) async {
          await tester.pump(Duration(seconds: seconds));
          await tester.pump();
        }

        expect(full(), 1);
        await wait(12);
        expect((since(), full()), (1, 1), reason: 'لا جديد ⇒ لا تحميل');

        messages = [...messages, msg('m2', 'الثانية')];
        fresh = [msg('m2', 'الثانية')];
        await wait(12);
        await tester.pumpAndSettle();
        expect((since(), full()), (2, 2));
        expect(find.text('الثانية'), findsOneWidget);
        fresh = [];
        await wait(12);
        expect(
          h.transport
              .sent('GET dm/threads/u2/since')
              .last
              .url
              .queryParameters['cursor'],
          'c2',
        );

        // الخلفية: لا نداء واحداً، والعودة تسأل فوراً.
        final quiet = since();
        _lifecycle(tester, AppLifecycleState.inactive);
        _lifecycle(tester, AppLifecycleState.hidden);
        _lifecycle(tester, AppLifecycleState.paused);
        await wait(120);
        expect(since(), quiet);
        _lifecycle(tester, AppLifecycleState.hidden);
        _lifecycle(tester, AppLifecycleState.inactive);
        _lifecycle(tester, AppLifecycleState.resumed);
        await wait(0);
        expect(since(), quiet + 1);

        // شاشة فوقها: لا سؤال عما لا يُرى.
        final router = GoRouter.of(tester.element(find.byType(Scaffold).last))
          ..push('/notifications').ignore();
        await tester.pumpAndSettle();
        final covered = since();
        await wait(36);
        expect(since(), covered);
        router.pop();
        await tester.pumpAndSettle();

        // كل دقيقة تحميل كامل: التعديل والحذف والختم لا يراها المؤشر.
        final loads = full();
        await wait(12);
        await wait(12);
        await wait(12);
        await wait(12);
        await wait(12);
        expect(full(), loads + 1);
        await tester.pumpWidget(const SizedBox());
      },
    );
  });

  testWidgets('المجموعة: إضافة مشاركين تنشئ مجموعة جديدة وتفتحها', (
    tester,
  ) async {
    final h = await openAt(
      tester,
      '/channels/g1?name=%D8%A7%D9%84%D9%81%D8%B1%D9%8A%D9%82',
      wire: (t) => t
        ..onData('GET comments', {'comments': <dynamic>[]})
        ..onData('GET conversations', {
          'groups': [
            {'id': 'g1', 'kind': 'group', 'title': 'الفريق'},
          ],
        })
        ..onData('GET conversations/g1/members', {
          'can_post': true,
          'members': [
            {
              'user': {'id': 'u1', 'name': 'أنا'},
              'role': 'member',
            },
          ],
        })
        ..onData('GET conversations/g2/members', {'can_post': true})
        ..onData('GET ops/options/users', {
          'items': [
            {'id': 'u1', 'name': 'أنا'},
            {'id': 'u5', 'name': 'نورة'},
          ],
        })
        ..onData('POST groups/g1/participants', {
          'conversation': {'id': 'g2', 'kind': 'group'},
          'forked_from': 'g1',
        }),
    );
    await tester.tap(find.byTooltip('الأعضاء'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة مشاركين'));
    await tester.pumpAndSettle();
    expect(find.textContaining('مجموعة جديدة'), findsWidgets);
    final create = find.widgetWithText(FilledButton, 'إنشاء المجموعة');
    Future<void> pick(String name) async {
      await tester.tap(find.byType(ActionChip).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    await pick('أنا'); // عضو أصلاً — لا يُضاف
    expect(tester.widget<FilledButton>(create).onPressed, isNull);
    await pick('نورة');
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(h.transport.sent('POST groups/g1/participants').single.jsonBody, {
      'participants': ['u5'],
    });
    expect(h.transport.sent('GET conversations/g2/members'), isNotEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  group('سبب الخادم لغياب الفعل', () {
    Future<void> record(
      WidgetTester tester,
      String module,
      String path,
      Map<String, dynamic> answer,
    ) async {
      await openAt(
        tester,
        '/r/$module/x1',
        wire: (t) {
          final schema = schemaPayload();
          (schema['modules'] as List).add({
            'key': module,
            'label': module,
            'can': {'v': true},
            'fields': [
              {'key': 'title', 'label': 'العنوان', 'type': 'text'},
            ],
          });
          t
            ..onData('GET schema', schema)
            ..onData('GET $module/x1', {'id': 'x1', 'version': 1, 'title': 'س'})
            ..onData('GET $module/x1/actions', {'actions': <dynamic>[]})
            ..onData('GET $path', answer);
        },
      );
      final tab = find.text('الإجراءات');
      if (tab.evaluate().isNotEmpty) {
        await tester.tap(tab);
        await tester.pumpAndSettle();
      }
    }

    testWidgets('الإجازة: طلبي أنا', (tester) async {
      await record(tester, 'leaves', 'leaves/x1/decision', {
        'can_decide': false,
        'reason': 'self_request',
      });
      expect(find.textContaining('يقرره مديرك'), findsOneWidget);
      expect(find.text('الموافقة على الإجازة'), findsNothing);
    });

    testWidgets('الدفعة: سُددت', (tester) async {
      await record(tester, 'fin', 'fin/x1/pay-options', {
        'can_pay': false,
        'reason': 'settled',
      });
      expect(find.text('سُدد المبلغ كاملاً'), findsOneWidget);
    });

    testWidgets('العهدة: من لا يملك الفعل لا يُحدَّث عنه', (tester) async {
      await record(tester, 'assets', 'custody/x1/abilities', {
        'can_handover': false,
        'can_recover': false,
        'reason': 'not_permitted',
      });
      expect(find.text('ليس في عهدة أحد الآن'), findsNothing);
    });
  });

  testWidgets('الماسح: الرمز يحله الخادم ويفتح سجله، والمجهول يقال', (
    tester,
  ) async {
    late void Function(String) read;
    final h = await openAt(
      tester,
      '/notifications',
      wire: (t) => t
        ..on(
          'GET identity/resolve/LYN-1',
          (_) => rawJson({'type': 'asset', 'module': 'tasks', 'id': 't1'}),
        )
        ..on(
          'GET identity/resolve/GHOST',
          (_) => rawJson({'type': 'none', 'gtin': false}),
        ),
    );
    final ctx = tester.element(find.byType(Scaffold).last);
    Navigator.of(ctx)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => ScannerScreen(
              view: (_, onCode) {
                read = onCode;
                return const SizedBox();
              },
            ),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
    read('GHOST');
    read('GHOST'); // إطار الكاميرا التالي — لا نداء ثانياً
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(h.transport.sent('GET identity/resolve/GHOST'), hasLength(1));
    expect(find.text('لا سجل مطابق لهذا الرمز ضمن نطاقك'), findsOneWidget);

    read('LYN-1');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(h.transport.sent('GET tasks/t1'), isNotEmpty);
  });

  group('مسار المراحل', () {
    const stages = [
      'مسودة أولى',
      'قيد المراجعة',
      'بانتظار الاعتماد',
      'معتمد',
      'قيد التنفيذ',
      'بانتظار العميل',
      'مُسلّم',
      'مغلق نهائياً',
    ];

    Future<void> pump(
      WidgetTester tester,
      int current, {
      TextDirection dir = TextDirection.rtl,
      double scale = 1,
      double width = 343,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: lynTheme(Brightness.light),
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Directionality(
              textDirection: dir,
              child: Center(
                child: SizedBox(
                  width: width,
                  child: Stations(stages, current: current),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// كل تسمية إما كاملة في المرأى وإما خارجه كلها.
    void whole(WidgetTester tester, int must) {
      final view = tester.getRect(find.byType(Stations));
      for (var i = 0; i < stages.length; i++) {
        final r = tester.getRect(find.text(stages[i]));
        final out = r.right <= view.left + .5 || r.left >= view.right - .5;
        final inside = r.left >= view.left - .5 && r.right <= view.right + .5;
        expect(out || inside, isTrue, reason: 'مقصوصة: ${stages[i]}');
        if (i == must) expect(inside, isTrue, reason: stages[i]);
      }
    }

    testWidgets('لا تسمية مقصوصة عند أي مرحلة، بالاتجاهين وبخط أكبر', (
      tester,
    ) async {
      for (final dir in TextDirection.values) {
        for (final scale in [1.0, 1.6]) {
          for (var i = 0; i < stages.length; i++) {
            await pump(tester, i, dir: dir, scale: scale);
            whole(tester, i);
          }
        }
      }
    });

    testWidgets('السحب يقف على حدود محطة', (tester) async {
      await pump(tester, 0);
      for (final dx in [30.0, 95.0, 140.0]) {
        await tester.drag(find.byType(Stations), Offset(dx, 0));
        await tester.pumpAndSettle();
        final view = tester.getRect(find.byType(Stations));
        for (final s in stages) {
          final r = tester.getRect(find.text(s));
          expect(
            r.right <= view.left + 1 ||
                r.left >= view.right - 1 ||
                (r.left >= view.left - 1 && r.right <= view.right + 1),
            isTrue,
            reason: '$s بعد $dx',
          );
        }
      }
    });
  });
}
