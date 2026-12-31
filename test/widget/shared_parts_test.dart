/// جدول الأجزاء المشتركة: كل قاعدة على كل شاشة تستعمل `LoadView` و`WritingPage`
/// ومرافقيهما. الصف الساقط عيب في التصميم المشترك أو في مستعمله.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/auth/session_tokens.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/ui/async_view.dart';
import 'package:lynomia_hub_app/core/ui/writing.dart';

import '../fakes/fakes.dart';
import '../fakes/ops_open.dart' show fx, fxData, goBack, tapOn;
import '../fakes/screen_sweep.dart';
import 'screens_test.dart' show openAt;

typedef _Map = Map<String, dynamic>;

final _uuid = RegExp(r'[0-9a-f]{8}-[0-9a-f-]{27}');
const _typed = 'نص كتبته للتو';
const _netSaid = 'تعذر الاتصال';
const _ask = 'تجاهل ما كتبته؟';
const _asksSaving = 'الحفظ جارٍ';

/// يقرر لكل طلب: رد بدل الخادم، أو انتظار، أو يمر (null).
class _Net extends http.BaseClient {
  _Net(this.inner);

  final ScriptedHttpClient inner;
  FutureOr<http.Response?> Function(http.BaseRequest r)? hook;

  /// الكتابات كما خرجت، ما رُد منها وما لم يُرد.
  final List<http.BaseRequest> writes = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest r) async {
    if (r.method != 'GET' && !r.url.path.contains('/auth/')) writes.add(r);
    final over = await hook?.call(r);
    if (over == null) return inner.send(r);
    return http.StreamedResponse(
      Stream.value(over.bodyBytes),
      over.statusCode,
      headers: over.headers,
    );
  }
}

class _Harness implements TestHarness {
  _Harness._(this._base, this.net, this.container);

  factory _Harness([FileSource0? files]) {
    final base = TestHarness.create();
    final net = _Net(base.transport);
    return _Harness._(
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
        fileSource: files ?? (FakeFileSource()..put('عقد.pdf', [1, 2, 3])),
      ),
    );
  }

  final TestHarness _base;
  final _Net net;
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

typedef FileSource0 = FakeFileSource;

Future<void> _beat(WidgetTester tester, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Never _offline(http.BaseRequest r) =>
    throw http.ClientException('انقطع', r.url);

/// كل نص عربي في الرد يحمل رقم قراءته.
Object? _marked(Object? x, String mark) => switch (x) {
  final Map<dynamic, dynamic> m => {
    for (final e in m.entries) e.key as String: _marked(e.value, mark),
  },
  final List<dynamic> v => [for (final e in v) _marked(e, mark)],
  final String s when RegExp('[\u0621-\u064a]').hasMatch(s) => '$s $mark',
  _ => x,
};

final _bidi = RegExp('[\u2066-\u2069\u200e\u200f]');

/// نصوص جسم أعلى صفحة، دون شريطها.
Set<String> _texts(WidgetTester tester) => {
  for (final w in tester.widgetList<RichText>(
    find.descendant(
      of: find.byType(Scaffold).last,
      matching: find.byType(RichText),
    ),
  ))
    if (w.text.toPlainText().replaceAll(_bidi, '').trim() case final s
        when s.length > 1)
      s,
};

Set<String> _bar(WidgetTester tester) => {
  for (final w in tester.widgetList<RichText>(
    find.descendant(
      of: find.descendant(
        of: find.byType(Scaffold).last,
        matching: find.byType(AppBar),
      ),
      matching: find.byType(RichText),
    ),
  ))
    w.text.toPlainText().replaceAll(_bidi, '').trim(),
};

bool _sees(WidgetTester tester, String s) => tester.any(find.textContaining(s));

final _view = find.byWidgetPredicate((w) => w is LoadView);

LoadViewState<Object?> _state(WidgetTester tester) =>
    tester.state(_view.last) as LoadViewState<Object?>;

GoRouter _router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).last));

int _count(List<RouteMatchBase> all) =>
    [for (final m in all) m is ShellRouteMatch ? _count(m.matches) : 1]
        .fold(0, (a, b) => a + b);

int _depth(GoRouter r) => _count(r.routerDelegate.currentConfiguration.matches);

final _server = [...new2652, ...old2639];

Future<_Harness> _open(
  WidgetTester tester,
  String screen, {
  bool client = false,
  bool plain = false,
  Map<String, String> fixtures = const {},
  void Function(ScriptedHttpClient t)? wire,
  List<Saved>? server,
}) async {
  final h = _Harness();
  await openAt(
    tester,
    screen,
    harness: h,
    client: client,
    wire: (t) {
      if (!plain && !client) {
        for (final k in ['bootstrap', 'schema', 'app-config', 'context']) {
          t.routes.remove('GET $k');
        }
      }
      t.fallback = answersOf(server ?? _server);
      for (final e in fixtures.entries) {
        t.on('GET ${e.key}', (_) => fx(e.value));
      }
      wire?.call(t);
    },
  );
  tester.view.physicalSize = const ui.Size(420, 9000);
  await _beat(tester);
  return h;
}

