/// أعطال النظام: ما يخرج منها، ومتى، ومرة واحدة لكل عطل.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/core/api/json.dart';
import 'package:lynomia_hub_app/core/auth/session_manager.dart';
import 'package:lynomia_hub_app/core/telemetry/native_crashes.dart';

import '../fakes/fakes.dart';

const _post = 'POST client-errors';

class _Source implements NativeCrashSource {
  _Source(this.items, [this.traces = const {}]);
  List<Map<String, dynamic>> items;
  Map<String, Uint8List> traces;
  @override
  Future<List<J>> list() async => [for (final x in items) J(x)];
  @override
  Future<Uint8List?> trace(String id) async =>
      broken == id ? throw StateError('قراءة') : traces[id];
  String? broken;
}

/// قيمة يرمي تحويلها.
class _Bad {
  @override
  String toString() => throw StateError('قيمة');
}

/// كاتب protobuf بقدر ما يلزم.
List<int> _var(int v) => [for (; v > 0x7f; v >>= 7) (v & 0x7f) | 0x80, v];
List<int> _int(int n, int v) => [..._var(n << 3), ..._var(v)];
List<int> _bytes(int n, List<int> b) => [
  ..._var(n << 3 | 2),
  ..._var(b.length),
  ...b,
];
List<int> _text(int n, String s) => _bytes(n, utf8.encode(s));

