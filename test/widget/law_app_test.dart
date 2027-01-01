/// الملف القانوني والشاشات المالية: ما يُرسل، ولمن يظهر، وما لا يُحفظ.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/core/api/api_envelope.dart';
import 'package:lynomia_hub_app/design/widgets.dart' show Panel;

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart'
    show fx, goBack, has, pullToRefresh, squeeze, tapOn;
import '../fakes/screen_sweep.dart';
import 'screens_test.dart' show openAt;

typedef _Map = Map<String, dynamic>;

/// أول رد محفوظ لمسار يبدأ بـ[path] ويصدق عليه [where].
(String, _Map) _row(String path, [bool Function(_Map d)? where]) {
  for (final s in new2652) {
    if (s.status != 200 || !RegExp('^$path\$').hasMatch(s.path)) continue;
    final d = (jsonDecode(jsonEncode(s.body)) as _Map)['data'] as _Map;
    if (where == null || where(d)) return (s.path, d);
  }
  throw StateError(path);
}

const _any = '[0-9a-f-]{36}';

/// سجل محفوظ من [module]: معرفه، ومسار ما يقوله الملف القانوني عنه.
(String, String) _record(String module) {
  final id = _row('$module/$_any').$2['id'] as String;
  return ('/r/$module/$id', 'ops/law/$module/$id');
}

