/// «الخروج من كل الجلسات» لم يؤكده الخادم: يُقال، وصاحبه في مكانه.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import '../fakes/fakes.dart';
import 'screens_test.dart' show openAt;

void main() {
  testWidgets('الخروج الشامل تعذر: يُقال ولا يُدَّعى، ويُعاد', (tester) async {
    final h = TestHarness.create();
    var down = true;
    await openAt(
      tester,
      '/account',
      harness: h,
      wire: (t) => t.on('POST auth/logout-all', (r) {
        if (down) throw http.ClientException('انقطع', r.url);
        return okData({'revoked': 2});
      }),
    );
    Future<void> leave() async {
      final button = find.widgetWithText(TextButton, 'الخروج من كل الجلسات');
      await tester.scrollUntilVisible(
        button,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(button.first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await leave();
    expect(find.textContaining('لم يؤكد الخادم خروج أجهزتك'), findsOneWidget);
    expect(h.container.session.hasSession, isTrue);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    down = false;
    await leave();
    expect(h.container.session.hasSession, isFalse);
  });

  for (final (name, everywhere, down) in [
    ('الشامل تعذر وقد غادر الشاشة: يُقال، والتتبع توقف', true, true),
    ('الشامل نجح ونقاط لم تصل: يُقال على الدخول', true, false),
    ('خروج هذا الجهاز ونقاط لم تصل: يُقال على الدخول', false, false),
  ]) {
    testWidgets(name, (tester) async {
      final here = FakeLocationSource();
      final h = TestHarness.create(location: here);
      await openAt(
        tester,
        '/home',
        harness: h,
        wire: (t) => t
          ..onData('POST tracking/start', {'session': 'k'})
          ..on('POST tracking/k/points', (r) => throw http.ClientException('x'))
          ..onData('POST auth/logout', {})
          ..on('POST auth/logout-all', (r) {
            if (down) throw http.ClientException('انقطع', r.url);
            return okData({'revoked': 2});
          }),
      );
      final router = GoRouter.of(tester.element(find.byType(Scaffold).last));
      unawaited(router.push('/account'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await h.container.trackingSession.start();
        here.move(1);
        await Future<void>.delayed(Duration.zero);
      });
      final label = everywhere ? 'الخروج من كل الجلسات' : 'تسجيل الخروج';
      await tester.scrollUntilVisible(
        find.text(label),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      if (down) router.pop();
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(h.container.session.hasSession, down);
      if (down) {
        expect(find.textContaining('وتوقف تتبع موقعك'), findsOneWidget);
        expect(h.container.trackingSession.pending, 1);
      } else {
        expect(find.textContaining('آخر نقاط تتبعك'), findsOneWidget);
        expect(h.container.trackingSession.pending, 0);
      }
    });
  }
}
