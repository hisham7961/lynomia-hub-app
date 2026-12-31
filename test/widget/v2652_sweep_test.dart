/// شاشات v1.6.0 على ردود خادم v2.652.0 كما التُقطت من حزمة اختباراته، ثم بقيم لم
/// يعرفها التطبيق ومفاتيح ناقصة: لا انهيار، ولا رقم لم يقله الخادم.
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../fakes/screen_sweep.dart';

final _id = RegExp('[0-9a-f]{8}-[0-9a-f-]{27}');

/// كل كلمة آلية صارت كلمة لم يعرفها التطبيق، والمتشابه يبقى متشابهاً.
Object? _unknown(Object? x) => switch (x) {
  final Map<dynamic, dynamic> m => {
    for (final e in m.entries) e.key as String: _unknown(e.value),
  },
  final List<dynamic> v => [for (final e in v) _unknown(e)],
  final String v when codeLike.hasMatch(v) => 'zz_$v',
  _ => x,
};

void main() {
  final server = [...new2652, ...old2639];
  for (final (i, r) in new2652.indexed) {
    final screen = screenOf(r.path, r.query);
    if (screen == null) continue;
    testWidgets('$i ${r.path.replaceAll(_id, '*')} ${r.status}', (
      tester,
    ) async {
      final s = await Sweep.open(tester, screen, r, server);
      final got = await s.show(r.body, r.status);
      expect(got.errors, isEmpty, reason: '$screen ${r.query}');
      if (r.status != 200) return;

      final data = {'data': r.body['data']};
      final known =
          '${got.texts.join(' ')} ${jsonEncode(r.body)} '
          '${lengths(data).join(' ')}';
      final top = spots(data).where((x) => x.split('/').length == 3);
      for (final (what, change) in [
        ('قيم مجهولة', _unknown(data)),
        for (final k in top) ('بلا $k', touched(data, k, null)),
      ]) {
        final odd = await s.show({
          ...r.body,
          ...change! as Map<String, dynamic>,
        });
        expect(odd.errors, isEmpty, reason: '$screen: $what');
        expect(newNumbers(odd.texts, known), isEmpty, reason: '$screen: $what');
      }
    });
  }
}
