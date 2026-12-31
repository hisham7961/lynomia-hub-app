/// كنس الشاشات على ردود محفوظة: الرد كما هو، ثم بمفاتيح ناقصة وقيم لم يعرفها
/// التطبيق. والمعروض يُقارن بما قبله: لا انهيار، ولا رقم لم يقله الخادم.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import '../widget/screens_test.dart' show openAt;
import 'fakes.dart';

/// رد محفوظ: مساره وسؤاله وحاله وجسمه.
class Saved {
  Saved(this.path, this.query, this.status, this.body);

  final String path, query;
  final int status;
  final Map<String, dynamic> body;
}

final _id = RegExp(r'[0-9a-f]{8}-[0-9a-f-]{27}');

List<Saved> _saved(String file) => [
  for (final l in File('test/fixtures/$file.jsonl').readAsLinesSync())
    if (jsonDecode(l) case final Map<String, dynamic> r)
      Saved(
        r['p'] as String,
        r['q'] as String,
        r['s'] as int,
        r['b'] as Map<String, dynamic>,
      ),
];

/// ردود خادم v2.639.0 كما ردها في حزمة اختباراته هو.
final old2639 = _saved('v2639');

/// وردود v2.652.0 لما جدّ فيه: الملف القانوني والشاشات المالية.
final new2652 = _saved('v2652');

/// الشاشة التي تقرأ [path]، أو لا شيء حين لا شاشة له وحده.
String? screenOf(String path, String query) {
  final p = path.split('/');
  final q = query.isEmpty ? '' : '?$query';
  return switch (p) {
    ['approvals', ...] => '/$path',
    ['inventory', 'sessions'] => '/inventory',
    ['inventory', 'sessions', final id] => '/inventory/$id',
    ['ops', 'compliance', 'risks'] => null,
    ['ops', 'overview'] => '/domains',
    ['ops', 'law', 'entities', 'new'] => '/ops/law/new',
    ['ops', 'law', final m && ('acts' || 'cases' || 'letters'), final id] =>
      '/r/$m/$id',
    ['ops', ...] => '/$path$q',
    ['notifications'] || ['prefs'] => '/notifications',
    ['auth', 'sessions'] => '/account/sessions',
    ['home'] => '/home',
    ['ask', ...] => '/ask',
    ['dm', 'threads'] => '/messages',
    ['dm', 'threads', final id, _] => '/messages/$id',
    ['conversations'] => '/channels',
    ['conversations', final id, _] => '/channels/$id',
    ['me', 'custody'] => '/custody',
    ['work', _] || ['attendance', _] => '/workday',
    ['reports', 'daily'] => '/reports',
    ['saved'] => '/saved',
    ['portal', ...] ||
    ['bootstrap'] ||
    ['context'] ||
    ['schema'] ||
    ['app-config'] ||
    ['search', ...] ||
    ['comments'] ||
    ['custody', ...] => null,
    [final m] => '/m/$m',
    [final m, final id, ...] => '/r/$m/$id',
    _ => null,
  };
}

http.Response _reply(int status, Object body) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// خادم يرد على كل قراءة بما حُفظ لمسارها، أو لمسار مثله.
ScriptHandler answersOf(List<Saved> server) => (r) {
  if (r.method != 'GET') return apiError('RESOURCE_NOT_FOUND', 404);
  final path = r.apiPath, shape = path.replaceAll(_id, '*');
  Saved? near;
  for (final s in server) {
    if (s.status != 200) continue;
    if (s.path == path) return _reply(200, s.body);
    if (s.path.replaceAll(_id, '*') == shape) near ??= s;
  }
  return near == null
      ? apiError('RESOURCE_NOT_FOUND', 404, message: 'وحدة غير معروفة')
      : _reply(200, near.body);
};

/// شاشة مفتوحة على [main] و[server] لما عداه، يُعاد فتحها بكل جسم.
class Sweep {
  Sweep._(this._tester, this._h, this._path, this.screen);

  final WidgetTester _tester;
  final TestHarness _h;
  final String _path, screen;

