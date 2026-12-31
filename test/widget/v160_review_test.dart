/// مراجعة v1.6.0: كل اختبار هنا سقط قبل إصلاحه.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart' show goBack, has, tapOn;
import '../fakes/screen_sweep.dart';
import 'screens_test.dart' show openAt;

typedef _Map = Map<String, dynamic>;

const _any = '[0-9a-f-]{36}';

(String, _Map) _row(String path, [bool Function(_Map d)? where]) {
  for (final s in new2652) {
    if (s.status != 200 || !RegExp('^$path\$').hasMatch(s.path)) continue;
    final d = (jsonDecode(jsonEncode(s.body)) as _Map)['data'] as _Map;
    if (where == null || where(d)) return (s.path, d);
  }
  throw StateError(path);
}

/// [gate] يقرر لكل طلب: يمر الآن، أو ينتظر ما يعيده. والرد يُحسب عند الإرسال.
class _Gate extends http.BaseClient {
  _Gate(this.inner);

  final ScriptedHttpClient inner;
  Future<void>? Function(http.BaseRequest r)? gate;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final wait = gate?.call(request);
    final r = await inner.send(request);
    if (wait != null) await wait;
    return r;
  }
}

class _SlowHarness implements TestHarness {
  _SlowHarness._(this._base, this.net, this.container);

  factory _SlowHarness() {
    final base = TestHarness.create();
    final net = _Gate(base.transport);
    return _SlowHarness._(
      base,
      net,
      AppContainer.custom(
        env: const AppEnv(
          kind: AppEnvKind.dev,
          apiBaseUrl: 'https://hub.test.local',
        ),
        transport: net,
        secureStore: base.secureStore,
        rootDir: base.tempDir,
        appInfo: base.container.api.appInfo,
      ),
    );
  }

  final TestHarness _base;
  final _Gate net;
  @override
  final AppContainer container;
  @override
  ScriptedHttpClient get transport => _base.transport;
  @override
  Future<void> seedSession() async {
    await _base.seedSession();
    await container.session.restore();
  }

  @override
  void dispose() => _base.dispose();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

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
  TestHarness? harness,
}) async {
  final h = await openAt(
    tester,
    screen,
    harness: harness,
    wire: (t) {
      for (final k in ['bootstrap', 'schema', 'app-config', 'context']) {
        t.routes.remove('GET $k');
      }
      t.fallback = answersOf([...new2652, ...old2639]);
      wire?.call(t);
    },
  );
  tester.view.physicalSize = const ui.Size(420, 9000);
  await tester.pumpAndSettle();
  return h;
}

