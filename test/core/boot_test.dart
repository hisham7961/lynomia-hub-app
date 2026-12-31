/// الإقلاع: ما يعطله يُقال ويُعاد ثم يصل مركز الأخطاء إن كانت جلسة، والجزء الذي
/// لا يُرسم يُقال مكانه بلا نص الخطأ.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/app/boot.dart';
import 'package:lynomia_hub_app/core/telemetry/fault_reporter.dart';
import 'package:lynomia_hub_app/l10n/app_localizations.dart';

import '../fakes/fakes.dart';

const _post = 'POST client-errors';

void main() {
  testWidgets('عطل الإقلاع يُقال ويُعاد، ويصل بعد قراءة الجلسة', (
    tester,
  ) async {
    final framework = FlutterError.onError;
    final platform = PlatformDispatcher.instance.onError;
    final h = TestHarness.create();
    addTearDown(h.dispose);
    h.transport.onData(_post, {'kept': true, 'stop': false});
    var tries = 0;
    await bootApp(
      boot: () async {
        if (++tries < 3) throw StateError('سر على القرص');
        return h.container;
      },
      show: runApp,
      app: (_) => const MaterialApp(home: Text('فُتح')),
    );
    await tester.pumpAndSettle();
    expect(find.text('حدث خطأ'), findsOneWidget);
    expect(find.textContaining('سر'), findsNothing);
    // فشل ثانٍ يعيد الزر حياً.
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    expect(tries, 2);
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    FlutterError.onError = framework;
    PlatformDispatcher.instance.onError = platform;
    expect(find.text('فُتح'), findsOneWidget);
    expect(h.transport.sent(_post), isEmpty, reason: 'لم تُقرأ الجلسة بعد');
    await tester.runAsync(h.seedSession);
    for (var i = 0; i < 5; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(h.transport.sent(_post), hasLength(1));
    expect(h.transport.sent(_post).single.body, isNot(contains('سر')));
  });

  test('عطل قبل قراءة الجلسة: خمسة على الأكثر، وبلا جلسة يسقط', () async {
    Future<int> sent({required bool signedIn}) async {
      final h = TestHarness.create();
      h.transport.onData(_post, {'kept': true, 'stop': false});
      final faults = FaultReporter(api: h.container.api);
      for (var i = 1; i < 9; i++) {
        faults.report(
          StateError('x'),
          StackTrace.fromString(
            '#0      f (package:lynomia_hub_app/a.dart:$i:1)',
          ),
        );
      }
      signedIn ? await h.seedSession() : await h.container.session.restore();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final n = h.transport.sent(_post).length;
      h.dispose();
      return n;
    }

    expect(await sent(signedIn: true), 5);
    expect(await sent(signedIn: false), 0);
  });

  testWidgets('الجزء المعطوب يقول إنه تعطل، وبلا ترجمة يسكت', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(child: BrokenPart()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('حدث خطأ'), findsOneWidget);
    await tester.pumpWidget(const BrokenPart());
    expect(tester.takeException(), isNull);
  });
}