  static Future<Sweep> open(
    WidgetTester tester,
    String screen,
    Saved main,
    List<Saved> server,
  ) async {
    final h = await openAt(
      tester,
      '/account/diagnostics',
      wire: (t) {
        for (final k in ['bootstrap', 'schema', 'app-config', 'context']) {
          t.routes.remove('GET $k');
        }
        t
          ..fallback = answersOf(server)
          ..on('GET ${main.path}', (_) => _reply(main.status, main.body));
      },
    );
    tester.view.physicalSize = const Size(420, 9000);
    return Sweep._(tester, h, main.path, screen);
  }

  /// ما تعرضه الشاشة على [body]، وما سقط أثناء بنائها.
  Future<({Set<String> texts, List<Object> errors})> show(
    Object body, [
    int status = 200,
  ]) async {
    // يُعاد المعترض قبل الخروج: `expect` بعده يحتاج معترض الاختبار نفسه.
    final caught = <Object>[], old = FlutterError.onError;
    FlutterError.onError = (d) => caught.add(d.exception);
    try {
      return await _show(body, status, caught);
    } finally {
      FlutterError.onError = old;
    }
  }

  Future<({Set<String> texts, List<Object> errors})> _show(
    Object body,
    int status,
    List<Object> caught,
  ) async {
    _h.transport.on('GET $_path', (_) => _reply(status, body));
    final at = GoRouter.of(_tester.element(find.byType(Scaffold).first));
    at.go('/account');
    await _tester.pump(const Duration(seconds: 1));
    if (screen == '/home' || screen == '/domains') {
      at.go(screen);
    } else {
      at.push(screen).ignore();
    }
    for (var i = 0; i < 6; i++) {
      await _tester.pump(const Duration(milliseconds: 400));
    }
    final texts = <String>{
      for (final w in _tester.widgetList<RichText>(
        find.descendant(
          of: find.byType(Scaffold).last,
          matching: find.byType(RichText),
        ),
      ))
        w.text.toPlainText().replaceAll(
          RegExp('[\u2066-\u2069\u200e\u200f]'),
          '',
        ),
    };
    final Object? one = _tester.takeException();
    final e = <Object>[...caught, ?one];
    return (texts: texts, errors: e);
  }
}

/// كلمة آلية: `late`، `needs_review`، `profit.up`.
final codeLike = RegExp(r'^[a-z][a-z0-9_.]{1,30}$');

/// كل موضع في [x]: مساره بلا رقم العنصر، فتُمس العناصر كلها معاً.
Set<String> spots(Object? x, [String at = '']) => {
  if (x is Map)
    for (final e in x.entries) ...{
      '$at/${e.key}',
      ...spots(e.value, '$at/${e.key}'),
    },
  if (x is List)
    for (final v in x) ...spots(v, '$at/*'),
};

/// نسخة من [x] مُس فيها [spot] وحده.
Object? touched(Object? x, String spot, Object? Function(Object? v)? change) {
  final p = spot.split('/').skip(1).toList();
  Object? go(Object? x, int i) {
    if (x is List) {
      return p[i] == '*' ? [for (final v in x) go(v, i + 1)] : x;
    }
    if (x is! Map) return x;
    return <String, dynamic>{
      for (final e in x.entries)
        if (e.key != p[i])
          e.key as String: e.value
        else if (i < p.length - 1)
          e.key as String: go(e.value, i + 1)
        else if (change != null)
          e.key as String: change(e.value),
    };
  }

  return go(x, 0);
}

final _ago = RegExp(r'قبل \d+ [سدي]|حقول فارغة \(\d+\)');

/// أرقام [texts] التي ليست في [known].
Set<String> newNumbers(Set<String> texts, String known) {
  final digits = RegExp(r'\d[\d,.:]*\d|\d');
  final have = {for (final m in digits.allMatches(known)) m[0]!};
  return {
    for (final t in texts)
      // «قبل 19 د» بساعة الهاتف، والحقول الفارغة تُعد مما وصل.
      for (final m in digits.allMatches(t.replaceAll(_ago, '')))
        if (!have.contains(m[0]) && !have.contains(m[0]!.replaceAll(',', '')))
          '${m[0]} في «$t»',
  };
}

/// أطوال القوائم في [x]: عدد ما يُعرض منها رقم من الرد.
Iterable<int> lengths(Object? x) sync* {
  if (x is Map) {
    for (final v in x.values) {
      yield* lengths(v);
    }
  }
  if (x is List) {
    yield x.length;
    for (final v in x) {
      yield* lengths(v);
    }
  }
}
