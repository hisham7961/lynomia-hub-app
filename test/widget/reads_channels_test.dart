/// «من قرأ السجل»، وقنوات الإشعارات، وسبب خلو الشركات، وما بقي بعد استعادة
/// نسخة، ووجهات الإشعارات، ومصدر حُذف: كلها بردود خادم فعلية.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/core/api/api_envelope.dart';
import 'package:lynomia_hub_app/features/notifications/notification_repository.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';
import 'screens_test.dart' show openAt;

/// سجل موظف، ووحدته يرى المستخدم قرّاءها أو لا يراهم ([reads] بلا قيمة: خادم
/// أقدم لا يذكرها).
void _staff(ScriptedHttpClient t, {bool? reads = true}) {
  t
    ..onData('GET schema', {
      'schema_version': 'v1',
      'modules': [
        {
          'key': 'hr',
          'label': 'الموظفون',
          'sync_class': 'SENSITIVE_NO_PERSIST',
          'can': {'v': true, 'a': false, 'e': false, 'd': false},
          'fields': [
            {'key': 'name', 'label': 'الاسم', 'type': 'text'},
          ],
          'reads': ?reads,
        },
      ],
    })
    ..onData('GET hr/e1', {
      'id': 'e1',
      'module': 'hr',
      'name': 'سارة',
      'version': 1,
    })
    ..onData('GET hr/e1/actions', {'actions': <dynamic>[]});
}

Future<void> _menu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('المزيد').last);
  await tester.pumpAndSettle();
}

