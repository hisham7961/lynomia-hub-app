/// أعطال التطبيق إلى مركز الأخطاء (`POST client-errors`): الصنف والموضع
/// والشاشة بقالبها، ولا نص قد يحمل ما في سجل، ولا رمز، ولا شيء على القرص.
///
/// ما فشل إرساله لا يُعاد ولا يصير بلاغاً ثانياً، والبلاغ لا يُنتظر ولا يُرمى
/// منه خطأ. وقبل الدخول وبعد الخروج لا يُرسل شيء.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../api/api_client.dart';
import '../errors/api_exception.dart';

class FaultReporter {
  FaultReporter({required this.api, this.now = DateTime.now, this.userOf});

  final ApiClient api;
  final DateTime Function() now;

  /// صاحب الجلسة: سقف اليوم له عند الخادم، لا للجهاز.
  final String? Function()? userOf;

  /// قالب مسار الشاشة (`/m/:module/:id`)، لا عنوانها.
  String? Function()? screenOf;

  static const _most = 25;
  static const _mostEarly = 5;
  static const _again = Duration(minutes: 5);

  final _seen = <String, DateTime>{};
  String? _session;
  int _sent = 0;
  int _early = 0;
  bool _off = false;
  final _stopped = <String?, DateTime>{};

  /// يستمع لما يلتقطه Flutter وما يفلت منه، ثم يستدعي من كان يستمع قبله.
  void listen() {
    final framework = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.silent) report(d.exception, d.stack);
      (framework ?? FlutterError.presentError)(d);
    };
    final platform = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (e, s) {
      report(e, s);
      return platform?.call(e, s) ?? false;
    };
  }

  void report(Object error, StackTrace? stack) {
    try {
      if (_expected(error)) return;
      if (!api.session.hasSession) {
        // عطل الإقلاع يسبق قراءة الجلسة: ينتظرها في الذاكرة، وبلا جلسة يسقط.
        if (!api.session.isRestored && _early++ < _mostEarly) {
          unawaited(api.session.restored.then((_) => report(error, stack)));
        }
        return;
      }
      final session = api.session.sessionId;
      if (session != _session) {
        _session = session;
        _sent = 0;
        _off = false;
        _seen.clear();
      }
      final at = now();
      if (_off || _sent >= _most || _silent(at)) return;
      final kind = _cut('${error.runtimeType}', 200);
      final trace = _trace(stack);
      final same = '$kind|${trace.take(3).join('|')}';
      final last = _seen[same];
      if (last != null && at.difference(last) < _again) return;
      _seen[same] = at;
      _sent++;
      unawaited(_send(kind, _message(error), trace));
    } on Object {
      // بلاغ عن عطل لا يصير عطلاً.
    }
  }

  /// الجلسة وصاحبها معاً: قد يصل السقف قبل أن يُعرف من هو.
  Set<String?> get _who => {_session, userOf?.call()}..remove(null);

  bool _silent(DateTime at) => _who.any((w) => _sameDay(_stopped[w], at));

  Future<void> _send(String kind, String? message, List<String> trace) async {
    final info = api.appInfo, who = _who, session = _session;
    try {
      final d = await api.sendData(
        'POST',
        'client-errors',
        body: {
          'kind': kind,
          'message': ?message,
          if (trace.isNotEmpty) 'trace': trace,
          if (screenOf?.call() case final at?) 'screen': _cut(at, 400),
          if (info != null) ...{
            'release': _cut(info.version, 40),
            'platform': info.platform,
            if (info.osVersion case final os?) 'os': _cut(os, 40),
          },
        },
      );
      if (d['stop'] == true) {
        for (final w in who) {
          _stopped[w] = now();
        }
      }
    } on ApiException catch (e) {
      // خادم أقدم لا يعرف النقطة، أو رفضها: سكوت بقية الجلسة. وعطل فيه يمر.
      if (e.httpStatus < 500 && session == _session) _off = true;
    } on Object {
      // لا اتصال: يضيع البلاغ ولا يُحفظ.
    }
  }

  /// رد الخادم وانقطاع الشبكة ليسا عطلاً في التطبيق.
  static bool _expected(Object e) =>
      e is ApiException ||
      e is NetworkException ||
      e is IOException ||
      e is TimeoutException ||
      e is http.ClientException;

  static bool _sameDay(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;

  /// نص لا يحمل إلا أصنافاً أو مقاسات. وما سواه قد يحمل ما في السجل فلا يُرسل.
  static String? _message(Object e) {
    final said = e is FlutterError ? e.message.split('\n').first : '$e';
    final safe =
        e is TypeError ||
        e is FlutterError &&
            RegExp(r'^A RenderFlex overflowed by [\d.]+ pixels on the \w+\.$')
                .hasMatch(said);
    return safe ? _cut(said, 4000) : null;
  }

  /// سطور الأثر وحدها: ملف وسطر، بلا ما قد يُكتب بينها.
  static List<String> _trace(StackTrace? s) => [
    for (final line in '${s ?? ''}'.split('\n'))
      if (RegExp(r'^\s*#\d+\s').hasMatch(line)) _cut(line.trim(), 1000),
  ].take(200).toList();

  static String _cut(String s, int most) =>
      s.length > most ? s.substring(0, most) : s;
}