/// نقرة والحفظ دائر: مؤشره لا يسكن.
Future<void> _tapBusy(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

http.Response _needsStepUp(RecordedRequest _) => apiError(
  'STEP_UP_REQUIRED',
  428,
  message: 'هذا الإجراء يتطلب تأكيد الهوية بالغرض المرفق',
  details: {'purpose': 'action:x', 'method': 'password'},
);

http.Response _refuse(String field, String why) => apiError(
  'VALIDATION_FAILED',
  422,
  message: why,
  details: {
    field: [why],
  },
);

Future<TestHarness> _open(
  WidgetTester tester,
  String screen, {
  void Function(ScriptedHttpClient t)? wire,
  List<Saved>? server,
}) async {
  final h = await openAt(
    tester,
    screen,
    wire: (t) {
      for (final k in ['bootstrap', 'schema', 'app-config', 'context']) {
        t.routes.remove('GET $k');
      }
      t.fallback = answersOf(server ?? [...new2652, ...old2639]);
      wire?.call(t);
    },
  );
  tester.view.physicalSize = const ui.Size(420, 9000);
  await tester.pumpAndSettle();
  return h;
}

Future<void> _why(WidgetTester tester, String text, String action) async {
  await tester.enterText(find.byType(TextField).last, text);
  await tester.pump();
  await tapOn(tester, find.widgetWithText(FilledButton, action).last);
}

void main() {
  // القواعد وتغيّراتها لا يعلنها `overview.access`: الباب حين يجيب الخادم.
  group('أبواب القواعد', () {
    final path = _row('ops/law/entities/$_any').$1;

    testWidgets('يجيب: بابها في الملف وفي الكيان', (tester) async {
      await _open(
        tester,
        '/ops/law',
        wire: (t) => t.on('GET ops/law/changes', (_) => fx('law_changes')),
      );
      expect(find.text('ينتظر من ينظر فيه: 1'), findsOneWidget);
      await tapOn(tester, find.text('ما تغيّر في النصوص الرسمية'));
      expect(find.text('ما ذهب: 2'), findsOneWidget);
    });

    testWidgets('يجيب عن الكيان: القواعد من ملفه', (tester) async {
      await _open(
        tester,
        '/$path',
        wire: (t) => t.on('GET $path/rules', (_) => fx('law_rules')),
      );
      await tapOn(tester, find.text('القواعد المعتمدة'));
      expect(find.text('تنطبق'), findsWidgets);
    });

    testWidgets('انقطع سؤاله: يُسأل مع التحديث فيظهر', (tester) async {
      var down = true;
      await _open(
        tester,
        '/ops/law',
        wire: (t) => t.on(
          'GET ops/law/changes',
          (r) => down
              ? throw http.ClientException('انقطع', r.url)
              : fx('law_changes'),
        ),
      );
      final door = find.text('ما تغيّر في النصوص الرسمية');
      expect(door, findsNothing);
      down = false;
      await pullToRefresh(tester);
      expect(door, findsOneWidget);
    });

    testWidgets('يرفض: لا باب ولا خطأ', (tester) async {
      for (final screen in ['/ops/law', '/$path']) {
        await _open(
          tester,
          screen,
          wire: (t) => t
            ..on('GET ops/law/changes', (_) => fx('law_rules_403', 403))
            ..on('GET $path/rules', (_) => fx('law_rules_403', 403)),
        );
        expect(find.text('ما تغيّر في النصوص الرسمية'), findsNothing);
        expect(find.text('القواعد المعتمدة'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('الكيان', () {
    final (path, entity) = _row(
      'ops/law/entities/$_any',
      (d) => (d['waiting'] as List).any((w) => (w as _Map)['seen'] != null),
    );
    final w = (entity['waiting'] as List).first as _Map;

    testWidgets('التحقق يرسل ما قُرئ وبصمته، بعد تأكيد الهوية', (tester) async {
      var asked = false;
      final h = await _open(
        tester,
        '/$path',
        wire: (t) => t
          ..onData('GET $path', entity)
          ..on('POST $path', (r) {
            if (!asked) {
              asked = true;
              return _needsStepUp(r);
            }
            return okData({'said': 'تُحقق من الربط', 'gone': false});
          })
          ..onData('POST auth/step-up', {'granted': true}),
      );
      // الجانبان يُقرآن معاً قبل الحكم.
      expect(has('في صفحة الشركة: '), findsWidgets);
      await tapOn(tester, find.text('تحققت، هما واحد'));
      await tester.enterText(find.byType(TextField).last, 'Secret!1');
      await tapOn(tester, find.text('تأكيد'));
      final sent = h.transport.sent('POST $path');
      expect(sent, hasLength(2));
      expect(sent.last.jsonBody, {
        'do': 'verify',
        'link': w['link'],
        'seen': w['seen'],
      });
      expect(h.transport.sent('GET $path'), hasLength(2));
    });

    testWidgets('من عاد عن تأكيد هويته يُقال له إن شيئاً لم يُنفَّذ', (
      tester,
    ) async {
      final h = await _open(
        tester,
        '/$path',
        wire: (t) => t
          ..onData('GET $path', entity)
          ..on('POST $path', _needsStepUp),
      );
      await tester.ensureVisible(find.text('تحققت، هما واحد'));
      await tester.tap(find.text('تحققت، هما واحد'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إلغاء').last);
      await tester.pump(const Duration(milliseconds: 500));
      expect(has('لم تؤكَّد هويتك'), findsOneWidget);
      expect(h.transport.sent('POST auth/step-up'), isEmpty);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('ما لم يُعرض ما قُرئ منه لا يُتحقق منه', (tester) async {
      await _open(
        tester,
        '/$path',
        wire: (t) => t.onData('GET $path', {
          ...entity,
          'waiting': [
            {...w, 'seen': null, 'why_not': 'كتبتَ منه، فيتحقق غيرك.'},
          ],
        }),
      );
      expect(find.text('تحققت، هما واحد'), findsNothing);
      expect(has('كتبتَ منه، فيتحقق غيرك.'), findsOneWidget);
    });

    testWidgets('ما لم يعد يصله لا يُقرأ ثانية: تُغلق صفحته', (tester) async {
      final h = await _open(
        tester,
        '/$path',
        wire: (t) => t
          ..onData('GET $path', {
            ...entity,
            'may': {'write': false, 'grant': false, 'discard': true},
          })
          ..onData('POST $path', {'said': 'حُذفت', 'gone': true}),
      );
      await tapOn(tester, find.text('احذف المسودة'));
      await tapOn(tester, find.text('حذف').last);
      expect(h.transport.sent('POST $path').single.jsonBody, {'do': 'discard'});
      expect(h.transport.sent('GET $path'), hasLength(1));
      expect(find.text('الهوية'), findsNothing);
    });

    testWidgets('قارئ لا يكتب: لا زر يُرد', (tester) async {
      await _open(
        tester,
        '/$path',
        wire: (t) => t.onData('GET $path', {
          ...entity,
          'may': {'write': false, 'grant': false, 'discard': false},
        }),
      );
      for (final s in [
        'تعديل',
        'أضف إلى الملف',
        'اكتبه',
        'ليس له',
        'من يفتح الملف',
        'احذف المسودة',
      ]) {
        expect(find.text(s), findsNothing, reason: s);
      }
    });

    testWidgets('عرض ضيق ونص كبير، بالعربية والإنجليزية', (tester) async {
      await _open(tester, '/$path', wire: (t) => t.onData('GET $path', entity));
      await squeeze(tester);
      await squeeze(tester, locale: 'en');
    });
  });

  group('نماذج الملف', () {
    testWidgets('كيان مثله مكتوب: يُسأل مرة، ثم يُرسل بما قال', (tester) async {
      const post = 'POST ops/law/entities';
      var n = 0;
      final h = await _open(
        tester,
        '/ops/law/new?company=c1',
        wire: (t) => t.on(
          post,
          (_) => n++ == 0
              ? _refuse('another', 'كيان بالرقم نفسه مكتوب.')
              : okData({'said': 'بدأ الملف', 'id': 'e9'}),
        ),
      );
      await _tapBusy(tester, 'حفظ');
      expect(has('كيان بالرقم نفسه مكتوب.'), findsWidgets);
      await _tapBusy(tester, 'اكتبه على أي حال');
      await tester.pumpAndSettle(const Duration(seconds: 5));
      final sent = h.transport.sent(post);
      expect(sent.first.jsonBody.containsKey('another'), isFalse);
      expect(sent.last.jsonBody, {...sent.first.jsonBody, 'another': '1'});
      // الفارغ يصل فارغاً، فيُمحى به ما كان مكتوباً.
      expect(sent.first.jsonBody['name_en'], '');
    });

    testWidgets('الحقيقة: الخطأ بجانب حقله، وما كُتب يبقى، ثم فعل آخر', (
      tester,
    ) async {
      final (path, fact) = _row(
        'ops/law/entities/$_any/fact',
        (d) =>
            d['do'] == 'correct' &&
            (d['fields'] as List).any(
              (f) => (f as _Map)['key'] == 'percentage',
            ),
      );
      final id = (fact['fact'] as _Map)['id'] as String;
      final h = await _open(
        tester,
        '/$path?fact=$id&do=correct',
        wire: (t) => t
          ..onData('GET $path', fact)
          ..on(
            'POST $path',
            (_) => _refuse('value.percentage', 'يصير مجموع الفئة 110٪.'),
          ),
      );
      final pct = find.byKey(const ValueKey('law-value.percentage'));
      await tester.enterText(pct, '٥٠');
      await tester.enterText(
        find.byKey(const ValueKey('law-reason')),
        'كُتبت خطأً',
      );
      await tapOn(tester, find.text('حفظ'));
      final body = h.transport.sent('POST $path').single.jsonBody;
      expect(body['do'], 'correct');
      expect(body['fact'], id);
      expect((body['value'] as _Map)['percentage'], '50');
      expect(body['reason'], 'كُتبت خطأً');
      expect(has('يصير مجموع الفئة 110٪.'), findsWidgets);
      expect(tester.widget<TextField>(pct).controller!.text, '50');
      h.transport.onData('GET $path', {
        ...fact,
        'do': 'end',
        'writes': false,
        'fields': <Object>[],
      });
      await tapOn(tester, find.text('انتهت'));
      expect(
        h.transport.sent('GET $path').last.url.queryParameters['do'],
        'end',
      );
      expect(pct, findsNothing);
      expect(find.byKey(const ValueKey('law-last_day')), findsOneWidget);
    });

    testWidgets('كلفة بلا مستند، ومثلها مكتوبة: يُسأل عنها', (tester) async {
      final (path, d) = _row(
        'ops/law/cases/$_any',
        (d) => d['may_write'] == true,
      );
      final id = path.split('/').last;
      final h = await _open(
        tester,
        '/ops/law/cases/$id/cost',
        wire: (t) => t
          ..onData('GET $path', d)
          ..on('POST $path/cost', (r) {
            return r.jsonBody.containsKey('apart')
                ? okData({'said': 'كُتبت الكلفة', 'id': id})
                : _refuse('apart', 'كلفة بالمبلغ واليوم نفسيهما مكتوبة.');
          }),
      );
      if (find.text('بلا مستند').evaluate().isNotEmpty) {
        await tapOn(tester, find.text('بلا مستند'));
      }
      await tester.enterText(find.byKey(const ValueKey('law-amount')), '١٢٫٥');
      await _tapBusy(tester, 'حفظ');
      await _tapBusy(tester, 'اكتبه على أي حال');
      await tester.pumpAndSettle(const Duration(seconds: 5));
      final b = h.transport.sent('POST $path/cost').last.jsonBody;
      expect(b['do'], 'add');
      expect(b['amount'], '12.5');
      expect(b['apart'], '1');
      expect(b.containsKey('document'), isFalse);
    });
  });

  group('المحضر', () {
    final (screen, path) = _record('acts');
    final (_, act) = _row(
      'ops/law/acts/$_any',
      (d) => ((d['waits'] as _Map?)?['seen']) != null,
    );
    const approve = 'اعتمد المحضر';

    testWidgets('الاعتماد ببصمة ما قُرئ. وإن لم يُقرأ بعده فلا زر قديم', (
      tester,
    ) async {
      var down = false;
      final h = await _open(
        tester,
        screen,
        wire: (t) => t
          ..on('GET $path', (r) {
            if (down) throw http.ClientException('انقطع', r.url);
            return okData(act);
          })
          ..on('POST $path', (_) {
            down = true;
            return okData({'said': 'اعتُمد المحضر'});
          }),
      );
      await tapOn(tester, find.text(approve));
      expect(h.transport.sent('POST $path').single.jsonBody, {
        'do': 'approve',
        'seen': (act['waits'] as _Map)['seen'],
      });
      expect(find.text(approve), findsNothing);
      expect(has('تعذر تحديث الملف القانوني'), findsOneWidget);
      down = false;
      await tapOn(tester, find.text('إعادة المحاولة'));
      expect(find.text(approve), findsOneWidget);
    });

    testWidgets('ما تغير بعد الطلب لا يُعتمد، ويُرد', (tester) async {
      await _open(
        tester,
        screen,
        wire: (t) => t.onData('GET $path', {
          ...act,
          'waits': {...act['waits'] as _Map, 'stale': true},
        }),
      );
      expect(find.text(approve), findsNothing);
      expect(has('تغيّر المحضر بعد الطلب'), findsOneWidget);
    });

    testWidgets('خادم لا يعرف الملف القانوني، أو قسم محجوب: السجل كما كان', (
      tester,
    ) async {
      for (final (code, status) in [
        ('RESOURCE_NOT_FOUND', 404),
        ('FORBIDDEN', 403),
      ]) {
        await _open(
          tester,
          screen,
          wire: (t) => t.on('GET $path', (_) => apiError(code, status)),
        );
        expect(find.text('اعتماد المحضر'), findsNothing);
        expect(has('تعذر تحديث'), findsNothing);
        expect(find.text('البيانات'), findsWidgets);
        await tester.pumpWidget(const SizedBox());
      }
    });

    final (_, div) = _row(
      'ops/law/acts/$_any',
      (d) => (((d['dividend'] as _Map?)?['payments'] as List?) ?? const []).any(
        (p) => (p as _Map)['may_say_whose'] == true,
      ),
    );
    final pay = ((div['dividend'] as _Map)['payments'] as List).first as _Map;
    _Map withPay(_Map more) => {
      ...div,
      'dividend': {
        ...div['dividend'] as _Map,
        'payments': [
          {...pay, ...more},
        ],
      },
    };

    testWidgets('لمن الدفعة: ليست لأحد منهم، بسببها وبعد تأكيد الهوية', (
      tester,
    ) async {
      var asked = false;
      final h = await _open(
        tester,
        screen,
        wire: (t) => t
          ..onData('GET $path', div)
          ..on('POST $path', (r) {
            if (!asked) {
              asked = true;
              return _needsStepUp(r);
            }
            return okData({'said': 'كُتب لمن هي'});
          })
          ..onData('POST auth/step-up', {'granted': true}),
      );
      await tapOn(tester, find.text('لمن هذه الدفعة'));
      await tapOn(tester, find.text('ليست لأحد منهم'));
      await _why(tester, 'من كشف البنك', 'حفظ');
      await tester.enterText(find.byType(TextField).last, 'Secret!1');
      await tapOn(tester, find.text('تأكيد'));
      expect(h.transport.sent('POST $path').last.jsonBody, {
        'do': 'whose',
        'line': pay['id'],
        'to': 'none',
        'reason': 'من كشف البنك',
      });
    });

    testWidgets('ما لا يُقال فيها لمن هي لا يُسأل، وما تتبع اسماً يُقال', (
      tester,
    ) async {
      await _open(
        tester,
        screen,
        wire: (t) => t.onData(
          'GET $path',
          withPay({'may_say_whose': false, 'by_name_only': true}),
        ),
      );
      expect(find.text('لمن هذه الدفعة'), findsNothing);
      expect(has('تتبعه باسمه فقط'), findsOneWidget);
    });
  });

  testWidgets('الرد على مراسلة يبدأ بما أرسله الخادم', (tester) async {
    final (screen, path) = _record('letters');
    final (_, d) = _row('ops/law/letters/$_any', (d) => d['reply'] != null);
    final h = await _open(
      tester,
      screen,
      wire: (t) => t
        ..onData('GET $path', d)
        ..onData('POST letters', {'id': 'new', 'title': 'رد'}),
    );
    await tapOn(tester, find.text('اكتب الرد'));
    final reply = d['reply'] as _Map;
    expect(find.text(reply['title'] as String), findsOneWidget);
    await tapOn(tester, find.text('حفظ'));
    final b = h.transport.sent('POST letters').single.jsonBody;
    for (final e in reply.entries) {
      if (e.value != null) expect(b[e.key], e.value, reason: e.key);
    }
  });

  group('السرية المهنية', () {
    final (paper, d) = _row('ops/law/papers/attachment/$_any');
    final att = paper.split('/').last;
    final files = {
      'files': [
        {
          'id': att,
          'original_name': 'رأي المحامي.pdf',
          'size': 10,
          'mime': 'application/pdf',
          'can': {'download': true, 'delete': false},
        },
      ],
    };
    Future<TestHarness> open(WidgetTester tester, ScriptHandler answer) async {
      final h = await _open(
        tester,
        _record('acts').$1,
        wire: (t) => t
          ..onData('GET attachments', files)
          ..on('GET $paper', answer),
      );
      await tapOn(tester, find.text('المرفقات').first);
      expect(find.text('رأي المحامي.pdf'), findsOneWidget);
      return h;
    }

    testWidgets('بابها لحامل إذنها وحده', (tester) async {
      await open(tester, (_) => apiError('FORBIDDEN', 403));
      expect(find.byTooltip('السرية المهنية'), findsNothing);
    });

    testWidgets('القائمة تقولها لكل ملف: لا يُسأل عن أولها، ولا تهبط القرص', (
      tester,
    ) async {
      Map<String, Object?> file(String id, bool privileged, bool may) => {
        'id': id,
        'original_name': '$id.pdf',
        'privileged': privileged,
        'can': {'download': true, 'delete': false, 'privilege': may},
      };
      final h = await _open(
        tester,
        _record('acts').$1,
        wire: (t) => t
          ..onData('GET attachments', {
            'files': [
              file('plain', false, false),
              file('free', false, true),
              file('held', true, true),
              file('kept', true, false),
            ],
          })
          ..on('GET $paper', (_) => okData(d)),
      );
      List<String> disk() =>
          [for (final f in h.tempDir.listSync(recursive: true)) f.path]..sort();
      final before = disk();
      await tapOn(tester, find.text('المرفقات').first);
      Finder on(String id, Finder what) => find.descendant(
        of: find
            .ancestor(
              of: find.textContaining('$id.pdf'),
              matching: find.byType(Panel),
            )
            .first,
        matching: what,
      );
      for (final (id, door, held) in [
        ('plain', false, false),
        ('free', true, false),
        ('held', true, true),
        ('kept', true, true),
      ]) {
        final n = door ? findsOneWidget : findsNothing;
        expect(on(id, find.byTooltip('السرية المهنية')), n, reason: id);
        final p = held ? findsOneWidget : findsNothing;
        expect(on(id, find.text('سرية مهنياً')), p, reason: id);
      }
      expect(
        h.transport.requests.where((r) => r.key.contains('law/papers')),
        isEmpty,
      );
      expect(disk(), before);
    });

    testWidgets('حاملها يضعها بسبب، ومن غير قضية', (tester) async {
      final h = await open(
        tester,
        (_) => okData({
          ...d,
          'privileged': false,
          'note': null,
          'module': 'acts',
          'may': {'mark': true, 'lift': false},
          'cases': [
            {'id': 'k1', 'title': 'نزاع'},
          ],
        }),
      );
      h.transport.onData('POST $paper', {'said': 'صارت سرية'});
      await tapOn(tester, find.byTooltip('السرية المهنية'));
      await tapOn(
        tester,
        find.widgetWithText(FilledButton, 'ضع السرية المهنية'),
      );
      await tapOn(tester, find.text('ليست عن قضية'));
      await _why(tester, 'مشورة المحامي', 'ضع السرية المهنية');
      final b = h.transport.sent('POST $paper').single.jsonBody;
      expect(b['do'], 'mark');
      expect(b['reason'], 'مشورة المحامي');
      expect(b['case'] ?? '', '');
    });
  });

  group('المالية', () {
    testWidgets('تقرير الهامش يقول ما نقص بنصه، لا ككائن', (tester) async {
      await _open(tester, '/ops/reports/run/order_margin');
      expect(has('ناقصةُ التكلفة'), findsWidgets);
      expect(has('cost_missing'), findsNothing);
    });

    testWidgets('قائمة جديدة باسمها من الخادم', (tester) async {
      await _open(tester, '/ops/books/statement/recorded_tax');
      expect(
        find.descendant(
          of: find.byType(AppBar).last,
          matching: has('الضريبة المسجَّلة'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('طلب الإقفال بيومه وشركته', (tester) async {
      final (_, d) = _row('ops/closing', (d) => d['suggest'] != null);
      final h = await _open(
        tester,
        '/ops/closing',
        wire: (t) => t
          ..onData('GET ops/closing', d)
          ..onData('POST ops/closing', {'said': 'أُرسل'}),
      );
      await tapOn(tester, find.text('اطلب الإقفال'));
      await tapOn(
        tester,
        find
            .descendant(
              of: find.byType(DatePickerDialog),
              matching: find.byType(TextButton),
            )
            .last,
      );
      final sheet = find.widgetWithText(FilledButton, 'اطلب الإقفال');
      await tapOn(tester, sheet.last);
      final b = h.transport.sent('POST ops/closing').single.jsonBody;
      expect(b['do'], 'ask');
      expect(b['company'], d['company']);
      expect(b['through'], d['suggest']);
    });

    testWidgets('قرار الملاحظة ببصمة ما قُرئ منها', (tester) async {
      final (path, d) = _row(
        'ops/books/audit/$_any',
        (d) => (d['finding'] as _Map)['seen'] != null,
      );
      final h = await _open(
        tester,
        '/$path',
        wire: (t) => t
          ..onData('GET $path', d)
          ..onData('POST $path/decision', {'ok': true}),
      );
      await tapOn(tester, find.text('السجلُّ صحيح'));
      final confirm = find.byType(AlertDialog);
      if (confirm.evaluate().isNotEmpty) {
        await tapOn(
          tester,
          find
              .descendant(of: confirm, matching: find.byType(FilledButton))
              .last,
        );
      }
      final b = h.transport.sent('POST $path/decision').single.jsonBody;
      expect(b['decision'], 'fine');
      expect(b['seen'], (d['finding'] as _Map)['seen']);
    });
  });

  group('ما يُمنح وما يُحفظ', () {
    const centers = [
      'الملف القانوني',
      'المصادر ومطابقتها',
      'تدقيق الدفاتر',
      'تصنيف الحسابات',
      'إقفال الفترات',
      'أسعار الصرف',
      'ما تغيّر',
    ];

    testWidgets('خادم لا يذكر المفاتيح الجديدة: لا مدخل ولا طلب', (
      tester,
    ) async {
      final h = await _open(tester, '/account', server: old2639);
      goBack(tester);
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('المجالات').last);
      expect(find.text('مراكز التشغيل'), findsOneWidget);
      for (final c in centers) {
        expect(find.text(c), findsNothing, reason: c);
      }
      expect(
        h.transport.requests.where(
          (r) => RegExp(
            'ops/(law|sources|changes|closing|exchange|books/(audit|kinds))',
          ).hasMatch(r.key),
        ),
        isEmpty,
      );
    });

    testWidgets('كل مفتاح منحه الخادم له مدخل', (tester) async {
      final overview = _row('ops/overview').$2;
      await _open(
        tester,
        '/account',
        wire: (t) => t.onData('GET ops/overview', {
          ...overview,
          'access': {
            ...overview['access'] as _Map,
            for (final k in [
              'law',
              'sources',
              'books_audit',
              'books_kinds',
              'closing',
              'exchange_rates',
              'changes',
            ])
              k: true,
          },
        }),
      );
      goBack(tester);
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('المجالات').last);
      for (final c in centers) {
        expect(find.text(c), findsWidgets, reason: c);
      }
    });

    testWidgets('لا شيء من الملف القانوني ولا المالية يهبط القرص', (
      tester,
    ) async {
      final h = await _open(tester, '/account');
      List<String> disk() => [
        for (final f in Directory(h.tempDir.path).listSync(recursive: true))
          if (f is File) '${f.path.split('/').last} ${f.lengthSync()}',
      ]..sort();
      Future<void> settle() => tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await settle();
      final before = disk();
      for (final s in new2652) {
        if (s.status != 200 || !s.path.startsWith('ops/')) continue;
        if (RegExp('/(acts|cases|letters)/').hasMatch(s.path)) continue;
        final at = screenOf(s.path, s.query);
        if (at == null || at == '/domains') continue;
        await tester.pumpAndSettle();
        GoRouter.of(tester.element(find.byType(Scaffold).last)).push(at);
        await tester.pumpAndSettle();
        goBack(tester);
        await tester.pumpAndSettle();
      }
      await settle();
      expect(disk(), before);
    });
  });

  test('روابط الخادم إلى شاشاتها', () {
    String? at(String name, [Map<String, String> p = const {}]) =>
        screenPath({'name': name, 'params': p});
    expect(at('law_entity', {'id': 'e1'}), '/ops/law/entities/e1');
    expect(at('sources', {'company': 'c'}), '/ops/sources?company=c');
    expect(at('changes', {'company': 'c'}), '/ops/changes?company=c');
    expect(
      at('change', {'company': 'c', 'what': 'margin', 'of': 'x'}),
      '/ops/changes/one?company=c&what=margin&of=x',
    );
    expect(at('sales_evidence'), '/ops/sales/evidence');
    for (final k in ['recorded_tax', 'expense_kinds', 'income_kinds']) {
      expect(
        at('books', {'view': 'statement/$k', 'company': 'c'}),
        '/ops/books/statement/$k?company=c',
      );
    }
  });
}
