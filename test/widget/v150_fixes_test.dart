/// ما كشفته مراجعة إصلاحات v1.5.0: كل اختبار هنا سقط على عطله قبل إصلاحه.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/telemetry/fault_reporter.dart';
import 'package:lynomia_hub_app/core/ui/async_view.dart';
import 'package:lynomia_hub_app/design/shapes.dart';
import 'package:lynomia_hub_app/design/widgets.dart';
import 'package:lynomia_hub_app/features/approvals/approval_repository.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart';
import 'screens_test.dart' show openAt;

/// [gate] يقرر لكل طلب: يمر الآن، أو ينتظر ما يعيده.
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

Never _offline(RecordedRequest r) => throw http.ClientException('انقطع', r.url);

void main() {
  Map<String, dynamic> edited(String fx, Map<String, dynamic> change) {
    final d = fxData(fx);
    final a = (d['approval'] ?? d) as Map<String, dynamic>;
    a.addAll(change);
    return d;
  }

  group('الموافقات', () {
    final approve = find.widgetWithText(FilledButton, 'اعتماد');
    LoadViewState<ApprovalSheet> view(WidgetTester t) =>
        t.state(find.byType(LoadView<ApprovalSheet>));

    testWidgets('رد تحديث تجاوزه غيره لا ينزع ختم قرار سُجل', (tester) async {
      final h = _SlowHarness();
      await openOps(
        tester,
        '/approvals/a1',
        {'approvals/a1': 'approval_plain'},
        harness: h,
        wire: (t) => t.on('POST approvals/a1/approve', (_) {
          t.on('GET approvals/a1', (_) => fx('approval_approved'));
          return fx('approval_done');
        }),
      );
      final first = Completer<void>(), second = Completer<void>();
      var n = 0;
      h.net.gate = (r) => r.method == 'GET' && r.url.path.endsWith('/a1')
          ? (n++ == 0 ? first.future : second.future)
          : null;
      await tapOn(tester, approve);
      expect(find.byType(Stamp), findsOneWidget);
      expect(approve, findsNothing);
      // القراءة بعد القرار بطيئة، فسحب القارئ للتحديث، ثم انقطع ما سحبه.
      unawaited(view(tester).reload());
      await tester.pump();
      expect(n, 2);
      first.complete();
      await tester.pump();
      second.completeError(http.ClientException('انقطع'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(find.byType(Stamp), findsOneWidget, reason: 'القرار مسجل');
      expect(approve, findsNothing, reason: 'لا يُعتمد مرتين');
    });

    testWidgets('رد طُلب قبل الموافقة على الخطوة لا يمحو «سُجلت خطوتك»', (
      tester,
    ) async {
      final after = edited('approval_after_step', {'can_take_back': false});
      Future<int> run(bool racing) async {
        final h = _SlowHarness();
        await openOps(
          tester,
          '/approvals/a1',
          {'approvals/a1': 'approval_turn'},
          harness: h,
          wire: (t) => t.on('POST approvals/a1/approve', (_) {
            t.onData('GET approvals/a1', after);
            return fx('approval_step');
          }),
        );
        final slow = Completer<void>(), next = Completer<void>();
        var n = 0;
        h.net.gate = (r) => r.method == 'GET' && r.url.path.endsWith('/a1')
            ? (racing && n++ == 0 ? slow.future : next.future)
            : null;
        if (racing) {
          unawaited(view(tester).reload());
          await tester.pump();
        }
        await tapOn(tester, approve);
        slow.complete();
        await tester.pump();
        next.complete();
        await tester.pumpAndSettle(const Duration(seconds: 5));
        return has('وافقت على خطوتك').evaluate().length;
      }

      expect(await run(false), greaterThan(0), reason: 'بلا سباق');
      await tester.pumpWidget(const SizedBox());
      expect(await run(true), greaterThan(0), reason: 'مع السباق');
    });

    testWidgets('طلب حُسم قبل أن تُكتب السيرة يبقى له ختمه', (tester) async {
      await openOps(
        tester,
        '/approvals/a1',
        const {},
        wire: (t) => t.onData(
          'GET approvals/a1',
          edited('approval_approved', {'history': <Object>[]}),
        ),
      );
      expect(find.byType(Stamp), findsOneWidget);
    });

    testWidgets('خادم أقدم بلا سيرة ولا وقت حسم: لا «ليس دورك» تحت الختم', (
      tester,
    ) async {
      final old = edited('approval_approved', {
        'can_take_back': false,
        'chain': null,
      });
      ((old['approval'] ?? old) as Map)
        ..remove('history')
        ..remove('decided_at');
      await openOps(
        tester,
        '/approvals/a1',
        {'approvals/a1': 'approval_plain'},
        wire: (t) => t.on('POST approvals/a1/approve', (_) {
          t.onData('GET approvals/a1', old);
          return fx('approval_done');
        }),
      );
      await tapOn(tester, approve);
      expect(find.byType(Stamp), findsOneWidget);
      expect(has('القرار ليس لك في هذا الطلب'), findsNothing);
    });

    testWidgets('لمستان على «المزيد» لا تكرران الصفحة', (tester) async {
      final h = _SlowHarness();
      final wait = Completer<void>();
      h.net.gate = (r) =>
          r.url.queryParameters['page'] == '2' ? wait.future : null;
      await openOps(
        tester,
        '/approvals',
        const {},
        harness: h,
        wire: (t) => t.on('GET approvals', (r) {
          final q = r.url.queryParameters, two = q['page'] == '2';
          return rawJson({
            'data': [
              {
                ...fxDataList('approvals').first,
                'id': 'x${q['page']}',
                'title': two ? 'الثاني' : 'الأول',
              },
            ],
            'total': 5,
            'page': two ? 2 : 1,
            'last_page': 5,
            'meta': {'mine': q['mine'] == '1'},
          });
        }),
      );
      final more = find.text('تحميل المزيد');
      await tester.tap(more);
      await tester.pump();
      await tester.tap(more);
      await tester.pump();
      wait.complete();
      await tester.pumpAndSettle();
      expect(has('الثاني'), findsOneWidget);
    });
  });

  group('«المزيد» بعد تغيير الاختيار', () {
    testWidgets('صفحة قديمة بطيئة لا تُسكت «المزيد» في القائمة الجديدة', (
      tester,
    ) async {
      final h = _SlowHarness();
      final wait = Completer<void>();
      h.net.gate = (r) =>
          r.url.queryParameters['page'] == '2' &&
              r.url.queryParameters['period'] != 'year'
          ? wait.future
          : null;
      await openOps(
        tester,
        '/ops/reports/run/receivable',
        const {},
        harness: h,
        wire: (t) => t.on(
          'GET ops/reports/run/receivable',
          (r) => okData(fxData('report_receivable')..['pages'] = 2),
        ),
      );
      final more = find.text('تحميل المزيد');
      await tapOn(tester, more);
      await tapOn(tester, find.text('الشهر الماضي كاملاً'));
      await tapOn(tester, find.text('هذه السنة حتى أمس').last);
      expect(more, findsOneWidget);
      await tapOn(tester, more);
      final asked = h.transport
          .sent('GET ops/reports/run/receivable')
          .where(
            (r) =>
                r.url.queryParameters['page'] == '2' &&
                r.url.queryParameters['period'] == 'year',
          )
          .length;
      wait.complete();
      await tester.pumpAndSettle();
      expect(asked, 1);
    });
  });

  group('الالتزامات', () {
    Map<String, dynamic> board(String state) {
      final d = fxData('dg_board');
      if (state == 'late') d['items'] = <Object>[];
      return d;
    }

    testWidgets('رد تجاوزه غيره لا يصف القائمة الخالية المعروضة', (
      tester,
    ) async {
      final h = _SlowHarness();
      await openOps(
        tester,
        '/ops/compliance?tab=duties&state=late',
        const {},
        harness: h,
        wire: (t) => t.on(
          'GET ops/compliance',
          (r) => okData(board(r.url.queryParameters['state'] ?? '')),
        ),
      );
      final none = find.text('لا التزام في هذه الحال.');
      expect(none, findsOneWidget);
      final wait = Completer<void>();
      h.net.gate = (r) =>
          (r.url.queryParameters['state'] ?? '') == '' ? wait.future : null;
      final chips = find.byType(FilterChips<String>);
      Finder chip(String s) =>
          find.descendant(of: chips, matching: find.textContaining(s));
      await tapOn(tester, chip('الكل'));
      await tapOn(tester, chip('متأخر'));
      expect(none, findsOneWidget);
      wait.complete();
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('المخاطر'));
      await tapOn(tester, find.text('الالتزامات'));
      expect(none, findsOneWidget);
    });

    testWidgets('مرشح لم يصل رده لا يُعلَّم فوق قائمة غيره', (tester) async {
      var down = false;
      await openOps(
        tester,
        '/ops/compliance?tab=duties',
        const {},
        wire: (t) => t.on('GET ops/compliance', (r) {
          if (down) _offline(r);
          return okData(fxData('dg_board'));
        }),
      );
      down = true;
      final chips = find.byType(FilterChips<String>);
      await tapOn(
        tester,
        find.descendant(of: chips, matching: has('متأخر')).first,
      );
      expect(tester.widget<FilterChips<String>>(chips).value, '');
    });
  });

  group('إلى أين نتجه', () {
    final field = find.byKey(const ValueKey('lever-expense'));
    Future<TestHarness> open(WidgetTester tester, bool Function(Uri) refused) =>
        openOps(
          tester,
          '/ops/outlook',
          const {},
          wire: (t) => t.on('GET ops/outlook', (r) {
            final q = r.url.queryParameters;
            if (refused(r.url)) return fx('report_404', 404);
            final d = fxData('outlook')
              ..['companies'] = [
                {'key': 'co-a', 'label': 'الأولى'},
                {'key': 'co-b', 'label': 'الثانية'},
              ]
              ..['company'] = (q['company'] ?? '') == ''
                  ? 'co-a'
                  : q['company'];
            (d['levers'] as Map)['expense'] = (q['expense'] ?? '') == ''
                ? '0'
                : q['expense'];
            return okData(d);
          }),
        );
    Future<void> tryIt(WidgetTester tester) async {
      await tester.ensureVisible(field);
      await tester.enterText(field, '5000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }

    testWidgets('إعادة اختيار الشركة نفسها: الخانة تقول ما حُسب به', (
      tester,
    ) async {
      final h = await open(tester, (_) => false);
      await tryIt(tester);
      await tapOn(tester, find.text('الأولى'));
      await tapOn(tester, find.text('الأولى').last);
      final sent = h.transport.sent('GET ops/outlook').last.url;
      expect(
        tester.widget<TextField>(field).controller!.text,
        sent.queryParameters['expense'] ?? '',
      );
    });

    testWidgets('شركة رُفضت: مبلغ بعملة المعروضة لا يُحسب لها', (tester) async {
      final h = await open(
        tester,
        (u) => u.queryParameters['company'] == 'co-b',
      );
      await tapOn(tester, find.text('الأولى'));
      await tapOn(tester, find.text('الثانية'));
      expect(find.text('الأولى'), findsOneWidget, reason: 'المعروض الأولى');
      await tryIt(tester);
      final sent = h.transport.sent('GET ops/outlook').last.url.queryParameters;
      expect(sent['expense'], '5000');
      expect(sent['company'], isNot('co-b'));
    });
  });

  testWidgets('رفض المشروع يُرى ولو لم تكن خانته معروضة', (tester) async {
    final d = fxData('wf2_employee');
    (d['give'] as Map)
      ..['projects'] = <Object>[]
      ..['needs_project'] = false;
    final id = (d['employee'] as Map)['id'] as String;
    const why = 'اختر مشروعاً لهذا العمل';
    final h = await openOps(
      tester,
      '/ops/workforce/$id',
      const {},
      wire: (t) => t
        ..onData('GET ops/workforce/$id', d)
        ..on(
          'POST ops/workforce/$id/tasks',
          (_) => apiError(
            'VALIDATION_FAILED',
            422,
            message: 'راجع الحقول',
            details: {
              'project': [why],
            },
          ),
        ),
    );
    await tapOn(tester, find.text('أسند إليه عملاً').first);
    await tester.enterText(find.byType(TextField).first, 'جرد الرف');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('إسناد'));
    expect(h.transport.sent('POST ops/workforce/$id/tasks'), hasLength(1));
    expect(find.text('إسناد'), findsOneWidget, reason: 'الورقة مفتوحة');
    expect(has(why), findsOneWidget);
  });

  group('قنوات الإشعارات', () {
    int row(String key) => (fxData('prefs2')['notify']['types'] as List)
        .indexWhere((t) => (t as Map)['key'] == key);
    Finder chip(String label) =>
        find.widgetWithText(FilterChip, label).at(row('dm'));
    late Map<String, dynamic> server;
    void wire(ScriptedHttpClient t) {
      server = fxData('prefs2');
      for (final c in server['notify']['channels'] as List) {
        (c as Map)['closed'] = null;
      }
      t
        ..on('GET prefs', (_) => okData(server))
        ..on('PUT prefs', (r) {
          for (final x in server['notify']['types'] as List) {
            if ((x as Map)['key'] == 'dm') {
              x['on'] = (r.jsonBody['channels'] as Map)['dm'];
            }
          }
          return okData(server);
        });
    }

    Future<void> sheet(WidgetTester tester) async {
      await tester.tap(find.byTooltip('ما الذي يصلك').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(chip('البريد'));
      await tester.pumpAndSettle();
    }

    testWidgets('ورقة أُغلقت أثناء الحفظ وفُتحت: اللمسة التالية لا تلغيه', (
      tester,
    ) async {
      final h = _SlowHarness();
      await openAt(tester, '/notifications', harness: h, wire: wire);
      await sheet(tester);
      final wait = Completer<void>();
      h.net.gate = (r) => r.method == 'PUT' ? wait.future : null;
      await tester.tap(chip('تلجرام'));
      await tester.pump();
      Navigator.of(tester.element(chip('تلجرام'))).pop();
      await tester.pumpAndSettle();
      // ما قبل الحفظ هو ما يعرفه التطبيق حتى يصل الرد.
      await sheet(tester);
      wait.complete();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await tester.tap(chip('البريد'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      final sent = h.transport.sent('PUT prefs');
      expect(sent, hasLength(2));
      expect(sent.last.jsonBody['channels']['dm'], containsAll(['tg', 'mail']));
    });

    testWidgets('حُفظ ولم تُقرأ التفضيلات بعده: اللمسة التالية لا تلغيه', (
      tester,
    ) async {
      final h = await openAt(tester, '/notifications', wire: wire);
      await sheet(tester);
      h.transport.on('GET prefs', _offline);
      await tester.tap(chip('تلجرام'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await tester.tap(chip('البريد'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      final sent = h.transport.sent('PUT prefs');
      expect(sent, hasLength(2));
      expect(sent.last.jsonBody['channels']['dm'], containsAll(['tg', 'mail']));
    });

    testWidgets('رفض الحفظ يُرى فوق الورقة لا تحتها', (tester) async {
      const why = 'تعذر حفظ القنوات الآن';
      final h = await openAt(tester, '/notifications', wire: wire);
      await sheet(tester);
      h.transport.on(
        'PUT prefs',
        (_) => apiError('VALIDATION_FAILED', 422, message: why),
      );
      await tester.tap(chip('تلجرام'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      final built = has(why).evaluate().length;
      final seen = has(why).hitTestable().evaluate().length;
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(built, 1);
      expect(seen, 1);
    });
  });

  test('إيقاف وصل قبل معرفة الحساب يبقى بعد معرفته', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const post = 'POST client-errors';
    final h = TestHarness.create();
    addTearDown(h.dispose);
    await h.seedSession();
    h.transport.onData(post, {'kept': true, 'stop': true});
    String? user;
    final f = FaultReporter(
      api: h.container.api,
      now: () => DateTime(2026, 12, 31, 9),
      userOf: () => user,
    );
    StackTrace at(int n) => StackTrace.fromString(
      '#0      _Home.build (package:lynomia_hub_app/home.dart:$n:14)',
    );
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 30));
    f.report(StateError('x'), at(1));
    await settle();
    expect(h.transport.sent(post), hasLength(1));
    // وصلت لقطة الحساب: الجلسة نفسها والمستخدم نفسه.
    user = 'u1';
    f.report(StateError('x'), at(2));
    await settle();
    expect(h.transport.sent(post), hasLength(1));
  });
}
