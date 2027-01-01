/// محاولة التدوير وسرها: يُكتب قبل الإرسال، ويعود به ما ضاع رده، ويزول بالنجاح.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/core/auth/session_manager.dart';
import 'package:lynomia_hub_app/core/auth/session_tokens.dart';
import 'package:lynomia_hub_app/core/auth/token_store.dart';
import 'package:lynomia_hub_app/core/errors/api_exception.dart';
import 'package:lynomia_hub_app/core/security/redacting_logger.dart';

import '../fakes/fakes.dart';

const _post = 'POST auth/refresh';

SessionTokens _pair(String who) => SessionTokens.fromJson(
  sessionPayload(access: 'acc_$who', refresh: 'ref_$who'),
);

class _BrokenStore extends InMemorySecureStore {
  bool broken = false;
  @override
  Future<void> write(String key, String value) async {
    if (broken) throw StateError('مخزن معطوب');
    await super.write(key, value);
  }
}

void main() {
  test('السر على القرص قبل خروج الطلب، ويزول مع الزوج القديم', () async {
    final store = InMemorySecureStore();
    final m = SessionManager(tokenStore: SessionTokenStore(store));
    await m.adopt(_pair('1'));
    expect(jsonEncode(store.values), isNot(contains('refresh_attempt')));
    String? onDisk, sent;
    m.refreshExecutor = (token, attempt) async {
      sent = attempt;
      onDisk = (await SessionTokenStore(store).read())!.refreshAttempt;
      return _pair('2');
    };
    await m.refreshNow();
    expect(sent, hasLength(inInclusiveRange(32, 128)));
    expect(onDisk, sent);
    expect((await SessionTokenStore(store).read())!.refreshAttempt, isNull);
    expect(m.accessToken, 'acc_2');
    // ومحاولة التدوير التالي سر غيره.
    final first = sent;
    await m.refreshNow();
    expect(sent, isNot(first));
  });

  test('رد ضاع: الرمز نفسه بالسر نفسه، ولو أُغلق التطبيق بينهما', () async {
    final h = TestHarness.create();
    addTearDown(h.dispose);
    await h.container.session.adopt(_pair('1'));
    final sent = <Map<String, dynamic>>[];
    h.transport.on(_post, (r) {
      sent.add(jsonDecode(r.body) as Map<String, dynamic>);
      if (sent.length < 3) throw http.ClientException('ضاع الرد', r.url);
      return okData(sessionPayload(access: 'acc_2', refresh: 'ref_2'));
    });
    final s = h.container.session;
    await expectLater(s.refreshNow(), throwsA(isA<NetworkException>()));
    expect(s.hasSession, isTrue);
    await s.restore(); // إقلاع جديد من القرص
    while (s.accessToken != 'acc_2') {
      try {
        await s.refreshNow();
      } on NetworkException {
        // تُعاد.
      }
    }
    expect(sent.map((b) => b['refresh_token']).toSet(), {'ref_1'});
    expect(sent.map((b) => b['attempt']).toSet(), hasLength(1));
    expect(sent.first['attempt'], isNotNull);
  });

  test('خادم لا يعرفه رد الثانية إعادةً: الجلسة تنتهي كما كانت', () async {
    final h = TestHarness.create();
    addTearDown(h.dispose);
    await h.container.session.adopt(_pair('1'));
    h.transport.on(_post, (_) => apiError('SESSION_REVOKED', 401));
    await expectLater(
      h.container.session.refreshNow(),
      throwsA(isA<ApiException>()),
    );
    expect(h.container.session.hasSession, isFalse);
  });

  test('تعذرت كتابة السر: التدوير يمضي به من الذاكرة', () async {
    final store = _BrokenStore();
    final m = SessionManager(tokenStore: SessionTokenStore(store));
    await m.adopt(_pair('1'));
    store.broken = true;
    final seen = <String>[];
    var lost = true;
    m.refreshExecutor = (token, attempt) async {
      seen.add(attempt);
      if (lost) throw NetworkException('ضاع');
      return _pair('2');
    };
    await expectLater(m.refreshNow(), throwsA(isA<NetworkException>()));
    lost = false;
    await m.refreshNow();
    expect(seen.toSet(), hasLength(1));
    expect(m.accessToken, 'acc_2');
  });

  testWidgets('تدوير انقضت مهلته: يُقطع قبل إعادته', (tester) async {
    final h = TestHarness.create();
    addTearDown(h.dispose);
    await h.container.session.adopt(_pair('1'));
    h.transport.onStream(
      _post,
      () => StreamController<List<int>>().stream, // رد لا يكتمل
    );
    final turn = expectLater(
      h.container.session.refreshNow(),
      throwsA(isA<NetworkException>()),
    );
    await tester.pump(const Duration(seconds: 10));
    expect(h.transport.sent(_post), hasLength(1));
    expect(h.transport.aborted, isEmpty);
    h.transport.streams.clear();
    h.transport.on(_post, (_) {
      expect(h.transport.aborted, [_post], reason: 'الأولى مقطوعة قبلها');
      return okData(sessionPayload(access: 'acc_2', refresh: 'ref_2'));
    });
    await tester.pump(const Duration(seconds: 21));
    await turn;
    await h.container.session.refreshNow();
    expect(h.container.session.accessToken, 'acc_2');
    expect(h.transport.sent(_post), hasLength(2));
  });

  test('السر لا يبلغ السجل', () {
    expect(
      RedactingLogger.redactMap({'attempt': 'abc', 'refresh_attempt': 'abc'}),
      isNot(containsValue('abc')),
    );
  });
}
