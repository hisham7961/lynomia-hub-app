/// أعطال النظام التي تُغلق التطبيق قبل أن يلتقطها Dart: تُقرأ من سجل النظام عند
/// الفتح التالي وتُرسل (`POST client-errors` بحقل `native`). أندرويد 11 فأحدث
/// (`ApplicationExitInfo`)، وآيفون (`MetricKit`).
///
/// ما يخرج: السبب والوقت والنسخة والجهاز وإطارات الشيفرة. ولا تخرج رسالة
/// الاستثناء ولا محتوى الذاكرة ولا السجلات ولا المسارات ولا رقم العملية. والأثر
/// الخام يبقى في الذاكرة ولا يُكتب: النظام يحفظه، والتطبيق يحفظ أيها فُرغ منه.
library;

import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../api/api_client.dart';
import '../api/json.dart';
import '../auth/installation_id.dart';
import '../errors/api_exception.dart';
import '../storage/prefs_store.dart';

/// سجل النظام. [list] الأعطال بلا أثرها، و[trace] أثر واحد حين يُحتاج.
abstract interface class NativeCrashSource {
  Future<List<J>> list();
  Future<Uint8List?> trace(String id);
}

class PlatformNativeCrashSource implements NativeCrashSource {
  const PlatformNativeCrashSource();

  static const channel = MethodChannel('lynomia/crashes');

  @override
  Future<List<J>> list() async => [
    for (final e in await channel.invokeListMethod<Object?>('list') ?? const [])
      if (e is Map) J(e.cast<String, dynamic>()),
  ];

  @override
  Future<Uint8List?> trace(String id) =>
      channel.invokeMethod<Uint8List>('trace', id);
}

class NoNativeCrashes implements NativeCrashSource {
  const NoNativeCrashes();

  @override
  Future<List<J>> list() async => const [];

  @override
  Future<Uint8List?> trace(String id) async => null;
}

class NativeCrashReporter {
  NativeCrashReporter({
    required this.api,
    required this.source,
    required this.prefs,
    required this.installation,
    this.now = DateTime.now,
  });

  final ApiClient api;
  final NativeCrashSource source;
  final PrefsStore prefs;
  final InstallationId installation;
  final DateTime Function() now;

  /// أقدم ما يُرسل، وأكثر ما يُرسل في فتحة واحدة.
  static const maxAge = Duration(days: 14);
  static const most = 5;

  static const _reasons = {'crash', 'crash_native', 'anr', 'hang', 'memory'};
  static const _done = 'native_crashes.done';
  static const _hold = 'native_crashes.hold';
  bool _running = false;

  /// مرة لكل جلسة تجهز. ولا يُرمى منه خطأ ولا يُنتظر.
  Future<void> run() async {
    if (_running) return;
    _running = true;
    try {
      await _run();
    } on Object {
      // بلاغ عن عطل لا يصير عطلاً.
    } finally {
      _running = false;
    }
  }

  Future<void> _run() async {
    final today = _day(now());
    if (await prefs.get(_hold) == today) return;
    final epoch = api.session.epoch;
    final done = [
      if (await prefs.get(_done) case final List l)
        for (final e in l) '$e',
    ];
    var sent = 0;
    for (final c in await source.list()) {
      final id = c.s('id');
      final at = _time(c, 'at'), to = _time(c, 'at_to');
      final when = at ?? to;
      if (id == null ||
          done.contains(id) ||
          !_reasons.contains(c.s('reason')) ||
          when == null ||
          now().difference(when) > maxAge) {
        continue;
      }
      if (sent++ >= most || api.session.epoch != epoch) return;
      final Map<String, dynamic> body;
      try {
        body = await _body(c);
      } on Object {
        // ما لا يُقرأ اليوم لا يُقرأ غداً: يُترك ولا يحجب ما بعده.
        await _finish(done, id);
        continue;
      }
      if (api.session.epoch != epoch) return;
      try {
        final d = await api.sendData(
          'POST',
          'client-errors',
          body: {'native': body},
          // ثابت لهذا العطل على هذا الجهاز: إعادته لا تصير عطلين.
          idempotencyKey: const Uuid().v5(
            Namespace.url.value,
            'native-crash:${await installation.ensure()}:$id',
          ),
        );
        if (d['kept'] == true) await _finish(done, id);
        // بلغ الجهاز حد اليوم: الباقي ينتظر الغد.
        if (d['stop'] == true) return await prefs.set(_hold, today);
      } on ApiException catch (e) {
        // وصل من قبل، وتغير ما حوله (حُدّث النظام مثلاً): هو عنده.
        if (e.code == ApiErrorCode.idempotencyKeyReused) {
          await _finish(done, id);
          continue;
        }
        // خادم أقدم لا يعرف الحقل يرفضه: يبقى العطل في الجهاز ويُجرب غداً، حتى
        // يُحدَّث الخادم أو يقدم العطل. وعطل في الخادم يُجرب في الفتحة التالية.
        if (e.httpStatus < 500 && !e.isAuthError) {
          await prefs.set(_hold, today);
        }
        return;
      }
    }
  }

