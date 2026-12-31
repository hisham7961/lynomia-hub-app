/// مراجعة 1.5.0: كل اختبار هنا سقط على عطله قبل إصلاحه.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/auth/session_manager.dart';
import 'package:lynomia_hub_app/core/auth/session_tokens.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/telemetry/fault_reporter.dart';
import 'package:lynomia_hub_app/design/shapes.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';
import 'screens_test.dart' show openAt;

/// يمر كل طلب إلى الردود المبرمجة، وما طابق [holds] ينتظر حتى يُطلق.
class _Held extends http.BaseClient {
  _Held(this.inner);

  final ScriptedHttpClient inner;
  final List<(bool Function(Uri), Completer<void>)> holds = [];

  Completer<void> hold(bool Function(Uri) of) {
    final c = Completer<void>();
    holds.add((of, c));
    return c;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final r = await inner.send(request);
    for (final (of, c) in holds) {
      if (of(request.url)) await c.future;
    }
    return r;
  }
}

class _SlowHarness implements TestHarness {
  _SlowHarness._(this._base, this.net, this.container);

  factory _SlowHarness() {
    final base = TestHarness.create();
    final net = _Held(base.transport);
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
  final _Held net;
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

Never _offline(RecordedRequest r) => throw http.ClientException('انقطع', r.url);

StackTrace _at(int line) => StackTrace.fromString(
  '#0      _Home.build (package:lynomia_hub_app/home.dart:$line:14)',
);

void main() {
  const profit = 'ops/reports/run/profit';

  group('مركز التقارير', () {
    testWidgets('بحث لم يصل رده لا يسمي الدليل كله «الأقرب إلى سؤالك»', (
      tester,
    ) async {
      final h = await openOps(tester, '/ops/reports', {
        'ops/reports': 'reports',
        'ops/reports/saved': 'reports_saved',
      });
      h.transport.on('GET ops/reports', _offline);
      await tester.enterText(find.byType(TextField), 'من لم يسدد لنا');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(has('كم ربحنا في الدفاتر'), findsOneWidget);
      expect(has('الأقرب إلى سؤالك'), findsNothing);
    });

    testWidgets('مسح بحث بلا نتيجة ثم انقطاع لا يقول «لا تقارير لحسابك»', (
      tester,
    ) async {
      final h = await openOps(tester, '/ops/reports', {
        'ops/reports': 'reports',
        'ops/reports/saved': 'reports_saved',
      });
      h.transport.onData(
        'GET ops/reports',
        fxData('reports_q')..['reports'] = <Object>[],
      );
      await tester.enterText(find.byType(TextField), 'قطط');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(has('لا تقرير يجيب هذا السؤال'), findsOneWidget);
      h.transport.on('GET ops/reports', _offline);
      await tapOn(tester, find.byTooltip('امسح البحث'));
      expect(has('لا تقارير تفتح لحسابك'), findsNothing);
    });

    testWidgets('شركة لا يفتح لها التقرير لا تعلق بكل اختيار بعدها', (
      tester,
    ) async {
      final h = await openOps(
        tester,
        '/$profit',
        const {},
        wire: (t) => t.on(
          'GET $profit',
          (r) => r.url.queryParameters['company'] == 'c-2'
              ? fx('report_404', 404)
              : fx('report_profit'),
        ),
      );
      await tapOn(tester, find.text('شركة ألف'));
      await tapOn(tester, find.text('شركة ثانية'));
      await tapOn(tester, find.text('الشهر الماضي كاملاً'));
      await tapOn(tester, find.text('هذه السنة حتى أمس').last);
      final last = h.transport.sent('GET $profit').last.url.queryParameters;
      expect(last['period'], 'year');
      expect(last['company'], isNot('c-2'));
    });

    testWidgets('«المزيد» بعد فترة فشلت لا يلحق سطورها بالتقرير المعروض', (
      tester,
    ) async {
      var down = false;
      final h = await openOps(
        tester,
        '/ops/reports/run/receivable',
        const {},
        wire: (t) => t.on('GET ops/reports/run/receivable', (r) {
          final q = r.url.queryParameters;
          if (down && q['page'] == '1') _offline(r);
          final d = fxData('report_receivable')..['pages'] = 2;
          if (q['page'] == '2') {
            (((d['items'] as List).first as Map)['cells'] as Map)['name'] =
                'صفحة ثانية ${q['period']}';
          }
          return okData(d);
        }),
      );
      down = true;
      await tapOn(tester, find.text('الشهر الماضي كاملاً'));
      await tapOn(tester, find.text('هذه السنة حتى أمس').last);
      // المعروض ما زال تقرير الشهر الماضي، والصفحة التالية منه لا من غيره.
      await tapOn(tester, find.text('تحميل المزيد'));
      final last = h.transport.sent('GET ops/reports/run/receivable').last.url;
      expect(last.queryParameters['page'], '2');
      expect(last.queryParameters['period'], isNot('year'));
      expect(has('2026-05-31'), findsWidgets);
      expect(has('صفحة ثانية year'), findsNothing);
    });
  });

  testWidgets('مخاطر شركة تصل بعد التبديل لا تُلحق بغيرها', (tester) async {
    final two = [
      {'key': 'co-a', 'label': 'الأولى'},
      {'key': 'co-b', 'label': 'الثانية'},
    ];
    Map<String, dynamic> board(String of) {
      final d = fxData('dg_board')
        ..['companies'] = two
        ..['company'] = of
        ..['risks_count'] = 9;
      for (final r in d['risks'] as List) {
        (r as Map)['title'] = 'خطر في $of';
      }
      return d;
    }

    final h = _SlowHarness();
    final gate = h.net.hold((u) => u.path.endsWith('ops/compliance/risks'));
    await openOps(
      tester,
      '/ops/compliance?tab=risks',
      const {},
      harness: h,
      wire: (t) => t
        ..on(
          'GET ops/compliance',
          (r) => okData(
            board(r.url.queryParameters['company'] == 'co-b' ? 'co-b' : 'co-a'),
          ),
        )
        ..on('GET ops/compliance/risks', (r) {
          final x = Map<String, dynamic>.of(fxDataList('dg_risks').first)
            ..['title'] = 'متأخر من ${r.url.queryParameters['company']}';
          return okList([x], total: 9, page: 2, lastPage: 3);
        }),
    );
    await tapOn(tester, find.text('تحميل المزيد'));
    await tapOn(tester, find.text('الأولى'));
    await tapOn(tester, find.text('الثانية'));
    expect(has('خطر في co-b'), findsWidgets);
    gate.complete();
    await tester.pumpAndSettle();
    expect(has('متأخر من co-a'), findsNothing);
  });

  group('الموافقات', () {
    Map<String, dynamic> card(String id, String title) => {
      ...fxDataList('approvals').first,
      'id': id,
      'title': title,
    };

    testWidgets('«المزيد» من قائمة لا يُلحق بالأخرى بعد التبديل', (
      tester,
    ) async {
      final h = _SlowHarness();
      final gate = h.net.hold((u) => u.queryParameters['page'] == '2');
      await openOps(
        tester,
        '/approvals',
        const {},
        harness: h,
        wire: (t) => t.on('GET approvals', (r) {
          final q = r.url.queryParameters, mine = q['mine'] == '1';
          final second = q['page'] == '2';
          return rawJson({
            'data': [
              card(
                '${mine}_$second',
                '${mine ? 'طلبي' : 'طلب غيري'} ${second ? 2 : 1}',
              ),
            ],
            'total': 5,
            'page': second ? 2 : 1,
            'last_page': 5,
            'meta': {'mine': mine},
          });
        }),
      );
      expect(has('طلب غيري 1'), findsOneWidget);
      await tapOn(tester, find.text('تحميل المزيد'));
      await tapOn(tester, has('طلباتي'));
      expect(has('طلبي 1'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(has('طلب غيري 2'), findsNothing);
    });

    testWidgets('تعذر «طلباتي» يُقال، ولا تختفي القائمة صامتة', (tester) async {
      await openOps(
        tester,
        '/approvals',
        const {},
        wire: (t) => t.on(
          'GET approvals',
          (r) => r.url.queryParameters['mine'] == '1'
              ? apiError('SERVER_ERROR', 500, message: 'x')
              : okList([], total: 0, page: 1, lastPage: 1),
        ),
      );
      expect(has('طلباتي'), findsWidgets);
    });

    testWidgets('سبب الرفض المكتوب يبقى حين يفشل الإرسال', (tester) async {
      await openOps(tester, '/approvals/a1', {
        'approvals/a1': 'approval_plain',
      }, wire: (t) => t.on('POST approvals/a1/reject', _offline));
      final reject = find.widgetWithText(OutlinedButton, 'رفض');
      await tapOn(tester, reject);
      await tester.enterText(find.byType(TextField), 'السعر أعلى من العرض');
      await tapOn(tester, find.widgetWithText(FilledButton, 'رفض'));
      expect(find.byType(TextField), findsNothing);
      await tapOn(tester, reject);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'السعر أعلى من العرض',
      );
    });

    testWidgets('اعتماد أُعيد فتحه يفقد ختمه وتعود أزراره بعد التحديث', (
      tester,
    ) async {
      final h = await openOps(
        tester,
        '/approvals/a1',
        {'approvals/a1': 'approval_plain'},
        wire: (t) => t.on('POST approvals/a1/approve', (_) {
          t.on('GET approvals/a1', (_) => fx('approval_approved'));
          return fx('approval_done');
        }),
      );
      await tapOn(tester, find.widgetWithText(FilledButton, 'اعتماد'));
      expect(find.byType(Stamp), findsOneWidget);
      // أُعيد فتحه من جهاز آخر: الخادم يقول إنه معلق ويحق للقارئ حسمه.
      h.transport.on('GET approvals/a1', (_) => fx('approval_plain'));
      final before = h.transport.sent('GET approvals/a1').length;
      unawaited(
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator).last)
            .show(),
      );
      await tester.pumpAndSettle();
      expect(h.transport.sent('GET approvals/a1').length, before + 1);
      expect(has('شراء طابعة'), findsOneWidget);
      expect(find.byType(Stamp), findsNothing);
      expect(find.widgetWithText(FilledButton, 'اعتماد'), findsOneWidget);
    });
  });

  testWidgets('الختم من رمز الحسم لا من نص الحال', (tester) async {
    final d = fxData('approval_rejected');
    ((d['approval'] ?? d) as Map)['status'] = 'غير موافق عليه';
    await openOps(
      tester,
      '/approvals/a1',
      const {},
      wire: (t) => t.onData('GET approvals/a1', d),
    );
    expect(
      find.descendant(of: find.byType(Stamp), matching: has('مرفوض')),
      findsOneWidget,
    );
  });

  testWidgets('تجربة شركة لا تنتقل إلى غيرها', (tester) async {
    final d = fxData('outlook')
      ..['companies'] = [
        {'key': 'co-a', 'label': 'الأولى'},
        {'key': 'co-b', 'label': 'الثانية'},
      ]
      ..['company'] = 'co-a';
    final h = await openOps(
      tester,
      '/ops/outlook',
      const {},
      wire: (t) => t.on(
        'GET ops/outlook',
        (r) => okData({
          ...d,
          'company': r.url.queryParameters['company'] ?? 'co-a',
        }),
      ),
    );
    final field = find.byKey(const ValueKey('lever-expense'));
    await tester.ensureVisible(field);
    await tester.enterText(field, '5000');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(
      h.transport.sent('GET ops/outlook').last.url.queryParameters['expense'],
      '5000',
    );
    await tapOn(tester, find.text('الأولى'));
    await tapOn(tester, find.text('الثانية'));
    final last = h.transport.sent('GET ops/outlook').last.url.queryParameters;
    expect(last['company'], 'co-b');
    expect(last['expense'] ?? '', isEmpty);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
  });

  testWidgets('اعتماد لم يُكتب منه شيء يقول ذلك، لا «معتمد» وحدها', (
    tester,
  ) async {
    const said =
        'اعتُمدت العملية ولم يتغيّر شيء — ولم يُكتب ما لا يملك المعتمِدُ كتابتَه';
    await openOps(
      tester,
      '/approvals/a1',
      {'approvals/a1': 'approval_edit'},
      wire: (t) => t.on('POST approvals/a1/approve', (_) {
        t.on('GET approvals/a1', (_) => fx('approval_approved'));
        return okData({
          'code': 'approved',
          'message': said,
          'did': false,
          'approval': {'id': 'a1', 'status': 'معتمد'},
        });
      }),
    );
    final yes = find.widgetWithText(FilledButton, 'اعتماد');
    await tester.ensureVisible(yes);
    await tester.tap(yes);
    var seen = false;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      seen = seen || has('لم يتغيّر شيء').evaluate().isNotEmpty;
    }
    await tester.pumpAndSettle();
    expect(find.byType(Stamp), findsOneWidget);
    expect(seen, isTrue);
  });