Uint8List _tombstone() {
  List<int> frame(int pc, String file, String fn) => _bytes(4, [
    ..._int(1, pc),
    ..._int(2, 0x7000000000 + pc),
    ..._text(4, fn),
    ..._text(6, file),
    ..._text(8, 'ab12cd34ef567890'),
  ]);
  List<int> thread(int id, List<int> frames) => _bytes(16, [
    ..._int(1, id),
    ..._bytes(2, [..._int(1, id), ..._text(2, 'سر الخيط'), ...frames]),
  ]);
  return Uint8List.fromList([
    ..._int(6, 77),
    ..._text(14, 'رسالة إيقاف فيها سر'),
    ...thread(5, frame(1, '/system/lib64/other.so', 'other')),
    ...thread(77, [
      ...frame(0x1a2b3c, '/data/app/~~x/base.apk!libflutter.so', ''),
      ...frame(16, '/apex/com.android.runtime/lib64/bionic/libc.so', 'abort'),
    ]),
    ..._text(18, 'سجل فيه سر'),
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final at = DateTime.utc(2026, 12, 30, 9, 14);
  Map<String, dynamic> crash(
    String id, {
    Map<String, dynamic> over = const {},
  }) => {
    'id': id,
    'reason': 'crash_native',
    'at': at.millisecondsSinceEpoch,
    'release': '1.4.2',
    'signal': 11,
    'foreground': true,
    'rss_kb': 412000,
    ...over,
  };

  late TestHarness h;
  late _Source source;
  late DateTime clock;
  NativeCrashReporter make() => NativeCrashReporter(
    api: h.container.api,
    source: source,
    prefs: h.container.prefs,
    installation: h.container.installation,
    now: () => clock,
  );
  Map<String, dynamic> native(RecordedRequest r) =>
      r.jsonBody['native'] as Map<String, dynamic>;
  String? key(RecordedRequest r) => {
    for (final e in r.headers.entries) e.key.toLowerCase(): e.value,
  }['idempotency-key'];

  setUp(() async {
    clock = DateTime.utc(2026, 12, 31, 9);
    h = TestHarness.create();
    await h.seedSession();
    await h.container.session.restore();
    source = _Source([crash('a')], {'a': _tombstone()});
    h.transport.onData(_post, {'kept': true, 'stop': false});
  });
  tearDown(() => h.dispose());

  test('الحقول والإطارات وحدها، ومرة واحدة ولو أُعيد الفتح', () async {
    await make().run();
    final r = h.transport.sent(_post).single;
    expect(r.jsonBody.keys, ['native']);
    expect(native(r), {
      'reason': 'crash_native',
      'at': '2026-12-30T09:14:00.000Z',
      'release': '1.4.2',
      'signal': 'SIGSEGV',
      'foreground': true,
      'rss_kb': 412000,
      'frames': [
        {
          'module': 'libflutter.so',
          'build_id': 'ab12cd34ef567890',
          'offset': '0x1a2b3c',
          'symbol': null,
        },
        {
          'module': 'libc.so',
          'build_id': 'ab12cd34ef567890',
          'offset': '0x10',
          'symbol': 'abort',
        },
      ],
    });
    expect(jsonEncode(r.jsonBody), isNot(contains('سر')));
    expect(key(r), isNotNull);
    await make().run();
    expect(h.transport.sent(_post), hasLength(1));
  });

  test('رد ضاع: يُعاد في فتحة أخرى بالمفتاح نفسه', () async {
    var lost = true;
    h.transport.on(_post, (r) {
      if (lost) throw http.ClientException('انقطع', r.url);
      return okData({'kept': true, 'stop': false});
    });
    await make().run();
    lost = false;
    await make().run();
    expect(h.transport.sent(_post).map(key).toSet(), hasLength(1));
    final n = h.transport.sent(_post).length;
    await make().run();
    expect(h.transport.sent(_post), hasLength(n));
  });

  test('خادم أقدم يرفضه: مرة في اليوم، ثم يقدم العطل فيسكت', () async {
    h.transport.on(
      _post,
      (_) => apiError(
        'VALIDATION_FAILED',
        422,
        details: {
          'kind': ['مطلوب'],
        },
      ),
    );
    source.items = [crash('a'), crash('b')];
    await make().run();
    await make().run();
    expect(h.transport.sent(_post), hasLength(1));
    clock = clock.add(const Duration(days: 1));
    await make().run();
    expect(h.transport.sent(_post), hasLength(2));
    clock = clock.add(const Duration(days: 14));
    await make().run();
    expect(h.transport.sent(_post), hasLength(2));
  });

  test(
    'أثر لم يُقرأ يُرسل بلا إطارات، وعطل لا يُفهم لا يحجب ما بعده',
    () async {
      source
        ..items = [
          crash('a', over: {'at_from': double.nan, 'os': _Bad()}),
          crash('b'),
          crash('c'),
        ]
        ..broken = 'b'
        ..traces = {'c': _tombstone()};
      await make().run();
      await make().run();
      final sent = h.transport.sent(_post).map(native).toList();
      expect(sent.map((n) => n.containsKey('frames')), [false, true]);
    },
  );

  test('حد اليوم: الباقي ينتظر الغد', () async {
    h.transport.onData(_post, {'kept': true, 'stop': true});
    source.items = [crash('a'), crash('b')];
    await make().run();
    await make().run();
    expect(h.transport.sent(_post), hasLength(1));
    clock = clock.add(const Duration(days: 1));
    await make().run();
    expect(h.transport.sent(_post), hasLength(2));
  });

  test('سبب لا يُعرف أو وقت مجهول لا يُرسل، وبلا جلسة لا شيء', () async {
    source.items = [
      crash('a', over: {'reason': 'other'}),
      crash('b', over: {'at': null}),
    ];
    await make().run();
    source.items = [crash('c')];
    await h.container.session.end(SessionEndReason.loggedOut);
    await make().run();
    expect(h.transport.sent(_post), isEmpty);
  });

  test('عطل آيفون: مدة لا لحظة، وإطارات الخيط المنسوب إليه', () {
    final frames = appleFrames(
      utf8.encode(
        jsonEncode({
          'callStacks': [
            {'threadAttributed': false, 'callStackRootFrames': <Object>[]},
            {
              'threadAttributed': true,
              'callStackRootFrames': [
                {
                  'binaryName': 'Runner',
                  'binaryUUID': '70B89F27-1634-3580-A695-57CDB41D7743',
                  'offsetIntoBinaryTextSegment': 255,
                  'address': 4309000000,
                  'subFrames': [
                    {'binaryName': 'Flutter'},
                  ],
                },
              ],
            },
          ],
        }),
      ),
    );
    expect(frames.map((f) => f['module']), ['Runner', 'Flutter']);
    expect(frames.first['offset'], '0xff');
    expect(jsonEncode(frames), isNot(contains('4309000000')));
    expect(signalName(10, ios: true), 'SIGBUS');
    expect(signalName(10, ios: false), isNull);
  });

  test('توقف عن الاستجابة: خيط الواجهة وحده، بلا مسارات', () {
    final frames = anrFrames(
      utf8.encode(
        '----- pid 123 at 2026 -----\n'
        '"other" prio=5\n  at a.b.C.d(C.java:1)\n\n'
        '"main" prio=5 tid=1 Native\n'
        '  | group="main" sCount=1\n'
        '  native: #00 pc 000000000004d99c  /apex/com.android.runtime/lib64/bionic/libc.so (syscall+28) (BuildId: 01331f74b0bb2cb958bdc15282b8ec7b)\n'
        '  native: #01 pc 0000000000000010  /data/app/x/libapp.so (BuildId: aabbccdd)\n'
        '  native: #02 pc 20  /system/lib64/libart.so (art::A::Wait(art::Thread*)+140)\n'
        '  at android.os.MessageQueue.next(MessageQueue.java:335)\n\n'
        '"later" prio=5\n  at x.y.Z.w(Z.java:1)\n',
      ),
    );
    expect(frames.map((f) => f['symbol']), [
      'syscall',
      null,
      'art::A::Wait(art::Thread*)',
      'android.os.MessageQueue.next',
    ]);
    expect(frames.map((f) => f['module']), [
      'libc.so',
      'libapp.so',
      'libart.so',
      null,
    ]);
    expect(frames.first['offset'], '0x4d99c');
  });

  test('أثر مقطوع أو غريب: عطل بلا إطارات، لا انهيار', () {
    final whole = _tombstone();
    for (var n = 0; n < whole.length; n++) {
      tombstoneFrames(Uint8List.sublistView(whole, 0, n));
    }
    expect(tombstoneFrames(Uint8List.fromList([255, 255, 255])), isEmpty);
    expect(appleFrames(utf8.encode('[]')), isEmpty);
    expect(appleFrames(utf8.encode('{')), isEmpty);
    expect(anrFrames(Uint8List(0)), isEmpty);
  });
}