  Future<void> _finish(List<String> done, String id) {
    done.add(id);
    return prefs.set(
      _done,
      done.length > 100 ? done.sublist(done.length - 100) : done,
    );
  }

  static String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';

  static DateTime? _time(J c, String k) => switch (c.m[k]) {
    final int ms => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
    _ => null,
  };

  Future<Map<String, dynamic>> _body(J c) async {
    final info = api.appInfo;
    final reason = c.str('reason');
    final ios = info?.platform == 'ios';
    var frames = const <Map<String, String?>>[];
    final read = ios
        ? appleFrames
        : switch (reason) {
            'crash_native' => tombstoneFrames,
            'anr' => anrFrames,
            _ => null,
          };
    if (read != null) {
      try {
        final raw = await source.trace(c.str('id'));
        // أثر بالميغابايت: خارج خيط الواجهة.
        if (raw != null) frames = await _apart(read, raw);
      } on Object {
        // أثر لم يُقرأ: يُرسل ما عُرف من العطل.
      }
    }
    String? cut(String? s, int most) =>
        s == null || s.length <= most ? s : s.substring(0, most);
    // المجهول يغيب ولا يُقدَّر.
    return {
      'reason': reason,
      for (final k in ['at', 'at_from', 'at_to'])
        k: ?_time(c, k)?.toIso8601String(),
      'release': ?cut(c.s('release'), 40),
      'os': ?cut(
        c.s('os') ??
            (info?.osVersion == null
                ? null
                : '${info!.platform} ${info.osVersion}'),
        40,
      ),
      'device_model': ?cut(c.s('device_model') ?? info?.deviceModel, 80),
      'signal': ?signalName(c.m['signal'], ios: ios),
      for (final k in [
        'exception_type',
        'exception_code',
        'hang_ms',
        'foreground',
        'rss_kb',
      ])
        k: ?c.m[k],
      if (frames.isNotEmpty) 'frames': frames.take(40).toList(),
    };
  }
}

/// مستقلة كي لا يحمل الخيط الآخر معه إلا [raw].
Future<List<Map<String, String?>>> _apart(
  List<Map<String, String?>> Function(Uint8List raw) read,
  Uint8List raw,
) => Isolate.run(() => read(raw));

/// اسم الإشارة من رقمها، وأرقام النظامين تختلف. وما لا يُعرف يغيب.
String? signalName(Object? n, {required bool ios}) => switch (n) {
  4 => 'SIGILL',
  5 => 'SIGTRAP',
  6 => 'SIGABRT',
  8 => 'SIGFPE',
  9 => 'SIGKILL',
  11 => 'SIGSEGV',
  7 when !ios => 'SIGBUS',
  31 when !ios => 'SIGSYS',
  10 when ios => 'SIGBUS',
  12 when ios => 'SIGSYS',
  _ => null,
};

Map<String, String?> _frame(
  String? module,
  String? build,
  int? offset,
  String? symbol,
) => {
  // اسم المكتبة وحده: المسار قد يحمل ما في الجهاز.
  'module': switch (module?.split(RegExp('[/!]')).last) {
    final m? when m.isNotEmpty => m.length > 120 ? m.substring(0, 120) : m,
    _ => null,
  },
  'build_id': build == null || !RegExp(r'^[0-9a-fA-F-]{8,64}$').hasMatch(build)
      ? null
      : build,
  'offset': offset == null
      ? null
      : '0x${offset.toUnsigned(64).toRadixString(16)}',
  'symbol': symbol == null || symbol.isEmpty
      ? null
      : symbol.length > 200
      ? symbol.substring(0, 200)
      : symbol,
};