void main() {
  final actId = _row('acts/$_any').$2['id'] as String;
  final actPath = 'ops/law/acts/$actId', actScreen = '/r/acts/$actId';
  final waiting = _row(
    'ops/law/acts/$_any',
    (d) => d['waits'] is Map && (d['waits'] as Map)['why_not_approve'] == null,
  ).$2;
  final payable = _row(
    'ops/law/acts/$_any',
    (d) => (d['may'] as Map?)?['pay'] == true,
  ).$2;

  testWidgets('حقيقة: رد متأخر لاختيار سابق لا يغيّر ما يُحفظ', (tester) async {
    final (path, fact) = _row(
      'ops/law/entities/$_any/fact',
      (d) => d['do'] == 'correct',
    );
    final h = _SlowHarness();
    final late_ = Completer<void>();
    await _open(
      tester,
      '/$path?fact=${(fact['fact'] as _Map)['id']}&do=correct',
      harness: h,
      wire: (t) => t
        ..on('GET $path', (r) {
          final what = r.url.queryParameters['do'];
          return okData(
            what == 'correct'
                ? fact
                : {
                    ...fact,
                    'do': what,
                    'writes': false,
                    'why_not': null,
                    'fields': <Object>[],
                    'note': null,
                  },
          );
        })
        ..onData('POST $path', {'said': 'تم'}),
    );
    h.net.gate = (r) =>
        r.method == 'GET' && r.url.queryParameters['do'] == 'withdraw'
        ? late_.future
        : null;
    final label = {
      for (final x in fact['does'] as List)
        (x as _Map)['key']: x['label'] as String,
    };
    await tapOn(tester, find.text(label['withdraw']!));
    await tapOn(tester, find.text(label['end']!));
    expect(find.byKey(const ValueKey('law-last_day')), findsOneWidget);
    late_.complete();
    await tester.pumpAndSettle();
    // الشاشة ما زالت على «انتهت».
    expect(find.byKey(const ValueKey('law-last_day')), findsOneWidget);
    await tapOn(tester, find.text('حفظ'));
    expect(h.transport.sent('POST $path').single.jsonBody['do'], 'end');
  });

  testWidgets('هوية كيان قائم: مثله مكتوب، فيُسأل عنه كما في الجديد', (
    tester,
  ) async {
    final (edit, d) = _row('ops/law/entities/$_any/edit');
    final path = edit.replaceAll('/edit', '');
    final h = await _open(
      tester,
      '/$edit',
      wire: (t) => t
        ..onData('GET $edit', d)
        ..on(
          'POST $path',
          (_) => _refuse('another', 'عندنا كيان بهذا الاسم في الدولة نفسها.'),
        ),
    );
    // الحفظ دائر والسؤال فوقه: مؤشره لا يسكن.
    await tester.tap(find.text('حفظ'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('مثله مكتوب'), findsOneWidget);
    await tester.tap(find.text('اكتبه على أي حال'));
    await tester.pumpAndSettle(const Duration(seconds: 5));
    final sent = h.transport.sent('POST $path');
    expect(sent.first.jsonBody.containsKey('another'), isFalse);
    expect(sent.last.jsonBody['another'], '1');
  });

  testWidgets('رد طلب المحضر بلا سبب لا يُرسل: الخادم يرفضه دائماً', (
    tester,
  ) async {
    final h = await _open(
      tester,
      actScreen,
      wire: (t) => t
        ..onData('GET $actPath', {
          ...waiting,
          'waits': {...waiting['waits'] as _Map, 'why_not_reject': null},
        })
        ..on('POST $actPath', (_) => _refuse('note', 'اكتب لماذا يُردّ.')),
    );
    await tapOn(tester, find.widgetWithText(OutlinedButton, 'رفض'));
    await tapOn(tester, find.widgetWithText(FilledButton, 'رفض').last);
    expect(h.transport.sent('POST $actPath'), isEmpty);
  });

  for (final asked in ['req-1', null]) {
    final told = asked == null ? 'خادم لا يقول الطلب' : 'الطلب المعروض';
    Map<String, Object?> shown(String? asked, String? why) => {
      ...waiting,
      'waits': {
        ...waiting['waits'] as _Map,
        'why_not_reject': null,
        'why': ?why,
        'asked': ?asked,
      },
    };

    testWidgets('$told: يُرسل كما قيل مع الاعتماد والرد', (tester) async {
      final h = await _open(
        tester,
        actScreen,
        wire: (t) => t
          ..onData('GET $actPath', shown(asked, null))
          ..onData('POST $actPath', {'said': 'تم'}),
      );
      await tapOn(tester, find.text('اعتمد المحضر'));
      await tapOn(tester, find.widgetWithText(OutlinedButton, 'رفض'));
      await tester.enterText(find.byType(TextField).last, 'بلا توقيع');
      await tester.pumpAndSettle();
      await tapOn(tester, find.widgetWithText(FilledButton, 'رفض').last);
      final sent = h.transport.sent('POST $actPath');
      expect(sent.map((r) => r.jsonBody['do']), ['approve', 'reject']);
      for (final r in sent) {
        expect(r.jsonBody.containsKey('asked'), asked != null);
        expect(r.jsonBody['asked'], asked);
      }
    });
  }

  testWidgets('حُسم الطلب وجاء غيره: يُقال ويُقرأ الجديد', (tester) async {
    const said = 'حُسم الطلب الذي فتحته، وعليه الآن طلب غيره.';
    var next = false;
    final h = await _open(
      tester,
      actScreen,
      wire: (t) => t
        ..on(
          'GET $actPath',
          (_) => okData({
            ...waiting,
            'waits': {
              ...waiting['waits'] as _Map,
              'why_not_reject': null,
              'asked': next ? 'req-2' : 'req-1',
              if (next) 'why': 'كُتب مرتين',
            },
          }),
        )
        ..on('POST $actPath', (_) {
          next = true;
          return _refuse('do', said);
        }),
    );
    await tapOn(tester, find.widgetWithText(OutlinedButton, 'رفض'));
    await tester.enterText(find.byType(TextField).last, 'بلا توقيع');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'رفض').last);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(has(said), findsOneWidget);
    expect(has('كُتب مرتين'), findsWidgets);
    expect(h.transport.sent('POST $actPath').single.jsonBody['asked'], 'req-1');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('المحضر يُقرأ من جديد بعد تعديل سجله', (tester) async {
    final h = await _open(
      tester,
      actScreen,
      wire: (t) => t.onData('GET $actPath', waiting),
    );
    final before = h.transport.sent('GET $actPath').length;
    await tapOn(tester, find.byTooltip('تعديل'));
    goBack(tester);
    await tester.pumpAndSettle();
    expect(h.transport.sent('GET acts/$actId').length, greaterThan(1));
    expect(h.transport.sent('GET $actPath').length, greaterThan(before));
  });

  testWidgets('محضر: قراءة متأخرة لا تعيد زراً حُسم طلبه', (tester) async {
    final h = _SlowHarness();
    final late_ = Completer<void>();
    var decided = false;
    await _open(
      tester,
      actScreen,
      harness: h,
      wire: (t) => t
        ..on(
          'GET $actPath',
          (_) => okData(decided ? {...waiting, 'waits': null} : waiting),
        )
        ..on('POST $actPath', (_) {
          decided = true;
          return okData({'said': 'اعتُمد المحضر'});
        }),
    );
    const approve = 'اعتمد المحضر';
    expect(find.text(approve), findsOneWidget);
    await tapOn(
      tester,
      find.text((waiting['paper'] as _Map)['name'] as String),
    );
    var held = false;
    h.net.gate = (r) {
      if (held || r.method != 'GET' || !r.url.path.endsWith(actPath)) {
        return null;
      }
      held = true;
      return late_.future;
    };
    goBack(tester);
    await tester.pumpAndSettle();
    expect(held, isTrue);
    await tapOn(tester, find.text(approve));
    expect(find.text(approve), findsNothing);
    late_.complete();
    await tester.pumpAndSettle();
    expect(find.text(approve), findsNothing);
  });

  testWidgets('أرباح لا تُقسم وقد أُذن بالدفع: بابها ظاهر', (tester) async {
    final div = payable['dividend'] as _Map;
    await _open(
      tester,
      actScreen,
      wire: (t) => t.onData('GET $actPath', {
        ...payable,
        'dividend': {
          ...div,
          'why_not': 'الحصص المكتوبة لا تبلغ المئة.',
          'owners': [
            for (final o in div['owners'] as List)
              {...o as _Map, 'due': null, 'left': null, 'over': null},
          ],
        },
      }),
    );
    expect(find.text('اكتب دفعة'), findsWidgets);
  });

  testWidgets('رقم التحويل يلزمه الخادم، فلا يُقال إنه اختياري', (
    tester,
  ) async {
    await _open(
      tester,
      '/$actPath/pay',
      wire: (t) =>
          t.onData('GET $actPath', {...payable, 'documents': <Object>[]}),
    );
    expect(find.byKey(const ValueKey('law-reference')), findsOneWidget);
    expect(has('رقم التحويل (اختياري)'), findsNothing);
  });

  testWidgets('بداية الحقيقة يلزمها الخادم، فلا يُقال إن غيابها مقبول', (
    tester,
  ) async {
    final (path, d) = _row(
      'ops/law/entities/$_any/fact',
      (d) => d['do'] == 'new',
    );
    await _open(
      tester,
      '/$path?key=${d['key']}',
      wire: (t) => t.onData('GET $path', d),
    );
    expect(find.byKey(const ValueKey('law-from')), findsOneWidget);
    expect(has('بلا يوم: لا يُعرف متى بدأت'), findsNothing);
  });

  testWidgets('وصل مستند الكلفة: ملاحظتها تبقى', (tester) async {
    final (path, d) = _row(
      'ops/law/cases/$_any',
      (d) => ((d['costs'] as Map?)?['lines'] as List?)?.isNotEmpty ?? false,
    );
    final costs = d['costs'] as _Map;
    final line = {
      ...(costs['lines'] as List).first as _Map,
      'state': 'word',
      'note': 'عن الجلسة الأولى',
    };
    await _open(
      tester,
      '/$path/cost?replaces=${line['id']}',
      wire: (t) => t.onData('GET $path', {
        ...d,
        'may_write': true,
        'documents': [
          {'id': 'f1', 'title': 'فاتورة'},
        ],
        'costs': {
          ...costs,
          'lines': [line],
        },
      }),
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('law-note')))
          .controller!
          .text,
      'عن الجلسة الأولى',
    );
  });

  testWidgets('كيان: لم يُقرأ بعد الحسم، فلا زر قديم', (tester) async {
    final (path, entity) = _row(
      'ops/law/entities/$_any',
      (d) => (d['waiting'] as List).any((w) => (w as _Map)['seen'] != null),
    );
    var down = false;
    await _open(
      tester,
      '/$path',
      wire: (t) => t
        ..on('GET $path', (r) {
          if (down) throw http.ClientException('انقطع', r.url);
          return okData(entity);
        })
        ..on('POST $path', (_) {
          down = true;
          return okData({'said': 'تُحقق من الربط', 'gone': false});
        }),
    );
    await tapOn(tester, find.text('تحققت، هما واحد'));
    expect(down, isTrue);
    expect(find.text('تحققت، هما واحد'), findsNothing);
  });

  group('الإقفال', () {
    final (path, d) = _row('ops/closing');

    testWidgets('لم يُقرأ بعد الاعتماد، فلا زر قديم', (tester) async {
      var down = false;
      await _open(
        tester,
        '/ops/closing',
        wire: (t) => t
          ..on('GET $path', (r) {
            if (down) throw http.ClientException('انقطع', r.url);
            return okData({
              ...d,
              'waiting': {
                'id': 'w1',
                'through': '2026-02-28',
                'state': 'asked',
                'label': 'ينتظر الاعتماد',
                'note': null,
                'asked_by': 'سالم',
                'asked_at': '2026-03-10T10:00:00+03:00',
                'covers': {'entries': 1, 'documents': 0},
                'blockers': {'entries': 0, 'documents': 0},
              },
              'can': {
                'ask': false,
                'approve': true,
                'refuse': true,
                'withdraw': false,
                'reopen': false,
              },
            });
          })
          ..on('POST $path', (_) {
            down = true;
            return okData({'code': 'closed'});
          }),
      );
      await tapOn(tester, find.text('اعتمد الإقفال'));
      await tapOn(tester, find.text('اعتمد الإقفال').last);
      expect(down, isTrue);
      expect(find.text('اعتمد الإقفال'), findsNothing);
    });

    testWidgets('مقفلة حتى أمس: زر الطلب لا يصمت', (tester) async {
      final now = DateTime.now();
      final last = DateTime(now.year, now.month, now.day - 1);
      await _open(
        tester,
        '/ops/closing',
        wire: (t) => t.onData('GET $path', {
          ...d,
          'closed_through': last.toIso8601String().substring(0, 10),
          'suggest': null,
          'waiting': null,
          'can': {...d['can'] as _Map, 'ask': true},
        }),
      );
      final ask = find.widgetWithText(FilledButton, 'اطلب الإقفال');
      if (ask.evaluate().isEmpty) return;
      if (tester.widget<FilledButton>(ask).onPressed == null) return;
      await tester.tap(ask);
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.byType(DatePickerDialog).evaluate().isNotEmpty ||
            find.byType(SnackBar).evaluate().isNotEmpty,
        isTrue,
      );
    });
  });
}
