/// سلوك «اسأل» الحي وأدوار القناة وأسماء القوائم، ومراكز الفريق والنشاط
/// والمؤشرات والمحفوظات وتسليم العهدة.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lynomia_hub_app/features/workday/work_repository.dart';
import 'package:lynomia_hub_app/design/icons.dart';
import 'package:lynomia_hub_app/design/viz.dart';
import 'package:lynomia_hub_app/design/widgets.dart';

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

Map<String, dynamic> _member(String id, String name, String role) => {
  'user': {'id': id, 'name': name},
  'role': role,
};

Future<TestHarness> _channel(
  WidgetTester tester,
  String myRole,
  List<Map<String, dynamic>> members,
) async {
  final h = await openAt(
    tester,
    '/channels/c1?name=%D8%B9%D8%A7%D9%85',
    wire: (t) => t
      ..onData('GET comments', {'comments': <dynamic>[]})
      ..onData('GET conversations', {'channels': <dynamic>[]})
      ..onData('GET conversations/c1/members', {
        'my_role': myRole,
        'can_manage': myRole == 'owner' || myRole == 'moderator',
        'can_post': true,
        'members': members,
      })
      ..onData('PUT conversations/c1/members/u2', {'member': {}}),
  );
  await _tap(tester, find.byTooltip('الأعضاء'));
  return h;
}

/// زر داخل صف عضو بعينه.
Finder _inRow(String name, String tooltip) => find.descendant(
  of: find.widgetWithText(LynRow, name),
  matching: find.byTooltip(tooltip),
);