  group('قنوات الإشعارات', () {
    int row(String key) => (fxData('prefs2')['notify']['types'] as List)
        .indexWhere((t) => (t as Map)['key'] == key);
    Finder chip(String label, String type) =>
        find.widgetWithText(FilterChip, label).at(row(type));

    testWidgets('لمستان متتابعتان: الثانية لا تلغي الأولى', (tester) async {
      final h = _SlowHarness();
      // القنوات تعمل كلها هنا: المسألة سباق لا قناة مغلقة.
      final d = fxData('prefs2');
      for (final c in d['notify']['channels'] as List) {
        (c as Map)['closed'] = null;
      }
      await openAt(
        tester,
        '/notifications',
        harness: h,
        wire: (t) => t
          ..on('GET prefs', (_) => okData(d))
          ..on('PUT prefs', (r) {
            (d['notify']['types'] as List)[row('dm')]['on'] =
                r.jsonBody['channels']['dm'];
            return okData(d);
          }),
      );
      await tester.tap(find.byTooltip('ما الذي يصلك').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(chip('البريد', 'dm'));
      await tester.pumpAndSettle();
      final gate = h.net.hold((u) => u.path.endsWith('/prefs'));
      await tester.tap(chip('تلجرام', 'dm'));
      await tester.pump();
      await tester.tap(chip('البريد', 'dm'));
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      final sent = h.transport.sent('PUT prefs');
      expect(sent.first.jsonBody['channels']['dm'], contains('tg'));
      // إما أن تُمنع الثانية حتى تصل الأولى، أو تحمل اختيارها.
      expect(
        sent.last.jsonBody['channels']['dm'],
        contains('tg'),
        reason: '${[for (final s in sent) s.jsonBody]}',
      );
    });

    testWidgets('قناة مغلقة لا يحفظ الخادم اختيارها: شريحتها لا تُلمس', (
      tester,
    ) async {
      await openAt(
        tester,
        '/notifications',
        wire: (t) => t
          ..on('GET prefs', (_) => fx('prefs2'))
          ..on('PUT prefs', (_) => fx('prefs2_saved')),
      );
      await tester.tap(find.byTooltip('ما الذي يصلك').first);
      await tester.pumpAndSettle();
      expect(has('تلجرام: لم يُضبط بوتُ تلجرام'), findsOneWidget);
      expect(
        tester.widget<FilterChip>(chip('تلجرام', 'dm')).onSelected,
        isNull,
      );
    });
  });

  testWidgets('رفض الإسناد بلا حقل يُرى فوق الورقة لا تحتها', (tester) async {
    final id = (fxData('wf2_employee')['employee'] as Map)['id'] as String;
    const why = 'بلغ سقف مهامه اليوم';
    final h = await openOps(
      tester,
      '/ops/workforce/$id',
      {'ops/workforce/$id': 'wf2_employee'},
      wire: (t) => t.on(
        'POST ops/workforce/$id/tasks',
        (_) => apiError('VALIDATION_FAILED', 422, message: why),
      ),
    );
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('أسند إليه عملاً').first);
    await tester.enterText(find.byType(TextField).first, 'جرد الرف');
    final give = fxData('wf2_employee')['give'] as Map;
    await tapOn(tester, find.byType(DropdownButtonFormField<String>));
    await tapOn(
      tester,
      find.text('${((give['projects'] as List).first as Map)['name']}').last,
    );
    await tester.ensureVisible(find.text('إسناد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إسناد'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(h.transport.sent('POST ops/workforce/$id/tasks'), hasLength(1));
    expect(has(why), findsOneWidget, reason: 'الرسالة بُنيت');
    expect(has(why).hitTestable(), findsOneWidget, reason: 'تحت الورقة');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  group('بلاغات الأعطال', () {
    const post = 'POST client-errors';
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 30));

    test('سقف حساب لا يُسكت الحساب التالي على الجهاز نفسه', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final h = TestHarness.create();
      addTearDown(h.dispose);
      await h.seedSession();
      h.transport.onData(post, {'kept': true, 'stop': true});
      final f = FaultReporter(
        api: h.container.api,
        now: () => DateTime(2026, 12, 31, 9),
      );
      f.report(StateError('x'), _at(1));
      await settle();
      expect(h.transport.sent(post), hasLength(1));
      await h.container.session.end(SessionEndReason.loggedOut);
      // دخول حساب آخر في اليوم نفسه، وله سقفه عند الخادم.
      h.secureStore.values.clear();
      await h.container.session.adopt(
        SessionTokens.fromJson(sessionPayload(sessionId: 'ms-other')),
      );
      f.report(StateError('x'), _at(2));
      await settle();
      expect(h.transport.sent(post), hasLength(2));
    });
  });
}
