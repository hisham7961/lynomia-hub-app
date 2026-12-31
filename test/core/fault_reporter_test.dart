/// بلاغات الأعطال: ما يُرسل ومتى يُسكت، وأن لا نص سجل ولا رمز يخرج معها، ولا
/// شيء منها يهبط القرص.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lynomia_hub_app/app/router/app_router.dart';
import 'package:lynomia_hub_app/core/auth/session_manager.dart';
import 'package:lynomia_hub_app/core/errors/api_exception.dart';
import 'package:lynomia_hub_app/core/telemetry/fault_reporter.dart';

import '../fakes/fakes.dart';
import '../widget/screens_test.dart' show openAt;

const _post = 'POST client-errors';

Object _castError() {
  try {
    final Object v = 'شركة النخبة';
    return (v as int);
  } on TypeError catch (e) {
    return e;
  }
}

StackTrace _at(int line) => StackTrace.fromString(
  '#0      _Home.build (package:lynomia_hub_app/features/home/home_screen.dart:$line:14)\n'
  'شركة النخبة رقم 99887766\n'
  '<asynchronous suspension>\n'
  '#1      main (package:lynomia_hub_app/main.dart:9:3)',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestHarness h;
  late FaultReporter faults;
  var clock = DateTime(2026, 12, 31, 9);

  Future<void> settle() =>
      Future<void>.delayed(Duration.zero)
          .then((_) => Future<void>.delayed(const Duration(milliseconds: 20)));

  setUp(() async {
    clock = DateTime(2026, 12, 31, 9);
    h = TestHarness.create();
    await h.seedSession();
    h.transport.onData(_post, {'kept': true, 'stop': false});
    faults = FaultReporter(api: h.container.api, now: () => clock)
      ..screenOf = () => '/r/:module/:id';
  });
  tearDown(() => h.dispose());

  test('الصنف والموضع والشاشة بقالبها والنسخة، بلا مفتاح تكرار', () async {
    faults.report(_castError(), _at(120));
    await settle();
    final r = h.transport.sent(_post).single;
    expect(r.jsonBody['kind'], '_TypeError');
    expect(r.jsonBody['screen'], '/r/:module/:id');
    expect(r.jsonBody['release'], '0.1.0');
    expect(r.jsonBody['platform'], 'android');
    expect(r.jsonBody['trace'], hasLength(2));
    expect(
      r.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('idempotency-key')),
    );
  });

  test('لا نص قد يحمل سجلاً ولا رمزاً', () async {
    final said = <Object>[
      Exception('تعذر حفظ شركة النخبة'),
      ArgumentError('Acme Trading 12500'),
      FormatException('Unexpected', '{"name":"شركة النخبة"}'),
      StateError('Bearer abcdefghijklmnop'),
      FlutterError('Text: شركة النخبة'),
      _castError(),
    ];
    for (final (i, e) in said.indexed) {
      faults.report(e, _at(i));
    }
    await settle();
    final sent = h.transport.sent(_post);
    expect(sent, hasLength(said.length));
    final all = jsonEncode([for (final r in sent) r.jsonBody]);
    for (final s in ['النخبة', '99887766', 'Acme', '12500', 'abcdefghij']) {
      expect(all, isNot(contains(s)));
    }
    // ومقاس الفيض لا يحمل إلا رقماً وجهة.
    faults.report(
      FlutterError('A RenderFlex overflowed by 42 pixels on the right.\nX'),
      _at(99),
    );
    await settle();
    expect(
      h.transport.sent(_post).last.jsonBody['message'],
      'A RenderFlex overflowed by 42 pixels on the right.',
    );
  });

  test('الشبكة ورد الخادم ليسا عطلاً', () async {
    faults
      ..report(const SocketException('x'), _at(1))
      ..report(TimeoutException('x'), _at(2))
      ..report(
        ApiException(
          code: ApiErrorCode.resourceNotFound,
          httpStatus: 404,
          message: 'x',
        ),
        _at(3),
      );
    await settle();
    expect(h.transport.sent(_post), isEmpty);
  });

  test('العطل نفسه مرة كل خمس دقائق، وخمسة وعشرون في الجلسة', () async {
    faults
      ..report(StateError('x'), _at(1))
      ..report(StateError('x'), _at(1));
    await settle();
    expect(h.transport.sent(_post), hasLength(1));
    clock = clock.add(const Duration(minutes: 6));
    faults.report(StateError('x'), _at(1));
    await settle();
    expect(h.transport.sent(_post), hasLength(2));
    for (var i = 2; i < 60; i++) {
      faults.report(StateError('x'), _at(i));
    }
    await settle();
    expect(h.transport.sent(_post), hasLength(25));
  });

  test('stop: سكوت بقية اليوم، ثم يعود', () async {
    h.transport.onData(_post, {'kept': true, 'stop': true});
    faults.report(StateError('x'), _at(1));
    await settle();
    faults.report(StateError('x'), _at(2));
    await settle();
    expect(h.transport.sent(_post), hasLength(1));
    clock = DateTime(2027, 1, 1, 9);
    faults.report(StateError('x'), _at(3));
    await settle();
    expect(h.transport.sent(_post), hasLength(2));
  });

  test('خادم أقدم بلا النقطة: سكوت بقية الجلسة', () async {
    h.transport.on(
      _post,
      (_) => rawJson({
        'error': {'code': 'RESOURCE_NOT_FOUND', 'message': 'x'},
      }, 404),
    );
    faults.report(StateError('x'), _at(1));
    await settle();
    faults.report(StateError('x'), _at(2));
    await settle();
    expect(h.transport.sent(_post), hasLength(1));
  });

  test('ما فشل إرساله لا يعود ولا يُحفظ ولا يصير بلاغاً', () async {
    h.transport.failOnce.add(_post);
    final before = _files(h);
    faults.report(StateError('x'), _at(1));
    await settle();
    expect(h.transport.sent(_post), hasLength(1));
    expect(_files(h), before);
    expect(h.secureStore.values.toString(), isNot(contains('home_screen')));
    faults.report(StateError('x'), _at(2));
    await settle();
    expect(h.transport.sent(_post), hasLength(2));
  });

  test('قبل الدخول وبعد الخروج لا شيء', () async {
    await h.container.session.end(SessionEndReason.loggedOut);
    faults.report(StateError('x'), _at(1));
    await settle();
    expect(h.transport.sent(_post), isEmpty);
  });

  test('يستمع ويستدعي من قبله', () async {
    final framework = FlutterError.onError;
    final platform = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = framework;
      PlatformDispatcher.instance.onError = platform;
    });
    final heard = <Object>[];
    FlutterError.onError = (d) => heard.add(d.exception);
    PlatformDispatcher.instance.onError = (e, _) {
      heard.add(e);
      return true;
    };
    faults.listen();
    FlutterError.onError!(
      FlutterErrorDetails(exception: StateError('a'), stack: _at(1)),
    );
    expect(
      PlatformDispatcher.instance.onError!(StateError('b'), _at(2)),
      isTrue,
    );
    await settle();
    expect(heard, hasLength(2));
    expect(h.transport.sent(_post), hasLength(2));
  });

  testWidgets('الشاشة بقالبها ولو دُفعت فوق غيرها، لا بعنوان السجل', (
    tester,
  ) async {
    await openAt(tester, '/m/tasks');
    final router = GoRouter.of(tester.element(find.byType(Navigator).last));
    expect(screenTemplate(router), '/m/:module');
  });
}

List<String> _files(TestHarness h) => [
  for (final f in h.tempDir.listSync(recursive: true).whereType<File>()) f.path,
]..sort();
