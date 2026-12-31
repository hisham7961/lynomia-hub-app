/// مراجعة مستقلة للمدى 2f96a6c..e72b0cf: كل اختبار هنا
/// سقط قبل إصلاحه، إلا ما سُمي «سليم».
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/errors/api_exception.dart';
import 'package:lynomia_hub_app/core/ui/async_view.dart';
import 'package:lynomia_hub_app/core/ui/writing.dart';
import 'package:lynomia_hub_app/design/theme.dart';
import 'package:lynomia_hub_app/l10n/app_localizations.dart';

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
  final record = _row('acts/$_any').$2;
  final approve = find.widgetWithText(FilledButton, 'اعتمد المحضر');

  Future<_SlowHarness> act(
    WidgetTester tester, {
    _Map? shown,
    void Function(ScriptedHttpClient t)? wire,
  }) async {
    final h = _SlowHarness();
    await _open(
      tester,
      actScreen,
      harness: h,
      wire: (t) {
        t
          ..onData('GET $actPath', shown ?? waiting)
          ..onData('GET acts/$actId', record);
        wire?.call(t);
      },
    );
    return h;
  }

  bool isRecord(http.BaseRequest r) =>
      r.method == 'GET' && r.url.path.endsWith('/v1/acts/$actId');
  bool isLaw(http.BaseRequest r) =>
      r.method == 'GET' && r.url.path.endsWith(actPath);

  /// يعود من التعديل وقراءة السجل معلقة على [wait].
  Future<void> backWith(
    WidgetTester tester,
    _SlowHarness h,
    Completer<void> wait,
  ) async {
    await tester.tap(find.byTooltip('تعديل'));
    await _beat(tester);
    var held = false;
    h.net.gate = (r) {
      if (held || !isRecord(r)) return null;
      held = true;
      return wait.future;
    };
    goBack(tester);
    await _beat(tester);
    expect(held, isTrue);
  }

  testWidgets('1: قراءة سجل قديمة تفشل بعد أحدث نجحت: اللوح لا يغيب', (
    tester,
  ) async {
    var down = false;
    final h = await act(
      tester,
      wire: (t) => t.on('GET acts/$actId', (r) {
        if (down) throw http.ClientException('انقطع', r.url);
        return okData(record);
      }),
    );
    expect(_live(tester, approve), isTrue);
    final old = Completer<void>(), fresh = Completer<void>();
    await backWith(tester, h, old);
    await backWith(tester, h, fresh);
    fresh.complete();
    await _beat(tester);
    expect(_live(tester, approve), isTrue);
    down = true;
    old.completeError(http.ClientException('انقطع'));
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(_live(tester, approve), isTrue, reason: 'السجل ولوحه مقروءان');
  });

  testWidgets('2: قراءة سجل قديمة تصل بعد سحبه: لا يعود معروضاً', (
    tester,
  ) async {
    var gone = false;
    final h = await act(
      tester,
      wire: (t) => t.on(
        'GET acts/$actId',
        (_) => gone ? apiError('RESOURCE_NOT_FOUND', 404) : okData(record),
      ),
    );
    final old = Completer<void>(), fresh = Completer<void>();
    await backWith(tester, h, old);
    await backWith(tester, h, fresh);
    fresh.complete();
    await _beat(tester);
    gone = true;
    // قراءة ثالثة تقول إنه سُحب، والأولى ما زالت في الطريق.
    await tester.tap(find.byTooltip('تعديل'));
    await _beat(tester);
    goBack(tester);
    await _beat(tester);
    expect(find.byTooltip('تعديل'), findsNothing, reason: 'سُحب');
    old.complete();
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(find.byTooltip('تعديل'), findsNothing, reason: 'عاد بعد سحبه');
  });

  testWidgets('3: من لا قسم قانوني له لا يُقال له إن ملفه لم يُحدّث', (
    tester,
  ) async {
    var down = false;
    await act(
      tester,
      wire: (t) => t
        ..on('GET $actPath', (_) => apiError('FORBIDDEN', 403))
        ..on('GET acts/$actId', (r) {
          if (down) throw http.ClientException('انقطع', r.url);
          return okData(record);
        }),
    );
    await tester.tap(find.byTooltip('تعديل'));
    await _beat(tester);
    down = true;
    goBack(tester);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(has('الملف القانوني'), findsNothing);
  });

  testWidgets('4: حُذفت المسودة بعد أن غادر صفحتها: لا استثناء', (
    tester,
  ) async {
    final h = _SlowHarness();
    final late_ = Completer<void>();
    await _open(
      tester,
      '/$entityPath',
      harness: h,
      wire: (t) => t
        ..onData('GET $entityPath', {
          ...entity,
          'may': {...entity['may'] as _Map, 'discard': true},
        })
        ..onData('POST $entityPath', {'said': 'حُذفت', 'gone': true}),
    );
    h.net.gate = (r) => r.method == 'POST' ? late_.future : null;
    await tapOn(tester, find.text('احذف المسودة'));
    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await _beat(tester);
    goBack(tester);
    await _beat(tester);
    late_.complete();
    await _beat(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('5: سؤال مفتوح والسجل يصل، ثم يُلغى: لا زر حي قبل القراءة', (
    tester,
  ) async {
    final h = await act(tester);
    final rec = Completer<void>(), law = Completer<void>();
    await backWith(tester, h, rec);
    await tester.tap(find.widgetWithText(OutlinedButton, 'رفض'));
    await _beat(tester);
    var reads = 0;
    h.net.gate = (r) {
      if (!isLaw(r)) return null;
      reads++;
      return law.future;
    };
    rec.complete();
    await _beat(tester);
    expect(reads, 1);
    await tester.binding.handlePopRoute();
    await _beat(tester);
    final stale = _live(tester, approve);
    law.complete();
    await tester.pumpAndSettle();
    expect(stale, isFalse, reason: 'القراءة دائرة، والزر حي على ما قبلها');
  });

  testWidgets('6: اختار صاحب الدفعة والسجل يُقرأ: الاختيار لا يضيع بصمت', (
    tester,
  ) async {
    final div = payable['dividend'] as _Map;
    final owner = (div['owners'] as List).first as _Map;
    final h = await act(
      tester,
      shown: {
        ...payable,
        'may': {...payable['may'] as _Map, 'whose': true},
        'dividend': {
          ...div,
          'payments': [
            {
              'id': 'p1',
              'owner_id': null,
              'unattached': true,
              'not_an_owner': false,
              'by_name_only': false,
              'may_say_whose': true,
              'said': null,
              'name': 'سالم',
              'reference': 'TR-100',
              'state': 'word',
              'why': null,
              'day': '2027-03-05',
              'currency': 'د.ك',
              'paid': '100.000',
              'owed': '0.000',
              'document': null,
            },
          ],
        },
      },
    );
    final rec = Completer<void>(), law = Completer<void>();
    await backWith(tester, h, rec);
    await tester.tap(find.text('لمن هذه الدفعة'));
    await _beat(tester);
    h.net.gate = (r) => isLaw(r) ? law.future : null;
    rec.complete();
    await _beat(tester);
    await tester.tap(has(owner['name'] as String).last);
    await _beat(tester);
    final asked = find.byType(TextField).evaluate().isNotEmpty;
    law.complete();
    await tester.pumpAndSettle();
    expect(
      asked || find.byType(TextField).evaluate().isNotEmpty,
      isTrue,
      reason: 'اختار مالكاً ولم يحدث شيء',
    );
  });

  Future<_SlowHarness> pay(WidgetTester tester, Completer<void> late_) async {
    final h = await act(
      tester,
      shown: {...payable, 'documents': <Object>[]},
      wire: (t) => t.onData('POST $actPath', {'said': 'كُتبت', 'id': actId}),
    );
    await tapOn(tester, find.text('اكتب دفعة').first);
    await tester.enterText(find.byKey(const ValueKey('law-amount')), '100');
    await tester.enterText(find.byKey(const ValueKey('law-reference')), 'T1');
    await tester.pumpAndSettle();
    h.net.gate = (r) => r.method == 'POST' ? late_.future : null;
    await tester.tap(find.widgetWithText(FilledButton, 'اكتب دفعة'));
    await _beat(tester);
    return h;
  }

  testWidgets('7: صفحة فُتحت من إشعار وكُتب فيها: حفظ ما تحتها لا يغلقها', (
    tester,
  ) async {
    final late_ = Completer<void>();
    await pay(tester, late_);
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).last))
          .push('/r/acts/$actId/edit'),
    );
    await _beat(tester);
    await tester.enterText(find.byType(TextField).first, 'كُتب للتو');
    await _beat(tester);
    expect(find.text('كُتب للتو'), findsOneWidget);
    late_.complete();
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(
      find.text('كُتب للتو').evaluate().isNotEmpty ||
          find.text('تجاهل ما كتبته؟').evaluate().isNotEmpty,
      isTrue,
      reason: 'ما كُتب ضاع بلا سؤال',
    );
    // يعود منها: النموذج الذي حُفظ لا يبقى حفظه حياً تحتها.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('تجاهل'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('law-amount')), findsNothing);
  });

  testWidgets('8: لوحة مفاتيح: Tab والحفظ دائر لا يفتح حقلاً للكتابة', (
    tester,
  ) async {
    final late_ = Completer<void>();
    await pay(tester, late_);
    var typing = false;
    for (var i = 0; i < 8 && !typing; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final c = FocusManager.instance.primaryFocus?.context;
      typing =
          c != null && c.findAncestorWidgetOfExactType<EditableText>() != null;
      if (typing) {
        tester.testTextInput.enterText('999');
        await tester.pump();
      }
    }
    final edited = find.text('999').evaluate().isNotEmpty;
    late_.complete();
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(edited, isFalse, reason: 'حقل يُعدَّل بعد أن أُرسل');
  });

  testWidgets('9: سُحب المحضر والحفظ دائر: لا يبقى نصه ولا حفظه في النموذج', (
    tester,
  ) async {
    var gone = false;
    final owner =
        ((payable['dividend'] as _Map)['owners'] as List).first as _Map;
    await act(
      tester,
      wire: (t) => t
        ..on(
          'GET $actPath',
          (_) => gone
              ? apiError('RESOURCE_NOT_FOUND', 404)
              : okData({...payable, 'documents': <Object>[]}),
        )
        ..on('POST $actPath', (_) {
          gone = true;
          return apiError('RESOURCE_NOT_FOUND', 404);
        }),
    );
    await tapOn(tester, find.text('اكتب دفعة').first);
    await tester.enterText(find.byKey(const ValueKey('law-amount')), '100');
    await tester.pumpAndSettle();
    await tapOn(tester, find.widgetWithText(FilledButton, 'اكتب دفعة'));
    expect(gone, isTrue);
    expect(has(owner['name'] as String), findsNothing);
  });

  group('سليم', () {
    Future<void> view(
      WidgetTester tester,
      GlobalKey<LoadViewState<int>> k, {
      required List<Completer<int>> replies,
    }) async {
      var n = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: lynTheme(Brightness.light),
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: LoadView<int>(
              key: k,
              load: () => replies[n++].future,
              builder: (_, v, _) => ListView(children: [Text('v$v')]),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('ثلاث قراءات تفشل كلها بأي ترتيب: كلها تنتهي', (tester) async {
      final k = GlobalKey<LoadViewState<int>>();
      final r = List.generate(3, (_) => Completer<int>());
      await view(tester, k, replies: r);
      var ended = 0;
      unawaited(k.currentState!.reload().then((_) => ended++));
      unawaited(k.currentState!.reload().then((_) => ended++));
      final e = ApiException(
        code: ApiErrorCode.forbidden,
        httpStatus: 403,
        message: 'x',
      );
      r[1].completeError(e);
      await tester.pump();
      expect(ended, 0);
      r[2].completeError(e);
      await tester.pump();
      r[0].completeError(e);
      await tester.pump();
      expect(ended, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('أُغلقت والقراءة دائرة: من ينتظر ينتهي', (tester) async {
      final k = GlobalKey<LoadViewState<int>>();
      final r = List.generate(3, (_) => Completer<int>());
      await view(tester, k, replies: r);
      var ended = 0;
      final s = k.currentState!;
      unawaited(s.reload().then((_) => ended++));
      unawaited(s.reload().then((_) => ended++));
      r[1].complete(1);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      r[2].complete(2);
      r[0].complete(0);
      await tester.pump();
      expect(ended, 2);
      expect(tester.takeException(), isNull);
    });

    for (final ms in [0, 20, 120, 600]) {
      testWidgets('closePage وفوقها صفحة تدخل منذ $ms م.ث', (tester) async {
        late BuildContext page;
        Widget at(String s) => Scaffold(body: Text(s));
        final router = GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, _) => at('home')),
            GoRoute(
              path: '/form',
              builder: (_, _) => Builder(
                builder: (c) {
                  page = c;
                  return at('form');
                },
              ),
            ),
            GoRoute(
              path: '/above',
              builder: (_, _) => PopScope(canPop: false, child: at('above')),
            ),
          ],
        );
        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();
        Object? got = 'none', over = 'none';
        unawaited(router.push<Object?>('/form').then((v) => got = v));
        await tester.pumpAndSettle();
        unawaited(router.push<Object?>('/above').then((v) => over = v));
        await tester.pump();
        await tester.pump();
        if (ms > 0) await tester.pump(Duration(milliseconds: ms));
        closePage(page, 'id');
        await tester.pumpAndSettle();
        expect(find.text('above'), findsOneWidget); // قد يُكتب فيها: تبقى
        expect(got, 'none');
        router.pop();
        await tester.pump(const Duration(milliseconds: 50));
        if (page.mounted) closePage(page, 'again'); // وهي تخرج
        await tester.pumpAndSettle();
        expect(find.text('home'), findsOneWidget);
        expect((got, over), ('id', null));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
