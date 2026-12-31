/// مراجعة مستقلة للإصدار 1.7.0: كل سقوط هنا عيب في التطبيق.
library;

import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/app/di/app_scope.dart';
import 'package:lynomia_hub_app/core/auth/session_manager.dart';
import 'package:lynomia_hub_app/core/auth/session_tokens.dart';
import 'package:lynomia_hub_app/core/config/app_env.dart';
import 'package:lynomia_hub_app/core/errors/api_exception.dart';
import 'package:lynomia_hub_app/core/push/push_message.dart';
import 'package:lynomia_hub_app/core/storage/secure_store.dart';

import '../fakes/fakes.dart';

class Net extends http.BaseClient {
  Net(this.inner);
  final ScriptedHttpClient inner;

  /// يُنتظر بعد أن وصل الطلب الخادم وحُسب رده، وقبل أن يعود.
  Future<void>? Function(http.BaseRequest r)? late_;
  final List<http.BaseRequest> sent = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest r) async {
    sent.add(r);
    final wait = late_?.call(r);
    final resp = await inner.send(r);
    if (wait != null) await wait;
    return resp;
  }
}

class SlowStore extends InMemorySecureStore {
  Completer<void>? writing;
  @override
  Future<void> write(String key, String value) async {
    if (writing case final w?) await w.future;
    values[key] = value;
  }
}

class H {
  H({SecureStore? store, LocationSource0? location, FakePushProvider? push}) {
    this.store = (store ?? InMemorySecureStore()) as InMemorySecureStore;
    c = AppContainer.custom(
      env: const AppEnv(
        kind: AppEnvKind.dev,
        apiBaseUrl: 'https://hub.test.local',
      ),
      transport: net,
      secureStore: this.store,
      rootDir: dir,
      location: location,
      pushProvider: push,
    );
    c.session.endEvents.listen((r) {
      if (r != SessionEndReason.loggedOut) unawaited(c.onSessionLost());
    });
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
  }
  final dir = Directory.systemTemp.createTempSync('v170_');
  final t = ScriptedHttpClient();
  late final net = Net(t);
  late final InMemorySecureStore store;
  late final AppContainer c;

  Future<void> login(String who) => c.session.adopt(tokens(who));
}

typedef LocationSource0 = FakeLocationSource;

SessionTokens tokens(String who) => SessionTokens.fromJson(
  sessionPayload(access: 'acc_$who', refresh: 'ref_$who', sessionId: 's_$who'),
);

Map<String, dynamic> boot(String who, {int unread = 0}) {
  final b = bootstrapPayload(unread: unread);
  return {
    ...b,
    'user': {...b['user'] as Map<String, dynamic>, 'id': who, 'name': who},
  };
}