void main() {
  group('من قرأ السجل', () {
    testWidgets('القارئ ووقته وبابه وما عُرض له، وما لا يُسجَّل تحتها', (
      tester,
    ) async {
      final h = await openAt(
        tester,
        '/r/hr/e1',
        wire: (t) {
          _staff(t);
          t.on('GET hr/e1/reads', (_) => fx('reads'));
        },
      );
      await _menu(tester);
      await tester.tap(find.text('من قرأ السجل'));
      await tester.pumpAndSettle();
      expect(find.text('المالك'), findsOneWidget);
      expect(has('صفحة السجل'), findsOneWidget);
      expect(has('عُرض له: البريد الإلكتروني'), findsNWidgets(2));
      expect(has('يُحفظ 365 يوماً'), findsOneWidget);
      await tester.scrollUntilVisible(
        has('ولا يُسجَّل ما يظهر من السجل'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      // ولا شيء منها على القرص.
      final kept = [
        for (final f in h.tempDir.listSync(recursive: true).whereType<File>())
          utf8.decode(f.readAsBytesSync(), allowMalformed: true),
      ].join();
      expect(kept, isNot(contains('سارة')));
      expect(kept, isNot(contains('عُرض')));
    });

    testWidgets('قائمة خالية لا تنفي القراءة، والتسجيل المتوقف يُقال', (
      tester,
    ) async {
      await openAt(
        tester,
        '/r/hr/e1',
        wire: (t) {
          _staff(t);
          t.on('GET hr/e1/reads', (_) => fx('reads_none'));
        },
      );
      await _menu(tester);
      await tester.tap(find.text('من قرأ السجل'));
      await tester.pumpAndSettle();
      expect(find.text('لم تُسجل له قراءة قبل قراءتك هذه.'), findsOneWidget);
      expect(has('ولا يُسجَّل ما يظهر من السجل'), findsOneWidget);
      expect(has('توقف'), findsNothing);
    });

    testWidgets('توقف التسجيل يُقال ويبقى ما سُجل', (tester) async {
      final d = fxData('reads')
        ..['tracked'] = false
        ..['until'] = '2027-01-03T10:00:00+03:00';
      await openAt(
        tester,
        '/r/hr/e1',
        wire: (t) {
          _staff(t);
          t.onData('GET hr/e1/reads', d);
        },
      );
      await _menu(tester);
      await tester.tap(find.text('من قرأ السجل'));
      await tester.pumpAndSettle();
      expect(has('وتوقف'), findsOneWidget);
      expect(find.text('المالك'), findsOneWidget);
    });

    for (final reads in [false, null]) {
      testWidgets('لا مدخل لمن لا يراهم ولا مع خادم أقدم ($reads)', (
        tester,
      ) async {
        await openAt(tester, '/r/hr/e1', wire: (t) => _staff(t, reads: reads));
        await _menu(tester);
        expect(find.text('من قرأ السجل'), findsNothing);
      });
    }

    testWidgets('رفض الخادم يُعرض بنصه', (tester) async {
      await openAt(
        tester,
        '/r/hr/e1',
        wire: (t) {
          _staff(t);
          t.on('GET hr/e1/reads', (_) => fx('reads_denied', 403));
        },
      );
      await _menu(tester);
      await tester.tap(find.text('من قرأ السجل'));
      await tester.pumpAndSettle();
      expect(find.text('لم تُسجل له قراءة قبل قراءتك هذه.'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('قنوات الإشعارات', () {
    Future<TestHarness> open(WidgetTester tester, String prefs) async {
      final h = await openAt(
        tester,
        '/notifications',
        wire: (t) => t
          ..on('GET prefs', (_) => fx(prefs))
          ..on('PUT prefs', (_) => fx('prefs2_saved')),
      );
      await tester.tap(find.byTooltip('ما الذي يصلك').first);
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('النوع المذكور وحده يُرسل، بلا مساس بالكتم', (tester) async {
      final d = fxData('prefs2');
      for (final c in d['notify']['channels'] as List) {
        if ((c as Map)['key'] == 'mail') c['closed'] = null;
      }
      final h = await openAt(
        tester,
        '/notifications',
        wire: (t) => t
          ..onData('GET prefs', d)
          ..on('PUT prefs', (_) => fx('prefs2_saved')),
      );
      await tester.tap(find.byTooltip('ما الذي يصلك').first);
      await tester.pumpAndSettle();
      final dm = find.ancestor(
        of: find.text('الرسائل المباشرة'),
        matching: find.byType(Column),
      );
      expect(dm, findsWidgets);
      expect(has('تلجرام: لم يُضبط بوتُ تلجرام'), findsOneWidget);
      final types = fxData('prefs2')['notify']['types'] as List;
      final at = types.indexWhere((t) => (t as Map)['key'] == 'dm');
      final mail = find.widgetWithText(FilterChip, 'البريد').at(at);
      await tapOn(tester, mail);
      final sent = h.transport.sent('PUT prefs').single.jsonBody;
      expect(sent, {
        'channels': {
          'dm': unorderedEquals(['push', 'mail']),
        },
      });
    });

    testWidgets('ما لا يُطفأ مقفل ويُقال', (tester) async {
      await open(tester, 'prefs2');
      final locked = tester
          .widgetList<FilterChip>(find.widgetWithText(FilterChip, 'الجوال'))
          .last;
      expect(locked.onSelected, isNull);
      expect(locked.selected, isTrue);
      expect(has('لا يُطفأ لهذا النوع'), findsOneWidget);
      // ساعات الهدوء مطفأة: لا تُذكر.
      expect(has('ساعات الهدوء'), findsNothing);
    });

    testWidgets('اسم القناة المختارة يُقرأ على لونها', (tester) async {
      await open(tester, 'prefs2');
      final chip = find.widgetWithText(FilterChip, 'الجوال').first;
      final label = tester
          .renderObject<RenderParagraph>(
            find.descendant(of: chip, matching: find.byType(RichText)),
          )
          .text
          .style!
          .color!;
      final fill = Theme.of(tester.element(chip)).chipTheme.selectedColor!;
      expect(
        (label.computeLuminance() - fill.computeLuminance()).abs(),
        greaterThan(.5),
      );
    });

    testWidgets('ساعات الهدوء تُعرض بساعتيها', (tester) async {
      final d = fxData('prefs2');
      (d['notify'] as Map)['quiet'] = {'on': true, 'from': 22, 'to': 7};
      await openAt(
        tester,
        '/notifications',
        wire: (t) => t.onData('GET prefs', d),
      );
      await tester.tap(find.byTooltip('ما الذي يصلك').first);
      await tester.pumpAndSettle();
      expect(has('ساعات الهدوء من'), findsOneWidget);
      expect(has('22:00'), findsOneWidget);
      expect(has('07:00'), findsOneWidget);
    });

    testWidgets('خادم أقدم: الكتم وحده', (tester) async {
      final d = fxData('prefs2');
      (d['notify'] as Map)
        ..remove('channels')
        ..remove('types')
        ..remove('quiet');
      await openAt(
        tester,
        '/notifications',
        wire: (t) => t.onData('GET prefs', d),
      );
      await tester.tap(find.byTooltip('ما الذي يصلك').first);
      await tester.pumpAndSettle();
      expect(find.byType(SwitchListTile), findsWidgets);
      expect(find.byType(FilterChip), findsNothing);
      expect(find.text('أين يصلك كل نوع'), findsNothing);
    });
  });

  group('سبب خلو الشركات', () {
    testWidgets('يُقال كما قاله الخادم', (tester) async {
      await openAt(
        tester,
        '/home',
        wire: (t) => t
          ..on('GET bootstrap', (_) => fx('bootstrap_closed'))
          ..on('GET context', (_) => fx('context_closed')),
      );
      expect(has('تُفتح لك شركةٌ يوم 2027-02-08'), findsWidgets);
    });

    testWidgets('ومن له شركات لا يُسأل عنه', (tester) async {
      final h = await openAt(tester, '/home');
      expect(h.transport.sent('GET context'), isEmpty);
    });

    testWidgets('خادم لا يذكره: البيت كما كان', (tester) async {
      await openAt(
        tester,
        '/home',
        wire: (t) => t
          ..on('GET bootstrap', (_) => fx('bootstrap_closed'))
          ..onData('GET context', <String, dynamic>{}),
      );
      expect(has('لا شركة في نطاقك'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('استعادة نسخة: ما بقي على حاله يُقال بسببه', (tester) async {
    await openAt(
      tester,
      '/r/tasks/t1',
      wire: (t) => t
        ..onData('GET tasks/t1', {
          'id': 't1',
          'module': 'tasks',
          'title': 'مهمة',
          'version': 2,
        })
        ..onData('GET tasks/t1/actions', {
          'actions': [
            {
              'action': 'restore-version',
              'label': 'استعادة نسخة',
              'needs': ['version'],
            },
          ],
        })
        ..onData('GET tasks/t1/versions', {
          'versions': [
            {'version': 2, 'current': true, 'restorable': false},
            {'version': 1, 'current': false, 'restorable': true},
          ],
        })
        ..on(
          'POST tasks/t1/actions/restore-version',
          (_) => fx('restore_kept'),
        ),
    );
    await _menu(tester);
    await tester.tap(find.text('سجل النسخ'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('استعادة هذه النسخة'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'استعادة هذه النسخة'));
    await tester.pumpAndSettle();
    expect(find.text('بقي على حاله'), findsOneWidget);
    expect(find.text('المعلومة السرية'), findsOneWidget);
    expect(find.text('لا تحفظ النسخ إلا بصمة السر'), findsOneWidget);
  });

  group('وجهات الإشعارات', () {
    test('الموظف الرقمي والدفاتر والتقرير وإلى أين نتجه', () {
      expect(
        screenPath({
          'name': 'workforce',
          'params': {'id': 'w1'},
        }),
        '/ops/workforce/w1',
      );
      expect(screenPath({'name': 'workforce'}), '/ops/workforce');
      expect(
        screenPath({
          'name': 'books',
          'params': {'company': 'c1'},
        }),
        '/ops/books?company=c1',
      );
      expect(
        screenPath({
          'name': 'outlook',
          'params': {'company': 'c1'},
        }),
        '/ops/outlook?company=c1',
      );
    });

    test('شاشة لا مثيل لها هنا: على الويب، لا وجهة', () {
      for (final name in [
        'market',
        'market_pages',
        'rival',
        'markets',
        'market_entry',
        'presence',
        'value',
        'improvement',
        'processes',
        'process',
        'connect',
        'connect_account',
        'connect_source',
        'store_sales',
        'source_review',
      ]) {
        final n = HubNotificationItem.fromJson({
          'id': 'n',
          'screen': {'name': name, 'params': <String, dynamic>{}},
        });
        expect(n.path, isNull, reason: name);
        expect(n.onWeb, isTrue, reason: name);
      }
      expect(HubNotificationItem.fromJson({'id': 'n'}).onWeb, isFalse);
    });

    testWidgets('النقر على إشعارها يقول إنها على الويب', (tester) async {
      await openAt(
        tester,
        '/notifications',
        wire: (t) => t
          ..onData('GET notifications', {
            'unread': 0,
            'notifications': [
              {
                'id': 'n1',
                'kind': 'market',
                'text': 'تغير سعر منافس',
                'read': true,
                'screen': {'name': 'market', 'params': <String, dynamic>{}},
              },
            ],
          }),
      );
      await tapOn(tester, find.text('تغير سعر منافس'));
      expect(find.text('هذه الشاشة في Hub على الويب.'), findsOneWidget);
    });
  });

  group('مصدر حُذف: مجهول لا صفر', () {
    for (final (path, get, name) in [
      ('/ops/sales', 'ops/sales', 'removed_sales'),
      ('/ops/books', 'ops/books', 'removed_books'),
      ('/ops/stock', 'ops/stock', 'removed_stock'),
      ('/ops/customers', 'ops/customers', 'removed_customers'),
    ]) {
      testWidgets(path, (tester) async {
        await openOps(tester, path, {get: name});
        expect(has('المصدرُ حُذف'), findsWidgets);
        // حُذف ولم «يتأخر»: لا يُقال إن الاستيراد لم يكتمل بعد.
        expect(has('لم يكتمل الاستيراد بعد'), findsNothing);
        for (final zero in ['0', '0.00', '0.000', '0%']) {
          expect(find.text(zero), findsNothing);
        }
        await squeeze(tester);
      });
    }
  });

  testWidgets('ورقة القنوات على 320 بخط مكبر، باللغتين', (tester) async {
    await openAt(
      tester,
      '/notifications',
      wire: (t) => t.on('GET prefs', (_) => fx('prefs2')),
    );
    await tester.tap(find.byTooltip('ما الذي يصلك').first);
    await tester.pumpAndSettle();
    await squeeze(tester);
    await squeeze(tester, locale: 'en');
  });

  testWidgets('ورقة من قرأ السجل على 320 بخط مكبر، باللغتين', (tester) async {
    await openAt(
      tester,
      '/r/hr/e1',
      wire: (t) {
        _staff(t);
        t.on('GET hr/e1/reads', (_) => fx('reads'));
      },
    );
    await _menu(tester);
    await tester.tap(find.text('من قرأ السجل'));
    await tester.pumpAndSettle();
    await squeeze(tester);
    await squeeze(tester, locale: 'en');
  });
}
