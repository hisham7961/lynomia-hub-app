/// مدخلا «جودة المصادر» و«أسعار الصرف» في المجالات: بإذن الخادم وحده.
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../fakes/screen_sweep.dart';
import 'screens_test.dart' show openAt;

typedef _Map = Map<String, dynamic>;

void main() {
  _Map data(String path) =>
      (jsonDecode(jsonEncode(old2639.firstWhere((s) => s.path == path).body))
              as _Map)['data']
          as _Map;

  Future<void> open(
    WidgetTester tester,
    String domain,
    Map<String, bool> more,
  ) async {
    final o = data('ops/overview');
    await openAt(
      tester,
      '/domains/$domain',
      wire: (t) => t
        ..onData('GET bootstrap', data('bootstrap'))
        ..onData('GET ops/overview', {
          ...o,
          'access': {...o['access'] as _Map, ...more},
        }),
    );
    await tester.pumpAndSettle();
  }

  for (final (domain, key, title) in [
    ('finance', 'sources', 'جودة المصادر'),
    ('administration', 'exchange_rates', 'أسعار الصرف'),
  ]) {
    testWidgets('$title: خادم لا يعرفها أو لا يمنحها، فلا مدخل', (
      tester,
    ) async {
      await open(tester, domain, {});
      expect(find.text(title), findsNothing);
      await open(tester, domain, {key: false});
      expect(find.text(title), findsNothing);
    });

    testWidgets('$title: يمنحها الخادم فتظهر', (tester) async {
      await open(tester, domain, {key: true});
      await tester.scrollUntilVisible(find.text(title), 300);
      expect(find.text(title), findsOneWidget);
    });
  }
}