/// إطارات الخيط الذي عطل من أثر أندرويد 12 فأحدث (`tombstone.proto` في AOSP).
/// تُقرأ حقول الإطار وحدها، وما سواها (الذاكرة والسجلات والخيوط) يُتخطى.
List<Map<String, String?>> tombstoneFrames(Uint8List raw) {
  try {
    final top = _Proto(raw).fields();
    final tid = top.where((f) => f.$1 == 6).firstOrNull?.$2;
    for (final (n, v) in top) {
      if (n != 16 || v is! Uint8List) continue; // threads: خريطة رقم إلى خيط
      final pair = _Proto(v).fields();
      if (pair.where((f) => f.$1 == 1).firstOrNull?.$2 != tid) continue;
      final thread = pair.where((f) => f.$1 == 2).firstOrNull?.$2;
      if (thread is! Uint8List) return const [];
      return [
        for (final (n, v) in _Proto(thread).fields())
          if (n == 4 && v is Uint8List)
            () {
              final f = {for (final (n, v) in _Proto(v).fields()) n: v};
              String? text(int n) => f[n] is Uint8List
                  ? utf8.decode(f[n]! as Uint8List, allowMalformed: true)
                  : null;
              final at = f[1];
              return _frame(text(6), text(8), at is int ? at : 0, text(4));
            }(),
      ];
    }
  } on RangeError {
    // أثر مقطوع أو بشكل لم يُعرف: العطل بلا إطارات.
  }
  return const [];
}

/// أدنى قارئ protobuf: رقم الحقل، وقيمته عدداً أو بايتات.
class _Proto {
  _Proto(this.b);

  final Uint8List b;
  int _i = 0;

  int _varint() {
    var v = 0;
    for (var s = 0; s < 70; s += 7) {
      final x = b[_i++];
      if (s < 64) v |= (x & 0x7f) << s;
      if (x < 0x80) return v;
    }
    throw RangeError('varint');
  }

  List<(int, Object)> fields() {
    final out = <(int, Object)>[];
    while (_i < b.length) {
      final key = _varint();
      switch (key & 7) {
        case 0:
          out.add((key >> 3, _varint()));
        case 1:
          _i += 8;
        case 2:
          final n = _varint();
          if (n < 0 || _i + n > b.length) throw RangeError('length');
          out.add((key >> 3, Uint8List.sublistView(b, _i, _i + n)));
          _i += n;
        case 5:
          _i += 4;
        default:
          throw RangeError('wire');
      }
    }
    return out;
  }
}

/// إطارات الخيط الرئيس من أثر توقف أندرويد عن الاستجابة: نص، والإطار فيه سطر.
List<Map<String, String?>> anrFrames(Uint8List raw) {
  final native = RegExp(
    r'^\s+(?:native: )?#\d+ pc ([0-9a-f]+)\s+(\S+)(?: \((?!BuildId)(.*?)(?:\+\d+)?\))?(?: \(BuildId: ([0-9a-f]+)\))?\s*$',
  );
  final java = RegExp(r'^\s+at ([\w.$<>-]+)\(');
  final out = <Map<String, String?>>[];
  var main = false;
  for (final line in const LineSplitter().convert(
    utf8.decode(raw, allowMalformed: true),
  )) {
    if (!main) {
      main = line.startsWith('"main" ');
      continue;
    }
    if (line.trim().isEmpty) break;
    if (native.firstMatch(line) case final m?) {
      out.add(_frame(m[2], m[4], int.tryParse(m[1]!, radix: 16), m[3]));
    } else if (java.firstMatch(line) case final m?) {
      out.add(_frame(null, null, null, m[1]));
    }
  }
  return out;
}

/// إطارات الخيط المنسوب إليه العطل من شجرة `MetricKit`: عناوين بلا أسماء.
List<Map<String, String?>> appleFrames(Uint8List raw) {
  try {
    final tree = jsonDecode(utf8.decode(raw, allowMalformed: true));
    if (tree is! Map<String, dynamic>) return const [];
    final stacks = J(tree).l('callStacks');
    final stack =
        stacks.where((s) => s.b('threadAttributed')).firstOrNull ??
        stacks.firstOrNull;
    final out = <Map<String, String?>>[];
    var level = stack?.l('callStackRootFrames') ?? const <J>[];
    while (level.isNotEmpty && out.length < 40) {
      final f = level.first;
      final at = f.m['offsetIntoBinaryTextSegment'];
      out.add(
        _frame(
          f.s('binaryName'),
          f.s('binaryUUID'),
          at is int ? at : null,
          null,
        ),
      );
      level = f.l('subFrames');
    }
    return out;
  } on FormatException {
    return const [];
  }
}