// ── شاشات LoadView ─────────────────────────────────────────────────────────

class _Screen {
  const _Screen(
    this.path, {
    this.subject = false,
    this.client = false,
    this.fixtures = const {},
  });

  final String path;

  /// صفحة شيء واحد: سحبه سحب لصفحته.
  final bool subject;
  final bool client;
  final Map<String, String> fixtures;

  String get name => path.replaceAll(_uuid, '*');

  Future<_Harness> open(WidgetTester tester) =>
      _open(tester, path, client: client, fixtures: fixtures);
}

final _dutyId = (fxData('dg_duty')['id'] ?? '') as String;
final _planId = fxData('plan_due')['id'] as String;
final _review = fxData('plan_review_first')['id'] as String;
final _contId = (fxData('continuity_plan')['plan'] as Map)['id'] as String;
final _duty = 'ops/compliance/compliance/$_dutyId';

String _one(String shape) => _server
    .firstWhere(
      (s) => s.status == 200 && s.path.replaceAll(_uuid, '*') == shape,
    )
    .path;

final List<_Screen> _screens = () {
  final seen = <String>{};
  final out = <_Screen>[];
  for (final s in _server) {
    if (s.status != 200) continue;
    final at = screenOf(s.path, s.query);
    if (at == null ||
        at.startsWith('/m/') ||
        at.startsWith('/r/') ||
        at.startsWith('/channels/') || // ليست LoadView
        at.startsWith('/messages/') ||
        at == '/domains' ||
        at == '/notifications' ||
        at == '/ask') {
      continue;
    }
    if (!seen.add(at.split('?').first.replaceAll(_uuid, '*'))) continue;
    out.add(
      _Screen(
        at,
        // ما في مساره رقمه، أو يسأل عن صنف أو تغيّر بعينه.
        subject:
            _uuid.hasMatch(at.split('?').first) ||
            at.startsWith('/ops/stock/item') ||
            at.startsWith('/ops/changes/one'),
      ),
    );
  }
  return [
    ...out,
    _Screen(
      '/ops/plans/$_planId/reviews/$_review',
      subject: true,
      fixtures: {'ops/plans/$_planId/reviews/$_review': 'plan_review_first'},
    ),
    for (final m in ['invoices', 'conversations'])
      _Screen('/${_one('portal/$m/*')}', subject: true, client: true),
  ];
}();

// ── نماذج WritingPage ونموذج السجل ─────────────────────────────────────────

class _Form {
  const _Form(
    this.name,
    this.path, {
    this.plain = false,
    this.fixtures = const {},
    this.fill,
    this.wire,
  });

  final String name, path;
  final bool plain;
  final Map<String, String> fixtures;
  final Future<void> Function(WidgetTester tester)? fill;
  final void Function(ScriptedHttpClient t)? wire;

  Future<_Harness> open(WidgetTester tester, {bool dirty = true}) async {
    final h = await _open(
      tester,
      path,
      plain: plain,
      fixtures: fixtures,
      wire: wire,
    );
    if (!dirty) return h;
    await fill?.call(tester);
    final boxes = find.descendant(
      of: find.byType(Scaffold).last,
      matching: find.byType(TextField),
    );
    for (var i = 0; i < boxes.evaluate().length; i++) {
      final f = tester.widget<TextField>(boxes.at(i));
      if (f.keyboardType.index == TextInputType.number.index ||
          f.readOnly ||
          f.obscureText) {
        continue;
      }
      await tester.enterText(boxes.at(i), _typed);
      await tester.pump();
      if (find.text(_typed).evaluate().isNotEmpty) break;
    }
    await _beat(tester);
    expect(find.text(_typed), findsWidgets, reason: 'لم يُكتب شيء');
    return h;
  }
}

String _first(String shape, bool Function(_Map d) where) => _server
    .firstWhere(
      (s) =>
          s.status == 200 &&
          s.path.replaceAll(_uuid, '*') == shape &&
          where(s.body['data'] as _Map),
    )
    .path;

final _payAct = _first(
  'ops/law/acts/*',
  (d) => (d['may'] as Map?)?['pay'] == true,
);
final _entity = _first(
  'ops/law/entities/*',
  (d) => (d['may'] as Map)['grant'] == true,
);
final _giver = _first(
  'ops/law/entities/*/access',
  (d) => (d['receivers'] as List? ?? const []).isNotEmpty,
);
final Saved _factOf = _server.firstWhere(
  (s) =>
      s.status == 200 &&
      s.path.endsWith('/fact') &&
      (s.body['data'] as Map)['writes'] == true,
);
final _acts = _one('acts/*');

final _forms = <_Form>[
  _Form('كيان قائم', '/$_entity/edit'),
  const _Form('كيان جديد', '/ops/law/new'),
  _Form('حقيقة', '/${_factOf.path}?${_factOf.query}'),
  _Form('منح', '/${_giver.replaceFirst('/access', '/give')}'),
  _Form('كلفة قضية', '/${_one('ops/law/cases/*')}/cost'),
  _Form(
    'دفعة أرباح',
    '/$_payAct/pay',
    wire: (t) => t.onData('GET $_payAct', {
      ..._server.firstWhere((s) => s.path == _payAct).body['data'] as _Map,
      'documents': <Object>[],
    }),
  ),
  _Form(
    'ملف دليل',
    '/$_duty/evidence',
    fixtures: {_duty: 'dg_duty'},
    fill: (tester) async {
      await tapOn(tester, find.text('المستندات'));
      await tapOn(tester, find.widgetWithText(DayField, 'تاريخ الوثيقة'));
      await tapOn(tester, find.text('حسنًا'));
    },
  ),
  _Form(
    'مراجعة خطة',
    '/ops/plans/$_planId/review',
    fixtures: {'ops/plans/$_planId': 'plan_due'},
    fill: (tester) async {
      final boxes = find.byType(TextField);
      for (var i = 0; i < boxes.evaluate().length; i++) {
        await tester.enterText(boxes.at(i), 'سبب $i');
      }
    },
  ),
  _Form(
    'تمرين',
    '/ops/continuity/$_contId/exercise',
    fixtures: {'ops/continuity/$_contId': 'continuity_plan'},
    fill: (tester) async {
      await tapOn(tester, find.text('تمرين كامل'));
      await tapOn(tester, find.text('نجح'));
    },
  ),
  _Form('سجل قائم', '/r/$_acts/edit'),
  const _Form('سجل جديد', '/m/tasks/new', plain: true),
];

final _saveButton = find.descendant(
  of: find.byType(SaveBar),
  matching: find.byType(FilledButton),
);

bool _canSave(WidgetTester tester) => tester
    .widgetList<FilledButton>(_saveButton)
    .any((b) => b.onPressed != null);

/// رد كتابة، بيد الاختبار.
void _onWrite(
  _Harness h,
  FutureOr<http.Response?> Function(http.BaseRequest r) f, {
  FutureOr<http.Response?> Function(http.BaseRequest r)? read,
}) => h.net.hook = (r) => r.url.path.contains('/auth/')
    ? null
    : r.method == 'GET'
    ? read?.call(r)
    : f(r);

http.Response _saved([Object? id]) => _json({
  'data': {'id': id ?? 'x1', 'said': 'كُتب', 'version': 9},
});

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _beat(tester);
}

void main() {
  // تقصير التوقعات: لكل صف اسمه، فالساقط يُعرف.
  void every(
    String rule,
    Iterable<_Screen> rows,
    Future<void> Function(WidgetTester tester, _Screen s, _Harness h) body,
  ) => group(rule, () {
    for (final s in rows) {
      testWidgets(s.name, (tester) async {
        final h = await s.open(tester);
        expect(_view, findsWidgets, reason: 'ليست LoadView');
        expect(
          find.byType(ErrorView),
          findsNothing,
          reason:
              'لم تُفتح ${_texts(tester)} '
              '${[for (final r in h.transport.requests) r.key]}',
        );
        await body(tester, s, h);
        h.net.hook = null;
        await tester.pump(const Duration(seconds: 10));
      });
    }
  });

  every('LV1 قراءة تفشل بلا شبكة: المعروض باق ويُقال', _screens, (
    tester,
    s,
    h,
  ) async {
    final before = _texts(tester);
    h.net.hook = _offline;
    unawaited(_state(tester).reload());
    await _beat(tester);
    await tester.pump(const Duration(seconds: 10)); // بعد أي رسالة عابرة
    expect(before.difference(_texts(tester)), isEmpty);
    expect(_sees(tester, _netSaid), isTrue);
    expect(tester.takeException(), isNull);
  });

  every('LV2 الأقدم لا يغلب الأحدث، ولا يعيد ما سُحب', _screens, (
    tester,
    s,
    h,
  ) async {
    final free = {for (var i = 1; i < 5; i++) i: Completer<void>()};
    h.net.hook = (r) async {
      final n = Zone.current[#read] as int?;
      if (n == null) return null;
      await free[n]!.future;
      if (n == 4) return apiError('FORBIDDEN', 403);
      final got = await http.Response.fromStream(
        await h.net.inner.send(
          http.Request(r.method, r.url)..headers.addAll(r.headers),
        ),
      );
      return _json(
        _marked(jsonDecode(utf8.decode(got.bodyBytes)), '§$n'),
        got.statusCode,
      );
    };
    void read(int n) => runZoned(
      () => unawaited(_state(tester).reload()),
      zoneValues: {#read: n},
    );
    read(1);
    read(2);
    free[2]!.complete();
    await _beat(tester);
    free[1]!.complete();
    await _beat(tester);
    final now = _texts(tester).join('\n');
    // من لا نص عربي في رده لا علامة له.
    if (now.contains('§')) expect(now, contains('§2'));
    expect(now, isNot(contains('§1')));
    read(3);
    read(4);
    free[4]!.complete();
    await _beat(tester);
    free[3]!.complete();
    await _beat(tester);
    expect(_texts(tester).join('\n'), isNot(contains('§3')));
    expect(tester.takeException(), isNull);
  });

  every('LV3 غادرها والقراءة دائرة', _screens.where((s) => s.path != '/home'), (
    tester,
    s,
    h,
  ) async {
    final router = _router(tester);
    for (final ok in [true, false]) {
      if (!ok) {
        unawaited(router.push(s.path));
        await _beat(tester);
      }
      final wait = Completer<void>();
      h.net.hook = (r) async {
        await wait.future;
        return ok ? null : _offline(r);
      };
      unawaited(_state(tester).reload());
      final depth = _depth(router);
      router.pop();
      await _beat(tester);
      wait.complete();
      await _beat(tester);
      expect(tester.takeException(), isNull);
      expect(_depth(router), depth - 1);
      h.net.hook = null;
    }
  });

  for (final (code, status) in [
    ('FORBIDDEN', 403),
    ('RESOURCE_NOT_FOUND', 404),
  ]) {
    every(
      'LV4 $status على صاحب الصفحة: لا يبقى منه شيء',
      [
        for (final s in _screens)
          if (s.subject) s,
      ],
      (tester, s, h) async {
        // ما قاله الخادم موسوم، فيُعرف أينما بقي ولو في الشريط.
        h.net.hook = (r) async {
          final got = await http.Response.fromStream(
            await h.net.inner.send(
              http.Request(r.method, r.url)..headers.addAll(r.headers),
            ),
          );
          return _json(
            _marked(jsonDecode(utf8.decode(got.bodyBytes)), '§0'),
            got.statusCode,
          );
        };
        unawaited(_state(tester).reload());
        await _beat(tester);
        final before = {..._texts(tester)};
        h.net.hook = (r) => apiError(code, status);
        unawaited(_state(tester).reload());
        await _beat(tester);
        expect(
          before.intersection(_texts(tester)).difference(_bar(tester)),
          isEmpty,
        );
        expect(_bar(tester).join(), isNot(contains('§0')), reason: 'الشريط');
      },
    );
  }

  every(
    'LV5 قراءة يطلبها فعل عاد بعد المغادرة، والمعروض قديم',
    _screens.where((s) => s.path != '/home'),
    (tester, s, h) async {
      final router = _router(tester);
      h.net.hook = _offline;
      unawaited(_state(tester).reload());
      await _beat(tester);
      final again = _state(tester).reload; // ما يُسلَّم للشاشة
      router.pop();
      await _beat(tester);
      Object? thrown;
      await again().catchError((Object e) => thrown = e);
      expect(thrown, isNull);
    },
  );

  testWidgets('P1 مشروع العميل على رد خادم فعلي: يُفتح', (tester) async {
    await _open(tester, '/${_one('portal/projects/*')}', client: true);
    expect(find.byType(ErrorView), findsNothing);
  });

  testWidgets('LV5 شاشة حية: المحفوظات، أزال وغادر بعد انقطاع', (tester) async {
    final h = await _open(tester, '/saved');
    h.net.hook = _offline;
    unawaited(_state(tester).reload());
    await _beat(tester);
    final late_ = Completer<void>();
    _onWrite(h, (r) async {
      await late_.future;
      return _saved();
    });
    await tester.tap(find.byTooltip('إزالة من المحفوظات').first);
    await _beat(tester);
    expect(h.net.writes, hasLength(1));
    goBack(tester);
    await _beat(tester);
    late_.complete();
    await _beat(tester);
    expect(tester.takeException(), isNull);
  });

  // ── النماذج ──────────────────────────────────────────────────────────────

  void forms(
    String rule,
    Future<void> Function(WidgetTester tester, _Form f) body, {
    Iterable<_Form>? rows,
  }) => group(rule, () {
    for (final f in rows ?? _forms) {
      testWidgets(f.name, (tester) async {
        await body(tester, f);
        await tester.pump(const Duration(seconds: 10));
      });
    }
  });

  forms('W1 رجوع النظام عن نموذج كُتب فيه يُسأل عنه، وما كُتب يبقى', (
    tester,
    f,
  ) async {
    await f.open(tester);
    await _back(tester);
    expect(find.text(_ask), findsOneWidget);
    await _back(tester); // رجوع عن السؤال نفسه
    expect(find.text(_ask), findsNothing);
    expect(find.text(_typed), findsWidgets);
  });

  forms('W1ب سحب الحافة في iOS لا يضيع ما كُتب ويُسأل عنه', (tester, f) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await f.open(tester);
      final rtl =
          Directionality.of(tester.element(find.byType(Scaffold).last)) ==
          TextDirection.rtl;
      await tester.flingFrom(
        Offset(rtl ? 418 : 2, 700),
        Offset(rtl ? -380 : 380, 0),
        1500,
      );
      await _beat(tester);
      expect(find.text(_typed), findsWidgets);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  for (final (name, reply) in <(String, http.Response Function()?)>[
    (
      '422',
      () => apiError(
        'VALIDATION_FAILED',
        422,
        details: {
          'zz': ['حقل لا تعرفه الشاشة'],
        },
      ),
    ),
    ('403', () => apiError('FORBIDDEN', 403)),
    ('409', () => apiError('CONFLICT', 409)),
    ('500', () => apiError('SERVER_ERROR', 500)),
    ('بلا شبكة', null),
  ]) {
    forms('W2 حفظ رُدّ $name: ما كُتب باق والحفظ حي', (tester, f) async {
      final h = await f.open(tester);
      _onWrite(h, (r) => reply == null ? _offline(r) : reply());
      await tester.tap(_saveButton);
      await _beat(tester, 10);
      expect(h.net.writes, isNotEmpty, reason: 'لم يُرسل');
      expect(find.text(_typed), findsWidgets);
      expect(_canSave(tester), isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  forms('W3 لمستان على الحفظ: إرسال واحد', (tester, f) async {
    final h = await f.open(tester);
    final wait = Completer<void>();
    _onWrite(h, (r) async {
      await wait.future;
      return _saved();
    });
    await tester.tap(_saveButton);
    await tester.tap(_saveButton, warnIfMissed: false);
    await _beat(tester);
    await tester.tap(_saveButton, warnIfMissed: false);
    await _beat(tester);
    final n = h.net.writes.length;
    wait.complete();
    await _beat(tester);
    expect(n, 1);
    expect(tester.takeException(), isNull);
  });

  forms('W4 ما أُرسل لا يُعدَّل وهو في الطريق', (tester, f) async {
    final h = await f.open(tester);
    final wait = Completer<void>();
    _onWrite(h, (r) async {
      await wait.future;
      return _saved();
    });
    await tester.tap(_saveButton);
    await _beat(tester);
    expect(h.net.writes, hasLength(1));
    await tester.tap(find.text(_typed).first, warnIfMissed: false);
    await _beat(tester);
    if (tester.testTextInput.hasAnyClients) {
      tester.testTextInput.enterText('زيادة');
      await _beat(tester);
    }
    final edited = find.text('زيادة').evaluate().isNotEmpty;
    wait.complete();
    await _beat(tester);
    expect(edited, isFalse, reason: 'كُتب بعد الإرسال ثم أُغلق عليه');
  });

  forms('W5 غادر والحفظ دائر ثم نجح: لا استثناء ولا صفحة غيره تُغلق', (
    tester,
    f,
  ) async {
    final h = await f.open(tester);
    final router = _router(tester);
    final depth = _depth(router);
    final wait = Completer<void>();
    _onWrite(h, (r) async {
      await wait.future;
      return _saved();
    });
    await tester.tap(_saveButton);
    await _beat(tester);
    await _back(tester);
    await tester.tap(find.text('خروج'));
    await _beat(tester);
    expect(_depth(router), depth - 1);
    wait.complete();
    await _beat(tester);
    expect(tester.takeException(), isNull);
    expect(_depth(router), depth - 1);
  });

  for (final answer in ['انتظار النتيجة', 'خروج']) {
    forms('W5ب نجح الحفظ والسؤال مفتوح، ثم $answer: يُغلق النموذج وحده', (
      tester,
      f,
    ) async {
      final h = await f.open(tester);
      final router = _router(tester);
      final depth = _depth(router);
      final wait = Completer<void>();
      _onWrite(h, (r) async {
        await wait.future;
        return _saved();
      });
      await tester.tap(_saveButton);
      await _beat(tester);
      await _back(tester);
      expect(find.text(_asksSaving), findsOneWidget);
      wait.complete();
      await _beat(tester);
      await tester.tap(find.text(answer));
      await _beat(tester);
      expect(tester.takeException(), isNull);
      expect(find.text(_asksSaving), findsNothing);
      expect(_depth(router), depth - 1);
    });
  }

  forms('W6 تأكيد هوية ثم تجاهُل قبل رده: لا يُرسل ما تجاهله ولا استثناء', (
    tester,
    f,
  ) async {
    final h = await f.open(tester);
    final grant = Completer<void>();
    h.net.hook = (r) async {
      if (r.url.path.endsWith('auth/step-up')) {
        await grant.future;
        return _json({'data': <String, Object>{}});
      }
      return r.method == 'GET'
          ? null
          : h.net.writes.length == 1
          ? apiError(
              'STEP_UP_REQUIRED',
              428,
              details: {'purpose': 'x', 'method': 'password'},
            )
          : _saved();
    };
    await tester.tap(_saveButton);
    await _beat(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'سر',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await _beat(tester);
    await _back(tester);
    await tester.tap(find.text('خروج'));
    await _beat(tester);
    grant.complete();
    await _beat(tester);
    expect(tester.takeException(), isNull);
    expect(h.net.writes, hasLength(1), reason: 'أُرسل بعد أن تجاهله صاحبه');
  });

  forms('W7 سُحب صاحب النموذج (404) عند الحفظ: لا يبقى منه شيء', (
    tester,
    f,
  ) async {
    final h = await f.open(tester);
    final before = _texts(tester);
    h.net.hook = (r) => apiError('RESOURCE_NOT_FOUND', 404);
    await tester.tap(_saveButton);
    await _beat(tester, 10);
    expect(
      before.intersection(_texts(tester)).difference(_bar(tester)),
      isEmpty,
    );
    expect(_canSave(tester), isFalse);
  }, rows: _forms.where((f) => !f.name.contains('جديد')));

  forms('W8 ورقة فوق صفحة أخرى لا يغلقها حفظ ما تحتها', (tester, f) async {
    final h = await f.open(tester);
    final wait = Completer<void>();
    _onWrite(h, (r) async {
      await wait.future;
      return _saved();
    });
    await tester.tap(_saveButton);
    await _beat(tester);
    unawaited(_router(tester).push('/r/$_acts'));
    await _beat(tester);
    unawaited(
      showDialog<void>(
        context: tester.element(find.byType(Scaffold).last),
        builder: (_) => const AlertDialog(title: Text('ورقة غيره')),
      ),
    );
    await _beat(tester);
    wait.complete();
    await _beat(tester);
    expect(find.text('ورقة غيره'), findsOneWidget);
  });

  forms('W9 حفظ دائر بلا كتابة: الرجوع لا يمضي بصمت', (tester, f) async {
    final h = await f.open(tester, dirty: false);
    final router = _router(tester);
    final wait = Completer<void>();
    _onWrite(h, (r) async {
      await wait.future;
      return apiError('CONFLICT', 409, message: 'لم يُكتب');
    });
    await tester.tap(_saveButton);
    await _beat(tester);
    if (h.net.writes.isEmpty) return; // لا يُرسل بلا كتابة
    final depth = _depth(router);
    await _back(tester);
    final left = _depth(router) < depth;
    wait.complete();
    await _beat(tester);
    expect(
      left && !_sees(tester, 'لم يُكتب'),
      isFalse,
      reason: 'غادر والحفظ دائر، ثم رُدّ ولم يُقل له',
    );
  });

  forms('W10 إعادة الإرسال بعد 500 تحمل مفتاحها', (tester, f) async {
    final h = await f.open(tester);
    _onWrite(h, (r) => apiError('SERVER_ERROR', 500));
    for (var i = 0; i < 2; i++) {
      await tester.tap(_saveButton);
      await _beat(tester, 10);
    }
    final keys = {
      for (final w in h.net.writes)
        w.headers['Idempotency-Key'] ?? w.headers['If-Match'],
    };
    expect(h.net.writes.length, greaterThan(1));
    expect(keys, hasLength(1));
  });

  forms('W11 انتهت الجلسة أثناء الحفظ: الدخول، ولا شيء مما كُتب', (
    tester,
    f,
  ) async {
    final h = await f.open(tester);
    h.net.hook = (r) => r.url.path.endsWith('auth/refresh')
        ? apiError('REFRESH_TOKEN_INVALID', 401)
        : apiError('UNAUTHENTICATED', 401);
    await tester.tap(_saveButton);
    await _beat(tester, 10);
    // الخبيئة تُمحى من القرص قبل العودة إلى الدخول.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await _beat(tester);
    }
    expect(tester.takeException(), isNull);
    expect(find.text(_typed), findsNothing);
    expect(
      _router(tester).routerDelegate.currentConfiguration.uri.path,
      '/login',
    );
  });

  forms('W12 بلا شبكة عند الفتح ثم عادت: يُفتح ويُحفظ', (tester, f) async {
    // يُفتح أولاً ليُعرف ما يُعرض، ثم ثانية بلا شبكة.
    final h = await f.open(tester, dirty: false);
    final router = _router(tester);
    goBack(tester);
    await _beat(tester);
    h.net.hook = _offline;
    unawaited(router.push(f.path));
    await _beat(tester);
    if (_saveButton.evaluate().isEmpty) {
      expect(_sees(tester, _netSaid), isTrue);
      h.net.hook = null;
      await tester.tap(find.text('إعادة المحاولة'));
      await _beat(tester);
    }
    expect(_canSave(tester), isTrue);
  });

  // ── الجلسة ───────────────────────────────────────────────────────────────

  group('S كتابة حساب لا تخرج باسم الذي بعده', () {
    for (final how in ['401', 'انقطاع']) {
      testWidgets(how, (tester) async {
        final f = _forms.first;
        final h = await f.open(tester);
        final wait = Completer<void>();
        _onWrite(h, (r) async {
          if (h.net.writes.length > 1) return _saved();
          await wait.future;
          return how == '401' ? apiError('UNAUTHENTICATED', 401) : _offline(r);
        });
        await tester.tap(_saveButton);
        await _beat(tester);
        unawaited(h.container.signOut());
        await _beat(tester);
        final next = sessionPayload(
          access: 'lyma_NEXT',
          refresh: 'lymr_NEXT',
          sessionId: 's2',
        );
        h.net.inner.onData('POST auth/refresh', next);
        await h.container.session.adopt(SessionTokens.fromJson(next));
        wait.complete();
        await _beat(tester, 10);
        final after = [
          for (final w in h.net.writes.skip(1))
            if (w.url.path.contains('/ops/law/')) w.headers['Authorization'],
        ];
        expect(after, isEmpty, reason: 'كتابة الأول أُرسلت برمز الثاني');
        expect(tester.takeException(), isNull);
      });
    }
  });

  // ── RecordScreen وLawPanel: تحميلهما بأيديهما ─────────────────────────────

  final records = [
    for (final m in [
      'acts',
      'cases',
      'letters',
      'files',
      'companies',
      'projects',
      'clients',
    ])
      '/r/${_one('$m/*')}',
  ];

  /// لكل خادم مخططه: وحدات القديم ليست في مخطط الجديد المقصوص.
  Future<_Harness> record(WidgetTester tester, String path) => _open(
    tester,
    path,
    server: new2652.any((s) => '/r/${s.path}' == path)
        ? null
        : [...old2639, ...new2652],
  );

  /// يعود من التعديل: طريق القراءة الثانية الوحيد.
  Future<void> reread(WidgetTester tester) async {
    await tester.tap(find.byTooltip('تعديل'));
    await _beat(tester);
    goBack(tester);
  }

  group('R سجل', () {
    for (final path in records) {
      final name = path.replaceAll(_uuid, '*');

      testWidgets('R1 $name: قراءة تفشل بلا شبكة: باق ويُقال', (tester) async {
        final h = await record(tester, path);
        final before = _texts(tester);
        await tester.tap(find.byTooltip('تعديل'));
        await _beat(tester);
        h.net.hook = _offline;
        goBack(tester);
        await _beat(tester);
        await tester.pump(const Duration(seconds: 10));
        await _beat(tester);
        final lost = before.difference(_texts(tester));
        final said = _sees(tester, _netSaid);
        expect(lost, isEmpty);
        expect(said, isTrue);
      });

      testWidgets('R3 $name: غادره والقراءة دائرة', (tester) async {
        final h = await record(tester, path);
        final router = _router(tester);
        final wait = Completer<void>();
        await tester.tap(find.byTooltip('تعديل'));
        await _beat(tester);
        h.net.hook = (r) async {
          await wait.future;
          return null;
        };
        goBack(tester);
        await _beat(tester);
        goBack(tester);
        await _beat(tester);
        final depth = _depth(router);
        wait.complete();
        await _beat(tester);
        expect(tester.takeException(), isNull);
        expect(_depth(router), depth);
      });

      testWidgets('R4 $name: 403 عند القراءة: لا يبقى منه شيء', (tester) async {
        final h = await record(tester, path);
        final before = _texts(tester);
        await tester.tap(find.byTooltip('تعديل'));
        await _beat(tester);
        h.net.hook = (r) => apiError('FORBIDDEN', 403);
        goBack(tester);
        await _beat(tester);
        expect(before.intersection(_texts(tester)), isEmpty);
      });

      testWidgets('R5 $name: حُذف بيد غيره، ثم حذفه هو: لا يبقى معروضاً', (
        tester,
      ) async {
        final h = await record(tester, path);
        final before = _texts(tester);
        await tester.tap(find.byTooltip('المزيد'));
        await _beat(tester);
        if (find.text('حذف').evaluate().isEmpty) return; // لا يملكه
        await tester.tap(find.text('حذف'));
        await _beat(tester);
        h.net.hook = (r) => apiError('RESOURCE_NOT_FOUND', 404);
        await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
        await _beat(tester);
        expect(h.net.writes, hasLength(1));
        expect(before.intersection(_texts(tester)), isEmpty);
      });
    }

    testWidgets('R6 حُسم المحضر وغادر صفحته والقراءة دائرة', (tester) async {
      final act = _server.firstWhere(
        (s) =>
            s.status == 200 &&
            s.path.startsWith('ops/law/acts/') &&
            (s.body['data'] as Map)['waits'] is Map &&
            ((s.body['data'] as Map)['waits'] as Map)['why_not_approve'] ==
                null,
      );
      final id = act.path.split('/').last;
      final h = await _open(
        tester,
        '/r/acts/$id',
        wire: (t) => t
          ..on('GET ${act.path}', (_) => _json(act.body))
          ..onData('GET acts/$id', {
            ..._server.firstWhere((s) => s.path == _acts).body['data'] as _Map,
            'id': id,
          }),
      );
      final wait = Completer<void>();
      _onWrite(
        h,
        (_) => _saved(),
        read: (r) async {
          await wait.future;
          return null;
        },
      );
      await tester.tap(find.widgetWithText(FilledButton, 'اعتمد المحضر'));
      await _beat(tester);
      expect(h.net.writes, hasLength(1));
      goBack(tester);
      await _beat(tester);
      wait.complete();
      await _beat(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('R7 نموذج صُفّ طلب موافقة: «فتح» بعد إغلاقه يفتح الطلب', (
      tester,
    ) async {
      final f = _forms.last;
      final h = await f.open(tester);
      _onWrite(
        h,
        (_) => apiError(
          'APPROVAL_REQUIRED',
          202,
          details: {
            'approval': {'module': 'approvals', 'id': 'a1'},
            'approval_id': 'a1',
            'target': {'module': 'approvals', 'id': 'a1'},
          },
        ),
      );
      await tester.tap(_saveButton);
      await _beat(tester);
      final open = find.widgetWithText(SnackBarAction, 'فتح');
      expect(open, findsOneWidget);
      await tester.tap(open);
      await _beat(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('R8 تعارض نسخة ثم تحميل بلا شبكة: ما كُتب باق', (tester) async {
      final f = _forms.firstWhere((f) => f.name == 'سجل قائم');
      final h = await f.open(tester);
      _onWrite(
        h,
        (_) => apiError('VERSION_CONFLICT', 409, details: {'version': 9}),
        read: _offline,
      );
      await tester.tap(_saveButton);
      await _beat(tester);
      await tester.tap(find.text('تحميل نسخة الخادم'));
      await _beat(tester);
      expect(find.text(_typed), findsWidgets);
    });

    testWidgets('R10 انقطع بعد السجل وقبل إجراءاته: يُقال إنه الاتصال', (
      tester,
    ) async {
      final h = await _open(tester, records.first);
      await tester.tap(find.byTooltip('تعديل'));
      await _beat(tester);
      h.net.hook = (r) => r.url.path.endsWith('/actions') ? _offline(r) : null;
      goBack(tester);
      await _beat(tester);
      expect(_sees(tester, _netSaid), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('R9 فعل نُفذ ولم تُقرأ حاله بعده: لا زر حي على ما قبله', (
      tester,
    ) async {
      final path = records.last;
      final h = await _open(
        tester,
        path,
        server: [...old2639, ...new2652],
        wire: (t) => t.onData('GET ${path.substring(3)}/actions', {
          'module': 'clients',
          'actions': [
            {
              'key': 'settle',
              'label': 'اختم الحساب',
              'method': 'POST',
              'path': '${path.substring(3)}/actions/settle',
              'tone': 'normal',
            },
          ],
        }),
      );
      await tester.tap(find.text('الإجراءات'));
      await _beat(tester);
      final act = find.text('اختم الحساب');
      expect(act, findsWidgets);
      _onWrite(h, (_) => _saved(), read: _offline);
      await tester.tap(act.first);
      await _beat(tester);
      expect(h.net.writes, hasLength(1));
      await tester.pump(const Duration(seconds: 10));
      expect(act, findsNothing, reason: 'يُرسل الفعل نفسه ثانية');
    });

    testWidgets('R2 قراءتان معكوستان: الأحدث يبقى', (tester) async {
      final h = await _open(tester, records.first);
      final old = Completer<void>();
      var n = 0;
      h.net.hook = (r) async {
        if (r.method != 'GET' || !r.url.path.endsWith(_acts)) return null;
        final mine = ++n;
        if (mine == 2) await old.future; // 1 للنموذج
        final got = await http.Response.fromStream(
          await h.net.inner.send(http.Request('GET', r.url)),
        );
        return _json(_marked(jsonDecode(utf8.decode(got.bodyBytes)), '§$mine'));
      };
      await reread(tester);
      await _beat(tester);
      await reread(tester);
      await _beat(tester);
      old.complete();
      await _beat(tester);
      final now = _texts(tester).join();
      expect(now, contains('§4'));
      expect(now, isNot(contains('§2')));
    });
  });
}
