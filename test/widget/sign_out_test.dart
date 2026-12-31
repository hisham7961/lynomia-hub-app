/// «الخروج من كل الجلسات» لم يؤكده الخادم: يُقال، وصاحبه في مكانه.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
