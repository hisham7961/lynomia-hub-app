/// الشاشات على خادم v2.639.0، بردوده هو كما التُقطت من حزمة اختباراته، ثم
/// بقيم لم يعرفها التطبيق ومفاتيح ناقصة: لا انهيار، ولا رقم لم يقله الخادم.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lynomia_hub_app/core/api/feature_api.dart';
import 'package:lynomia_hub_app/core/errors/api_exception.dart';

import '../fakes/screen_sweep.dart';

final _id = RegExp('[0-9a-f]{8}-[0-9a-f-]{27}');
const _one = '0b84c4fb-0640-4aaf-9d32-d0a300ae99af';

/// الجديد في v1.5.0 لا يعرفه الخادم القديم: ردوده من خادمه هو.
const _fresh = {
  'outlook': 'ops/outlook',
  'outlook_young': 'ops/outlook',
  'reports': 'ops/reports',
  'report_profit': 'ops/reports/run/profit',
  'report_cashflow': 'ops/reports/run/cashflow',
  'report_stock': 'ops/reports/run/stock',
  'approval_turn': 'approvals/$_one',
  'approval_approved': 'approvals/$_one',
  'dg_board': 'ops/compliance',
  'dg_duty': 'ops/compliance/compliance/$_one',
  'dg_plan': 'ops/continuity/$_one',
  'plan2': 'ops/plans/$_one',
  'plan2_diff': 'ops/plans/$_one/difference',
  'wf2_employee': 'ops/workforce/$_one',
  'wf2_follow': 'ops/workforce/tasks/$_one',
};

void main() {
  final rows = [
    for (final r in old2639)
      if (screenOf(r.path, r.query) case final s?) (r, s),
  ];

  final byPath = <String, List<(Saved, String)>>{};
  for (final x in rows) {
    byPath.putIfAbsent(x.$1.path.replaceAll(_id, '*'), () => []).add(x);
  }
  for (final (i, (r, screen)) in rows.indexed) {
    testWidgets('v2.639: $i ${r.path.replaceAll(_id, '*')} ${r.status}', (
      tester,
    ) async {
      final s = await Sweep.open(tester, screen, r, old2639);
      final got = await s.show(r.body, r.status);
      expect(got.errors, isEmpty, reason: '$screen ${r.query}');
    });
  }

  final firsts = [
    for (final all in byPath.values)
      ?all.where((x) => x.$1.status == 200).firstOrNull,
    for (final MapEntry(key: file, value: path) in _fresh.entries)
      (
        Saved(
          path,
          '',
          200,
          jsonDecode(File('test/fixtures/ops/$file.json').readAsStringSync())
              as Map<String, dynamic>,
        ),
        '/$path',
      ),
  ];
  for (final (i, (r, screen)) in firsts.indexed) {
    testWidgets('ناقص ومجهول: $i ${r.path.replaceAll(_id, '*')}', (
      tester,
    ) async {
      final data = {'data': r.body['data']};
      final s = await Sweep.open(tester, screen, r, old2639);
      final known =
          '${(await s.show(r.body)).texts.join(' ')} '
          '${jsonEncode(r.body)} ${lengths(data).join(' ')}';
      final top = spots(data).where((x) => x.split('/').length == 3);

      Object? unknown(Object? x) => switch (x) {
        final Map<dynamic, dynamic> m => {
          for (final e in m.entries) e.key as String: unknown(e.value),
        },
        final List<dynamic> v => [for (final e in v) unknown(e)],
        final String v when codeLike.hasMatch(v) => 'zz_new',
        _ => x,
      };
      for (final (what, change) in [
        ('قيم مجهولة', unknown(data)),
        for (final k in top) ('بلا $k', touched(data, k, null)),
      ]) {
        final got = await s.show({
          ...r.body,
          ...change! as Map<String, dynamic>,
        });
        expect(got.errors, isEmpty, reason: '$screen: $what');
        expect(newNumbers(got.texts, known), isEmpty, reason: '$screen: $what');
      }
    });
  }

  // ما كان يُقال قبل v1.5.0 عن قيمة لم يعرفها التطبيق.
  for (final (file, path, say, change) in [
    (
      'approval_turn',
      'approvals/$_one',
      'أُغلق الطلب عند هذه الخطوة',
      '/data/approval/chain/steps/*/state',
    ),
    ('plan2', 'ops/plans/$_one', 'هذه مسودة لم', '/data/version_state'),
  ]) {
    testWidgets('مجهول لا يُقال عنه شيء: $say', (tester) async {
      final body = jsonDecode(
        File('test/fixtures/ops/$file.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final r = Saved(path, '', 200, body);
      final s = await Sweep.open(tester, '/$path', r, old2639);
      var odd = touched(body, change, (_) => 'zz_new');
      odd = touched(odd, '/data/state', (_) => 'zz_new');
      final got = await s.show(odd!);
      expect(got.errors, isEmpty);
      expect(got.texts.where((t) => t.contains(say)), isEmpty);
      expect(got.texts.where((t) => t.contains('zz_new')), isEmpty);
    });
  }

  group('رد ناقص', () {
    void lacks(Map<String, dynamic> d, List<String> must) => expect(
      () => complete(d, must),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiErrorCode.incompleteReply,
        ),
      ),
    );

    test('مفتاح غائب يُقال، والفارغ والمجهول جواب', () {
      lacks({}, ['items']);
      lacks(
        {
          'items': [
            {'n': 1},
            <String, dynamic>{},
          ],
        },
        ['items.*.n'],
      );
      expect(complete({'items': <Object>[]}, ['items', 'items.*.n']).m, {
        'items': <Object>[],
      });
      complete({'items': null}, ['items', 'items.*.n']);
    });

    test('ما غاب أبوه، أو قيل سبب غيابه، لا يُسأل عنه', () {
      complete({}, ['cash.total']);
      complete(
        {
          'cash': {'state': 'unavailable', 'reason': 'لم يصل المصدر'},
        },
        ['cash.total'],
      );
    });
  });
}
