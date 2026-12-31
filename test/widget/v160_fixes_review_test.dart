/// مراجعة مستقلة لإصلاحات v1.6.0: كل اختبار هنا سقط قبل إصلاحه.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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

/// إطارات بلا انتظار السكون: مؤشر دائر لا يسكن.
Future<void> _beat(WidgetTester tester, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

bool _live(WidgetTester tester, Finder button) => tester
    .widgetList<ButtonStyleButton>(button)
    .any((b) => b.onPressed != null);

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
  final (entityPath, entity) = _row(
    'ops/law/entities/$_any',
    (d) =>
        (d['may'] as Map)['grant'] == true && (d['facts'] as List).isNotEmpty,
  );
  final (closingPath, closing) = _row('ops/closing');
  final asked = {
    ...closing,
    'company': 'a',
    'companies': [
      {'key': 'a', 'label': 'شركة ألف'},
      {'key': 'b', 'label': 'شركة باء'},
    ],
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
  };

  group('زر حُسم طلبه', () {
    testWidgets('الإقفال: شركة تُختار والقراءة بعد الاعتماد دائرة', (
      tester,
    ) async {
      final h = _SlowHarness();
      final a = Completer<void>(), b = Completer<void>();
      var done = false;
      await _open(
        tester,
        '/ops/closing',
        harness: h,
        wire: (t) => t
          ..on('GET $closingPath', (r) {
            if (r.url.queryParameters['company'] == 'b') {
              return okData({...asked, 'company': 'b', 'waiting': null});
            }
            return okData(done ? {...asked, 'waiting': null} : asked);
          })
          ..on('POST $closingPath', (_) {
            done = true;
            return okData({'state': 'closed'});
          }),
      );
      h.net.gate = (r) => r.method != 'GET' || !r.url.path.endsWith('closing')
          ? null
          : r.url.queryParameters['company'] == 'b'
          ? b.future
          : a.future;
      await tapOn(tester, find.text('اعتمد الإقفال'));
      await tester.tap(find.text('اعتمد الإقفال').last);
      await _beat(tester);
      expect(done, isTrue);
      final button = find.widgetWithText(FilledButton, 'اعتمد الإقفال');
      expect(_live(tester, button), isFalse); // القراءة دائرة: مقفل كما ينبغي
      await tester.tap(find.text('شركة ألف'));
      await _beat(tester);
      await tester.tap(find.text('شركة باء').last);
      await _beat(tester);
      a.complete();
      await _beat(tester);
      final stale = _live(tester, button);
      b.complete();
      await tester.pumpAndSettle();
      expect(stale, isFalse, reason: 'اعتُمد، وزره حي على ما قُرئ قبله');
    });

    testWidgets('المحضر: سجله يصل والقراءة بعد الاعتماد دائرة', (tester) async {
      final h = _SlowHarness();
      final record = Completer<void>(), first = Completer<void>();
      final second = Completer<void>();
      var decided = false, reads = 0;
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
      final button = find.widgetWithText(FilledButton, 'اعتمد المحضر');
      await tapOn(tester, find.byTooltip('تعديل'));
      h.net.gate = (r) {
        if (r.method != 'GET') return null;
        if (r.url.path.endsWith('/v1/acts/$actId')) return record.future;
        if (!r.url.path.endsWith(actPath)) return null;
        return ++reads == 1 ? first.future : second.future;
      };
      goBack(tester);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await _beat(tester);
      expect(decided, isTrue);
      record.complete(); // السجل يصل، وملفه يُقرأ معه من جديد
      await _beat(tester);
      expect(reads, greaterThan(0));
      first.complete();
      await _beat(tester);
      final stale = _live(tester, button);
      second.complete();
      await tester.pumpAndSettle();
      expect(stale, isFalse, reason: 'اعتُمد، وزره حي على ما قُرئ قبله');
    });

    testWidgets('المحضر: عُدّل سجله ولم يُقرأ بعده، فلا قرار على ما كان', (
      tester,
    ) async {
      var down = false;
      await _open(
        tester,
        actScreen,
        wire: (t) {
          final record = _row('acts/$_any').$2;
          t
            ..onData('GET $actPath', waiting)
            ..on('GET acts/$actId', (r) {
              if (down) throw http.ClientException('انقطع', r.url);
              return okData(record);
            });
        },
      );
      await tapOn(tester, find.byTooltip('تعديل'));
      down = true;
      // عاد بلا حفظ: لم يتغير شيء، فالمعروض باق ويُقال إنه لم يُقرأ.
      goBack(tester);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(has('تعذر الاتصال'), findsOneWidget);
      final button = find.widgetWithText(FilledButton, 'اعتمد المحضر');
      expect(_live(tester, button), isTrue);
      await tapOn(tester, find.byTooltip('تعديل'));
      GoRouter.of(tester.element(find.byType(Scaffold).last)).pop(true);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(_live(tester, button), isFalse);
    });

    testWidgets('عاد بلا حفظ وقد تغير المحضر: القرار يُرد ويُقال ويُقرأ', (
      tester,
    ) async {
      var down = false, reads = 0;
      final h = await _open(
        tester,
        actScreen,
        wire: (t) {
          final record = _row('acts/$_any').$2;
          t
            ..on('GET $actPath', (r) {
              if (down) throw http.ClientException('انقطع', r.url);
              reads++;
              return okData(waiting);
            })
            ..on('GET acts/$actId', (r) {
              if (down) throw http.ClientException('انقطع', r.url);
              return okData(record);
            })
            ..on(
              'POST $actPath',
              (_) => apiError('CONFLICT', 409, message: 'تغير المحضر بعدك.'),
            );
        },
      );
      await tapOn(tester, find.byTooltip('تعديل'));
      down = true;
      goBack(tester);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      down = false;
      final before = reads;
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'اعتمد المحضر'),
      );
      await _beat(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'اعتمد المحضر'));
      await _beat(tester);
      expect(h.transport.sent('POST $actPath'), hasLength(1));
      expect(has('تغير المحضر بعدك.'), findsOneWidget);
      expect(reads, greaterThan(before));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('عاد عن تأكيد هويته: لم يقع شيء، فلا تُستبدل الشاشة بخطأ', (
      tester,
    ) async {
      var down = false;
      await _open(
        tester,
        '/ops/closing',
        wire: (t) => t
          ..on('GET $closingPath', (r) {
            if (down) throw http.ClientException('انقطع', r.url);
            return okData(asked);
          })
          ..on('POST $closingPath', (_) {
            down = true;
            return apiError(
              'STEP_UP_REQUIRED',
              403,
              details: {
                'purpose': 'action:entries:closing',
                'method': 'password',
              },
            );
          }),
      );
      await tapOn(tester, find.text('اعتمد الإقفال'));
      await tester.tap(find.text('اعتمد الإقفال').last);
      await _beat(tester);
      expect(find.text('تأكيد الهوية'), findsOneWidget);
      await tester.tap(find.text('إلغاء').last);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(has('سالم'), findsWidgets);
    });
  });

  group('وصول سُحب', () {
    final (_, access) = _row('ops/law/entities/$_any/access', (d) {
      return (d['grants'] as List).any(
        (g) => (g as _Map)['state'] == 'standing',
      );
    });
    final fact =
        (((entity['facts'] as List).first as _Map)['items'] as List).first
            as _Map;

    testWidgets('سحب وصوله هو: لا يبقى ملف الكيان معروضاً', (tester) async {
      var gone = false;
      await _open(
        tester,
        '/$entityPath',
        wire: (t) => t
          ..on(
            'GET $entityPath',
            (_) => gone ? apiError('RESOURCE_NOT_FOUND', 404) : okData(entity),
          )
          ..onData('GET $entityPath/access', access)
          ..on('POST $entityPath', (_) {
            gone = true;
            return okData({'said': 'سُحب الوصول.', 'gone': true});
          }),
      );
      expect(has(fact['text'] as String), findsWidgets);
      await tapOn(tester, find.text('من يفتح الملف'));
      await tapOn(tester, find.text('اسحب الوصول').first);
      await tester.enterText(find.byType(TextField).last, 'انتهى التدقيق');
      await tester.pumpAndSettle();
      await tapOn(tester, find.widgetWithText(FilledButton, 'اسحب الوصول'));
      expect(gone, isTrue);
      expect(has(fact['text'] as String), findsNothing);
    });

    testWidgets('حُذفت المسودة وصفحة فوقها: لا تُغلق غيرها وتبقى هي', (
      tester,
    ) async {
      final h = _SlowHarness();
      final late_ = Completer<void>();
      var gone = false;
      await _open(
        tester,
        '/$entityPath',
        harness: h,
        wire: (t) => t
          ..on(
            'GET $entityPath',
            (_) => gone
                ? apiError('RESOURCE_NOT_FOUND', 404)
                : okData({
                    ...entity,
                    'may': {...entity['may'] as _Map, 'discard': true},
                  }),
          )
          ..onData('GET $entityPath/log', {'items': <Object>[]})
          ..on('POST $entityPath', (_) {
            gone = true;
            return okData({'said': 'حُذفت المسودة', 'gone': true});
          }),
      );
      h.net.gate = (r) => r.method == 'POST' ? late_.future : null;
      await tapOn(tester, find.text('احذف المسودة'));
      await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
      await _beat(tester);
      await tester.tap(find.text('سجل الملف'));
      await _beat(tester);
      late_.complete();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(gone, isTrue);
      expect(find.text('احذف المسودة'), findsNothing);
      expect(has(fact['text'] as String), findsNothing);
    });
  });

  group('نموذج والحفظ دائر', () {
    Future<_SlowHarness> pay(WidgetTester tester, Completer<void> late_) async {
      final h = _SlowHarness();
      final owner =
          (((payable['dividend'] as _Map)['owners'] as List).first as _Map);
      await _open(
        tester,
        actScreen,
        harness: h,
        wire: (t) => t
          ..onData('GET $actPath', {...payable, 'documents': <Object>[]})
          ..onData('POST $actPath', {'said': 'كُتبت الدفعة', 'id': actId}),
      );
      await tapOn(tester, find.text('اكتب دفعة').first);
      expect(has(owner['name'] as String), findsWidgets);
      await tester.enterText(find.byKey(const ValueKey('law-amount')), '100');
      await tester.enterText(find.byKey(const ValueKey('law-reference')), 'T1');
      await tester.pumpAndSettle();
      h.net.gate = (r) => r.method == 'POST' ? late_.future : null;
      await tester.tap(find.widgetWithText(FilledButton, 'اكتب دفعة'));
      await tester.pump();
      return h;
    }

    testWidgets('حُفظت الدفعة وقائمة مفتوحة: النموذج يُغلق لا القائمة وحدها', (
      tester,
    ) async {
      final late_ = Completer<void>();
      final h = await pay(tester, late_);
      await tester.tap(find.byKey(const ValueKey('law-owner')));
      await _beat(tester);
      late_.complete();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(h.transport.sent('POST $actPath'), hasLength(1));
      expect(
        find.byKey(const ValueKey('law-amount')),
        findsNothing,
        reason: 'كُتبت، والنموذج باقٍ وحفظه حي ومالكه «$actId»',
      );
    });

    testWidgets('حُفظت الدفعة والسؤال عن تركها مفتوح', (tester) async {
      final late_ = Completer<void>();
      await pay(tester, late_);
      await tester.binding.handlePopRoute();
      await _beat(tester);
      expect(find.text('الحفظ جارٍ'), findsOneWidget);
      late_.complete();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await tester.tap(find.text('انتظار النتيجة'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('law-amount')), findsNothing);
    });

    testWidgets('«اكتبه على أي حال» عن 100 لا يكتب 1000', (tester) async {
      final (path, d) = _row(
        'ops/law/cases/$_any',
        (d) => d['costs'] is Map && d['may_write'] == true,
      );
      final h = _SlowHarness();
      final late_ = Completer<void>();
      await _open(
        tester,
        '/$path/cost',
        harness: h,
        wire: (t) => t
          ..onData('GET $path', {...d, 'documents': <Object>[]})
          ..on(
            'POST $path/cost',
            (_) => _refuse('apart', 'على القضية سطر بالمبلغ نفسه.'),
          ),
      );
      final amount = find.byKey(const ValueKey('law-amount'));
      await tester.enterText(amount, '100');
      await tester.pumpAndSettle();
      h.net.gate = (r) => r.method == 'POST' ? late_.future : null;
      await tester.tap(find.text('حفظ'));
      await tester.pump();
      await tester.enterText(amount, '1000');
      await tester.pump();
      late_.complete();
      await _beat(tester);
      expect(find.text('مثله مكتوب'), findsOneWidget);
      await tester.tap(find.text('اكتبه على أي حال'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      final sent = h.transport.sent('POST $path/cost');
      expect(sent.first.jsonBody['amount'], '100');
      expect(sent.last.jsonBody['apart'], '1');
      expect(sent.last.jsonBody['amount'], '100');
    });

    testWidgets('كلفة: لم يبق مستند يُختار، فباب «بلا مستند» مفتوح', (
      tester,
    ) async {
      final (path, d) = _row(
        'ops/law/cases/$_any',
        (d) => d['costs'] is Map && d['may_write'] == true,
      );
      var left = true;
      await _open(
        tester,
        '/$path/cost',
        wire: (t) => t
          ..on(
            'GET $path',
            (_) => okData({
              ...d,
              'documents': [
                if (left) {'id': 'f1', 'title': 'فاتورة'},
              ],
            }),
          )
          ..on('POST $path/cost', (_) {
            left = false;
            return apiError('CONFLICT', 409, message: 'تغيّر السجل');
          }),
      );
      await tapOn(tester, find.text('حفظ'));
      expect(find.byKey(const ValueKey('law-kind')), findsOneWidget);
      expect(
        find.text('بلا مستند').evaluate().isNotEmpty ||
            find.byKey(const ValueKey('law-amount')).evaluate().isNotEmpty,
        isTrue,
      );
    });
  });

  testWidgets('سبب رد طلب الاعتماد لا يُعرض لطلب الإلغاء بعده', (tester) async {
    var next = false;
    await _open(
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
              if (next) ...{'for': 'cancel', 'why': 'كُتب مرتين', 'seen': 'z'},
            },
          }),
        )
        ..on('POST $actPath', (_) {
          next = true;
          return _refuse('do', 'لا طلب ينتظر الحسم على هذا المحضر.');
        }),
    );
    final reject = find.widgetWithText(OutlinedButton, 'رفض');
    await tapOn(tester, reject);
    await tester.enterText(find.byType(TextField).last, 'الورقة بلا توقيع');
    await tester.pumpAndSettle();
    await tapOn(tester, find.widgetWithText(FilledButton, 'رفض').last);
    expect(has('كُتب مرتين'), findsWidgets);
    await tapOn(tester, reject);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      isEmpty,
    );
  });

  testWidgets('تصنيف لم يصل: ما كُتب في ملاحظته يعود', (tester) async {
    final (path, d) = _row(
      'ops/books/kinds',
      (d) => d['may'] == true && (d['items'] as List).isNotEmpty,
    );
    final x = (d['items'] as List).first as _Map;
    await _open(
      tester,
      '/$path',
      wire: (t) => t
        ..onData('GET $path', d)
        ..on('POST $path', (r) => throw http.ClientException('انقطع', r.url)),
    );
    await tapOn(tester, has(x['name'] as String).first);
    await tester.tap(
      find.text(((d['kinds'] as List).first as _Map)['label'] as String),
    );
    await tester.enterText(find.byType(TextField).last, 'قاله المحاسب');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('احفظ التصنيف'));
    await tapOn(tester, has(x['name'] as String).first);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      'قاله المحاسب',
    );
  });

  testWidgets('شركات محجوبة: لا يُقال إن الكيان لم يُربط بشركة', (
    tester,
  ) async {
    await _open(
      tester,
      '/$entityPath',
      wire: (t) => t.onData('GET $entityPath', {
        ...entity,
        'companies': <Object>[],
        'companies_hidden': 1,
      }),
    );
    expect(has('محجوبة عنك'), findsWidgets);
    expect(find.text('لم تُربط به شركة بعد.'), findsNothing);
  });

  testWidgets('المجالات: لم يُعرف الإذن، فلا يغيب المدخل بصمت', (tester) async {
    final boot = (jsonDecode(
      jsonEncode(old2639.firstWhere((s) => s.path == 'bootstrap').body),
    ) as _Map)['data'];
    await openAt(
      tester,
      '/domains/finance',
      wire: (t) => t
        ..onData('GET bootstrap', boot as _Map)
        ..on('GET ops/overview', (r) => apiError('SERVER_ERROR', 500)),
    );
    tester.view.physicalSize = const ui.Size(420, 9000);
    await tester.pumpAndSettle();
    expect(
      find.text('جودة المصادر').evaluate().isNotEmpty ||
          find.text('إعادة المحاولة').evaluate().isNotEmpty,
      isTrue,
    );
  });
}