void main() {
  group('اسأل Hub', () {
    testWidgets('المراحل تظهر قبل الإجابة، ثم تحل الإجابة ومصدرها محلها', (
      tester,
    ) async {
      final live = StreamController<List<int>>();
      final h = await openAt(
        tester,
        '/ask',
        wire: (t) => t.onStream('POST ask/stream', () => live.stream),
      );
      await tester.enterText(find.byType(EditableText).last, 'كم مشروعاً؟');
      await tester.pump();
      await tester.tap(find.byTooltip('إرسال'));
      await tester.pump();
      expect(find.text('يبحث في بياناتك…'), findsOneWidget);

      live.add(sse('progress', {'stage': 'think', 'step': 1}));
      // الحدث يصل على قطعتين في منتصف حرف عربي — كما يفعل الاتصال الحقيقي.
      final read = sse('progress', {
        'stage': 'read',
        'label': 'المشاريع',
        'rows': 4,
      });
      final cut = read.indexWhere((b) => b > 127) + 1;
      live.add(read.sublist(0, cut));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('المشاريع: 4'), findsNothing);
      live.add(read.sublist(cut));
      await tester.pump();
      await tester.pump();
      expect(find.text('قرأ المشاريع: 4 سجل'), findsOneWidget);
      expect(find.text('يحلل ما قرأه…'), findsOneWidget);

      live.add(
        sse('done', {
          'data': {
            'ok': true,
            'answer': 'لديك أربعة مشاريع',
            'thread': 'th1',
            'sources': [
              {'n': 1, 'label': 'المشاريع', 'rows': 4, 'module': 'projects'},
            ],
          },
        }),
      );
      await live.close();
      await tester.pumpAndSettle();
      expect(find.text('لديك أربعة مشاريع'), findsOneWidget);
      expect(find.text('يحلل ما قرأه…'), findsNothing);
      expect(h.transport.sent('POST ask/stream').single.jsonBody, {
        'q': 'كم مشروعاً؟',
      });

      // السؤال التالي يكمل المحادثة نفسها.
      h.transport.onStream(
        'POST ask/stream',
        () => Stream.value(
          sse('done', {
            'data': {'ok': true, 'answer': 'نعم'},
          }),
        ),
      );
      await tester.enterText(find.byType(EditableText).last, 'أكيد؟');
      await tester.pump();
      await _tap(tester, find.byTooltip('إرسال'));
      expect(
        h.transport.sent('POST ask/stream').last.jsonBody['thread'],
        'th1',
      );
    });

    testWidgets('انقطاع البث خطأ صريح لا إجابة ناقصة، ولا يُعاد السؤال', (
      tester,
    ) async {
      final live = StreamController<List<int>>();
      final h = await openAt(
        tester,
        '/ask',
        wire: (t) => t.onStream('POST ask/stream', () => live.stream),
      );
      await tester.enterText(find.byType(EditableText).last, 'كم؟');
      await tester.pump();
      await tester.tap(find.byTooltip('إرسال'));
      await tester.pump();
      live.add(sse('progress', {'stage': 'think'}));
      await tester.pump();
      // إغلاق التيار يمر بمنطقة الزمن الحقيقي لا الوهمي.
      await tester.runAsync(() async {
        unawaited(live.close());
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(h.transport.sent('POST ask/stream'), hasLength(1));
      expect(find.byType(SelectableText), findsNothing);
    });
  });

  group('أدوار القناة', () {
    final members = [
      _member('u1', 'هند', 'owner'),
      _member('u2', 'سالم', 'member'),
      _member('u3', 'ريم', 'moderator'),
    ];

    testWidgets('المالك يرقي عضواً، والمالك الوحيد لا يُمس', (tester) async {
      final h = await _channel(tester, 'owner', members);
      expect(_inRow('هند', 'تغيير الدور'), findsNothing);
      expect(_inRow('هند', 'إزالة العضو'), findsNothing);
      expect(_inRow('ريم', 'تغيير الدور'), findsOneWidget);

      await _tap(tester, _inRow('سالم', 'تغيير الدور'));
      await _tap(tester, find.widgetWithText(LynRow, 'مشرف').last);
      expect(
        h.transport.sent('PUT conversations/c1/members/u2').single.jsonBody,
        {'role': 'moderator'},
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('منح الملكية ينتظر التأكيد', (tester) async {
      final h = await _channel(tester, 'owner', members);
      await _tap(tester, _inRow('سالم', 'تغيير الدور'));
      await _tap(tester, find.widgetWithText(LynRow, 'مالك').last);
      expect(h.transport.sent('PUT conversations/c1/members/u2'), isEmpty);
      await _tap(tester, find.text('إلغاء'));
      expect(h.transport.sent('PUT conversations/c1/members/u2'), isEmpty);

      await _tap(tester, _inRow('سالم', 'تغيير الدور'));
      await _tap(tester, find.widgetWithText(LynRow, 'مالك').last);
      await _tap(tester, find.text('تأكيد'));
      expect(
        h.transport.sent('PUT conversations/c1/members/u2').single.jsonBody,
        {'role': 'owner'},
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('المشرف يغير من هم دونه وبأدوار دونه، والعضو لا يغير شيئاً', (
      tester,
    ) async {
      await _channel(tester, 'moderator', members);
      expect(_inRow('ريم', 'تغيير الدور'), findsNothing);
      await _tap(tester, _inRow('سالم', 'تغيير الدور'));
      expect(find.widgetWithText(LynRow, 'ضيف'), findsOneWidget);
      expect(find.text('يدير القناة وكل أعضائها'), findsNothing);
      expect(find.text('يضيف الأعضاء والضيوف ويزيلهم'), findsNothing);
      await tester.pumpWidget(const SizedBox());

      await _channel(tester, 'member', members);
      expect(find.widgetWithText(LynRow, 'سالم'), findsOneWidget);
      expect(find.byTooltip('تغيير الدور'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('القائمة تعرض اسم المشروع لا معرّفه', (tester) async {
    await openAt(
      tester,
      '/m/tasks',
      wire: (t) {
        final schema = schemaPayload();
        (((schema['modules'] as List).first as Map)['fields'] as List).add({
          'key': 'projectId',
          'label': 'المشروع',
          'type': 'ref',
          'ref': 'projects',
        });
        t
          ..onData('GET schema', schema)
          ..on(
            'GET tasks',
            (_) => okList(
              [
                {'id': 't1', 'title': 'تجهيز', 'projectId': 'p-uuid-9'},
                {'id': 't2', 'title': 'مراجعة', 'projectId': 'p-uuid-8'},
              ],
              refs: {
                'projectId': {'p-uuid-9': 'برج السلام'},
              },
            ),
          );
      },
    );
    expect(find.textContaining('برج السلام'), findsWidgets);
    expect(find.textContaining('p-uuid'), findsNothing);
  });

  group('مراكز التشغيل', () {
    testWidgets('النشاط: «تحميل المزيد» يكمل من حيث انتهى ثم يختفي', (
      tester,
    ) async {
      Map<String, dynamic> entry(String id, String name) => {
        'id': id,
        'action': 'تعديل',
        'name': name,
        'user': 'سارة',
        'module_label': 'المهام',
        'created_at': '2026-03-02T09:00:00Z',
      };
      final h = await openAt(
        tester,
        '/ops/activity',
        wire: (t) => t.on(
          'GET ops/activity',
          (r) => okData(
            r.url.queryParameters['before'] == null
                ? {
                    'items': [entry('9', 'الأحدث')],
                    'next_before': '9',
                  }
                : {
                    'items': [entry('4', 'الأقدم')],
                    'next_before': null,
                  },
          ),
        ),
      );
      expect(find.text('تعديل: الأقدم'), findsNothing);
      await _tap(tester, find.text('تحميل المزيد'));
      expect(
        h.transport.sent('GET ops/activity').last.url.queryParameters['before'],
        '9',
      );
      expect(find.text('تعديل: الأحدث'), findsOneWidget);
      expect(find.text('تعديل: الأقدم'), findsOneWidget);
      expect(find.text('تحميل المزيد'), findsNothing);
    });

    testWidgets('الفريق: التنبيه يفتح ملف صاحبه، والعضو يفتح ملفه', (
      tester,
    ) async {
      Map<String, dynamic> emp(String id, String name) => {
        'id': id,
        'name': name,
        'version': 1,
      };
      final h = await openAt(
        tester,
        '/ops/team',
        wire: (t) => t
          ..onData('GET ops/team', {
            'alerts': [
              {
                'who': 'سالم',
                'title': 'إقامة',
                'why': 'تنتهي بعد 5 أيام',
                'employee_id': 'e1',
              },
            ],
            'departments': [
              {
                'name': 'التصميم',
                'members': [
                  {'id': 'e2', 'name': 'ريم', 'title': 'مصممة'},
                ],
              },
            ],
          })
          ..onData('GET hr/e1', emp('e1', 'سالم'))
          ..onData('GET hr/e2', emp('e2', 'ريم')),
      );
      expect(find.text('يحتاج انتباهك · 1'), findsOneWidget);
      await _tap(tester, find.text('ريم'));
      expect(h.transport.sent('GET hr/e2'), isNotEmpty);
      expect(h.transport.sent('GET hr/e1'), isEmpty);
      GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('سالم — إقامة'));
      expect(h.transport.sent('GET hr/e1'), isNotEmpty);
    });

    testWidgets('المؤشرات: القيمة كما صاغها الخادم، وبلا قراءة لا يُختلق رقم', (
      tester,
    ) async {
      await openAt(
        tester,
        '/ops/kpis',
        wire: (t) => t.onData('GET ops/kpis', {
          'summary': {'on': 1, 'warn': 0, 'off': 1},
          'items': [
            {
              'name': 'الإيراد',
              'health': 'on',
              'health_label': 'على المسار',
              'shown': '12,500 د.ك',
              'target': 12000,
              'target_shown': '12,000 د.ك',
              'trend': [
                {'value': 1200, 'at': '2026-10-01T09:00:00Z'},
                {'value': 1250.5},
              ],
            },
            {
              'name': 'الرضا',
              'health': 'off',
              'health_label': 'متأخر',
              'shown': null,
              'trend': <dynamic>[],
            },
          ],
        }),
      );
      expect(find.text('12,500 د.ك'), findsOneWidget);
      expect(find.text('الهدف 12,000 د.ك'), findsOneWidget);
      expect(find.text('بلا قراءة'), findsOneWidget);
      expect(
        tester.widget<SparkLine>(find.byType(SparkLine)).say,
        allOf(startsWith('الاتجاه: من 1,200، '), endsWith(' إلى 1,250.5')),
      );
    });
  });

  testWidgets(
    'المحفوظات: الإزالة على العنصر نفسه، وما لم يعد متاحاً لا يُسرد',
    (tester) async {
      var removed = false;
      final h = await openAt(
        tester,
        '/saved',
        wire: (t) => t
          ..on(
            'GET saved',
            (_) => okData({
              'saved': [
                if (!removed)
                  {'id': 's1', 'available': true, 'title': 'قرار الاجتماع'},
                {'id': 's2', 'available': false, 'title': 'نص لم يعد يحق له'},
              ],
            }),
          )
          ..on('DELETE saved/s1', (_) {
            removed = true;
            return okData({'ok': true});
          }),
      );
      expect(find.text('نص لم يعد يحق له'), findsNothing);
      expect(find.text('لم تعد متاحة لك'), findsOneWidget);
      await _tap(tester, find.byIcon(LynIcons.circleX).first);
      expect(h.transport.sent('DELETE saved/s1'), hasLength(1));
      expect(h.transport.sent('DELETE saved/s2'), isEmpty);
      expect(find.text('قرار الاجتماع'), findsNothing);
    },
  );

  group('العهدة', () {
    Future<TestHarness> asset(
      WidgetTester tester, {
      required bool handover,
      required bool recover,
    }) async {
      final h = await openAt(
        tester,
        '/r/assets/a1',
        wire: (t) {
          final schema = schemaPayload();
          (schema['modules'] as List).add({
            'key': 'assets',
            'label': 'الأصول',
            'can': {'v': true},
            'fields': [
              {'key': 'title', 'label': 'العنوان', 'type': 'text'},
            ],
          });
          t
            ..onData('GET schema', schema)
            ..onData('GET assets/a1', {
              'id': 'a1',
              'version': 1,
              'title': 'لابتوب',
            })
            ..onData('GET assets/a1/actions', {'actions': <dynamic>[]})
            ..onData('GET custody/a1/abilities', {
              'can_handover': handover,
              'can_recover': recover,
              'reason': recover ? null : 'not_held',
            })
            ..onData('GET ops/options/users', {
              'items': [
                {'id': 'u5', 'name': 'نورة'},
              ],
            })
            ..onData('POST custody/a1/handover', {'ok': true})
            ..onData('POST custody/a1/recover', {'ok': true});
        },
      );
      final tab = find.text('الإجراءات');
      if (tab.evaluate().isNotEmpty) await _tap(tester, tab);
      return h;
    }

    testWidgets('التسليم: المستلم المختار وحده، وبعد التأكيد', (tester) async {
      final h = await asset(tester, handover: true, recover: false);
      expect(find.text('استرجاع العهدة'), findsNothing);
      expect(find.text('ليس في عهدة أحد الآن'), findsOneWidget);
      await _tap(tester, _button('تسليم لموظف آخر'));
      await _tap(tester, find.text('نورة'));
      expect(h.transport.sent('POST custody/a1/handover'), isEmpty);
      await _tap(tester, find.text('تأكيد'));
      final sent = h.transport.sent('POST custody/a1/handover').single;
      // `at` شرط الخادم (CustodyHandover::handoverRules).
      expect(sent.jsonBody, {
        'user_id': 'u5',
        'at': WorkRepository.ymd(DateTime.now()),
      });
      expect(
        sent.headers.keys.map((k) => k.toLowerCase()),
        contains('idempotency-key'),
      );
    });

    testWidgets('الاسترجاع بتأكيد، ومن لا أهلية له لا يرى فعلاً', (
      tester,
    ) async {
      final h = await asset(tester, handover: false, recover: true);
      expect(find.text('تسليم لموظف آخر'), findsNothing);
      await _tap(tester, _button('استرجاع العهدة'));
      expect(h.transport.sent('POST custody/a1/recover'), isEmpty);
      await _tap(tester, _button('استرجاع العهدة').last);
      expect(
        h.transport.sent('POST custody/a1/recover').single.jsonBody['at'],
        WorkRepository.ymd(DateTime.now()),
      );
      await tester.pumpWidget(const SizedBox());

      final none = await asset(tester, handover: false, recover: false);
      expect(none.transport.sent('GET custody/a1/abilities'), isNotEmpty);
      expect(find.text('تسليم لموظف آخر'), findsNothing);
      expect(find.text('استرجاع العهدة'), findsNothing);
    });
  });
}