Future<void> settle([int ms = 40]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

String? bearer(http.BaseRequest r) => r.headers['Authorization'];

void main() {
  group('A تدوير الرمز عبر الجلسات', () {
    /// A يدوّر رمزه والرد معلق.
    Future<(H, Completer<void>)> refreshing({bool refused = false}) async {
      final h = H();
      await h.login('A');
      final wait = Completer<void>();
      h.t.on(
        'POST auth/refresh',
        (_) => refused
            ? apiError('REFRESH_TOKEN_INVALID', 401)
            : okData(
                sessionPayload(
                  access: 'acc_A2',
                  refresh: 'ref_A2',
                  sessionId: 's_A',
                ),
              ),
      );
      h.net.late_ = (r) =>
          r.url.path.endsWith('auth/refresh') ? wait.future : null;
      unawaited(h.c.session.refreshNow().catchError((Object _) {}));
      await settle();
      return (h, wait);
    }

    test('A1 خرج والتدوير دائر: رموزه لا تعود إلى الجهاز', () async {
      final (h, wait) = await refreshing();
      h.t.on('POST auth/logout', (r) => throw http.ClientException('انقطع'));
      await h.c.signOut();
      expect(h.store.values['lynomia.session'], isNull);
      wait.complete();
      await settle();
      expect(h.c.session.hasSession, isFalse, reason: 'عادت الجلسة في الذاكرة');
      expect(
        h.store.values['lynomia.session'],
        isNull,
        reason: 'عادت الرموز إلى المخزن الآمن',
      );
    });

    test('A2 دخل B ثم وصل تدوير A: طلبات B برمز B', () async {
      final (h, wait) = await refreshing();
      await h.c.session.end(SessionEndReason.loggedOut);
      await h.login('B');
      wait.complete();
      await settle();
      h.t.onData('GET home', {'x': 1});
      await h.c.api.getData('home');
      expect(bearer(h.net.sent.last), 'Bearer acc_B');
      expect(h.store.values['lynomia.session'], contains('ref_B'));
    });

    test('A3 دخل B ثم رُفض تدوير A: B يبقى داخلاً', () async {
      final (h, wait) = await refreshing(refused: true);
      await h.c.session.end(SessionEndReason.loggedOut);
      await h.login('B');
      wait.complete();
      await settle();
      expect(h.c.session.hasSession, isTrue);
      expect(h.c.session.accessToken, 'acc_B');
    });

    test('A4 خرج والزوج المدوّر يُكتب في المخزن: لا يعود في الذاكرة', () async {
      final store = SlowStore();
      final h = H(store: store);
      await h.login('A');
      h.t.onData(
        'POST auth/refresh',
        sessionPayload(access: 'acc_A2', refresh: 'ref_A2'),
      );
      store.writing = Completer();
      unawaited(h.c.session.refreshNow().catchError((Object _) {}));
      await settle();
      unawaited(h.c.session.end(SessionEndReason.loggedOut));
      await settle();
      store.writing!.complete();
      await settle();
      expect(h.c.session.hasSession, isFalse);
      expect(store.values['lynomia.session'], isNull);
    });
  });

  group('B رد متأخر لحساب خرج', () {
    /// يبدأ A [op] ثم يخرج ويدخل B، ثم يصل الرد 200.
    Future<void> across(
      H h,
      String tail,
      Future<void> Function() op, {
      Future<void> Function()? asB,
    }) async {
      final wait = Completer<void>();
      var held = false;
      h.net.late_ = (r) {
        if (held || !r.url.path.endsWith(tail)) return null;
        held = true;
        return wait.future;
      };
      h.t.onData('POST auth/logout', {});
      unawaited(op().then<void>((_) {}, onError: (Object _) {}));
      await settle();
      expect(held, isTrue, reason: 'لم يُرسل الطلب');
      await h.c.signOut();
      await h.login('B');
      await asB?.call();
      wait.complete();
      await settle();
    }

    test('B1 لقطة A لا تصير هوية B', () async {
      final h = H();
      await h.login('A');
      h.t.on(
        'GET bootstrap',
        (r) => okData(boot(r.headers['Authorization']!.split('_').last)),
      );
      await h.c.account.loadBootstrap();
      await across(
        h,
        'bootstrap',
        h.c.account.refreshEntitlements,
        asB: h.c.account.loadBootstrap,
      );
      expect(h.c.account.user?.id, 'B');
    });

    test('B2 شارة A لا تصير شارة B', () async {
      final h = H();
      await h.login('A');
      h.t.on('GET bootstrap', (r) => okData(boot('B', unread: 1)));
      h.t.onData('GET notifications/unread-count', {'unread': 77, 'count': 77});
      await across(
        h,
        'unread-count',
        () => h.c.resume.refreshBadge(force: true),
        asB: h.c.account.loadBootstrap,
      );
      expect(h.c.account.unreadNotifications, 1);
    });

    test('B3 تتبع بدأه A لا يجمع موقع B ولا يرسله', () async {
      final here = FakeLocationSource();
      final h = H(location: here);
      await h.login('A');
      h.t
        ..onData('POST tracking/start', {'session': 'trk-A'})
        ..onData('POST tracking/trk-A/points', {'saved': 20});
      await across(h, 'tracking/start', h.c.trackingSession.start);
      expect(here.listening, isFalse, reason: 'يُجمع موقع B في جلسة A');
      expect(h.c.trackingSession.active, isFalse);
    });

    test('B4 إنهاء تتبع A المتأخر لا يمحو تتبع B', () {
      fakeAsync((async) {
        final here = FakeLocationSource();
        final h = H(location: here);
        unawaited(h.login('A'));
        async.flushMicrotasks();
        final wait = Completer<void>();
        h.t
          ..on(
            'POST tracking/start',
            (r) => okData({
              'session': r.headers['Authorization'] == 'Bearer acc_A'
                  ? 'trk-A'
                  : 'trk-B',
            }),
          )
          ..onData('POST tracking/trk-A/end', {})
          ..onData('POST auth/logout', {});
        h.net.late_ = (r) =>
            r.url.path.endsWith('trk-A/end') ? wait.future : null;
        final trk = h.c.trackingSession;
        unawaited(trk.start());
        async.flushMicrotasks();
        expect(trk.active, isTrue);
        unawaited(trk.finish()); // ما يفعله signOut أولاً
        async.elapse(const Duration(seconds: 6));
        trk.forget(); // وآخراً
        unawaited(h.c.session.end(SessionEndReason.loggedOut));
        async.flushMicrotasks();
        unawaited(h.login('B'));
        async.flushMicrotasks();
        unawaited(trk.start());
        async.flushMicrotasks();
        here.move(1);
        async.flushMicrotasks();
        expect(trk.active, isTrue);
        expect(trk.pending, 1);
        wait.complete();
        async.flushMicrotasks();
        expect(trk.active, isTrue, reason: 'رد A أوقف تتبع B وأسقط نقاطه');
        expect(trk.pending, 1);
        trk.forget();
      });
    });

    test('B5 مخطط A لا يبقى لـB', () async {
      final h = H();
      await h.login('A');
      h.t
        ..onData('GET schema', schemaPayload())
        ..onData('POST auth/logout', {});
      await h.c.modules.schema();
      await h.c.signOut();
      await h.login('B');
      expect(h.c.modules.lastSchema, isNull);
    });
  });

  group('C الخروج نفسه', () {
    test('C1 خروج A البطيء لا يُخرج B الذي دخل أثناءه', () async {
      final h = H();
      await h.login('A');
      final wait = Completer<void>();
      h.net.late_ = (r) =>
          r.url.path.endsWith('auth/logout') ? wait.future : null;
      h.t
        ..onData('POST auth/logout', {})
        ..on('GET home', (_) => apiError('SESSION_REVOKED', 401))
        ..onData('GET bootstrap', boot('B'));
      final out = h.c.signOut();
      await settle();
      // نفذ الخروج خادمياً، فأي استطلاع لـA يُرد «أُبطلت»: شاشة الدخول.
      await expectLater(h.c.api.getData('home'), throwsA(isA<ApiException>()));
      await settle();
      await h.login('B');
      await h.c.account.loadBootstrap();
      wait.complete();
      await out;
      await settle();
      expect(h.c.session.accessToken, 'acc_B', reason: 'أُخرج B');
      expect(h.c.account.user?.id, 'B');
    });

    test(
      'C1ب أُبطلت أثناء إلغاء الدفع ودخل B: لا يُنهى B على الخادم',
      () async {
        final h = H(push: FakePushProvider(token: 'fcm-1'));
        await h.login('A');
        final wait = Completer<void>();
        h.t
          ..onData('POST push/register', {})
          ..onData('POST push/unregister', {})
          ..onData('POST auth/logout', {})
          ..on('GET home', (_) => apiError('SESSION_REVOKED', 401));
        await h.c.push.registerIfPossible(platform: 'ios');
        h.net.late_ = (r) =>
            r.url.path.endsWith('push/unregister') ? wait.future : null;
        final out = h.c.signOut();
        await settle();
        await expectLater(
          h.c.api.getData('home'),
          throwsA(isA<ApiException>()),
        );
        await settle();
        await h.login('B');
        wait.complete();
        await out;
        expect(h.t.sent('POST auth/logout'), isEmpty);
        expect(h.c.session.accessToken, 'acc_B');
        expect(h.store.values['lynomia.session'], contains('ref_B'));
      },
    );

    test('C4 خرج ودخل B والمخزن بطيء: يبقى زوج B', () async {
      final store = SlowStore();
      final h = H(store: store);
      await h.login('A');
      store.writing = Completer();
      h.t.onData(
        'POST auth/refresh',
        sessionPayload(access: 'acc_A2', refresh: 'ref_A2'),
      );
      unawaited(h.c.session.refreshNow().catchError((Object _) {}));
      await settle();
      unawaited(h.c.session.end(SessionEndReason.loggedOut));
      final b = h.login('B');
      await settle();
      store.writing!.complete();
      await b;
      await settle();
      expect(h.c.session.accessToken, 'acc_B');
      expect(store.values['lynomia.session'], contains('ref_B'));
    });

    test('C2 الخادم لا يرد: رموزه تزول من الجهاز خلال 30 ثانية', () {
      fakeAsync((async) {
        final h = H(push: FakePushProvider(token: 'fcm-1'));
        unawaited(h.login('A'));
        async.flushMicrotasks();
        h.t
          ..onData('POST push/register', {})
          ..onData('POST push/unregister', {})
          ..onData('POST auth/logout', {});
        unawaited(h.c.push.registerIfPossible(platform: 'ios'));
        async.flushMicrotasks();
        h.net.late_ = (_) => Completer<void>().future;
        unawaited(h.c.signOut());
        async.elapse(const Duration(seconds: 30));
        expect(h.store.values['lynomia.session'], isNull);
      });
    });

    test('C3 تعذر محو الخبيئة لا يُبقي الجلسة', () async {
      final h = H();
      await h.login('A');
      h.t.onData('POST auth/logout', {});
      await h.c.cache.write('x', {'a': 1});
      await IOOverrides.runZoned(
        () => h.c.signOut().then<void>((_) {}, onError: (_) {}),
        createDirectory: (p) => _Stuck(p),
      );
      expect(h.c.session.hasSession, isFalse);
      expect(h.store.values['lynomia.session'], isNull);
    });
  });

  group('D كتابة أُعيدت', () {
    test('D1 انقطع الرد ثم خُنقت الإعادة: الضغطة التالية بمفتاحها', () async {
      final h = H();
      await h.login('A');
      var n = 0;
      h.t.on('POST tasks', (r) {
        n++;
        // الأولى نُفذت وضاع ردها، وإعادتاها خُنقتا قبل أن يُقرأ مفتاحهما.
        if (n == 1) throw http.ClientException('انقطع');
        if (n <= 3) return apiError('RATE_LIMITED', 429);
        return okData({'id': 't'});
      });
      await expectLater(
        h.c.api.sendOnce('POST', 'tasks', body: {'title': 'x'}),
        throwsA(isA<ApiException>()),
      );
      await h.c.api.sendOnce('POST', 'tasks', body: {'title': 'x'});
      final keys = {
        for (final r in h.t.sent('POST tasks')) r.headers['Idempotency-Key'],
      };
      expect(keys, hasLength(1), reason: 'مفتاح جديد لكتابة قد نُفذت');
    });

    test('D2 كتابة بدأت في شركة لا تُعاد في غيرها', () async {
      final h = H();
      await h.login('A');
      h.c.viewContext.setCompany('c-1');
      var n = 0;
      h.t.on('POST inventory/sessions', (r) {
        if (++n == 1) {
          h.c.viewContext.setCompany('c-2'); // بدّل والرد لم يصل
          throw http.ClientException('انقطع');
        }
        return okData({'id': 't'});
      });
      await h.c.api.sendOnce('POST', 'inventory/sessions');
      expect(
        {for (final r in h.net.sent) r.headers['X-Lynomia-Company']},
        {'c-1'},
      );
    });
  });

  test('D3 لم يُفتح الاتصال أصلاً: لا يُقال إنه قد يكون حُفظ', () async {
    final h = H();
    await h.login('A');
    Future<NetworkException> lost(String why) async {
      h.t.on('POST tasks', (_) => throw http.ClientException(why));
      try {
        await h.c.api.sendOnce('POST', 'tasks', body: {'title': why});
      } on NetworkException catch (e) {
        return e;
      }
      fail('لم يُرم');
    }

    expect(
      (await lost("Failed host lookup: 'hub.test.local'")).maybeDone,
      isFalse,
    );
    expect(
      (await lost('Connection closed before full header')).maybeDone,
      isTrue,
    );
  });

  test('E1 خرج بلا شبكة: إشعار A لا يُعرض بعده', () async {
    final h = H(push: FakePushProvider(token: 'fcm-1'));
    await h.login('A');
    h.t.onData('POST push/register', {});
    await h.c.push.registerIfPossible(platform: 'ios');
    h.t
      ..on('POST push/unregister', (_) => throw http.ClientException('x'))
      ..on('POST auth/logout', (_) => throw http.ClientException('x'));
    await h.c.signOut();
    final shown = <Object>[];
    h.c.pushCoordinator.banners.listen(shown.add);
    h.c.pushCoordinator.onForeground(
      const PushMessage(title: 'لـA', body: 'سر A', data: {'unread': '9'}),
    );
    await settle();
    expect(shown, isEmpty);
  });
}

class _Stuck implements Directory {
  _Stuck(this.path);
  @override
  final String path;
  @override
  Future<bool> exists() async => true;
  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async =>
      throw FileSystemException('Directory not empty', path);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
