/// جلسة التتبع: لا نقطة تضيع ولا تتكرر، ولا جمع خارج الشاشة.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/core/errors/api_exception.dart';
import 'package:lynomia_hub_app/features/tracking/tracking_session.dart';

import '../fakes/fakes.dart';
import '../widget/screens_test.dart' show openAt;

/// خادم يثبت كما يثبت الحقيقي: مفتاح يعاد رده، و`op` فريد في الجلسة.
class _Server {
  _Server(this.h) {
    h.transport
      ..on('POST tracking/start', (r) {
        expect(r.jsonBody['consent'], isTrue);
        return rawJson({'session': 's1', 'status': 'نشطة'}, 201);
      })
      ..on('POST tracking/s1/points', (r) {
        final key = r.headers['Idempotency-Key']!;
        final points = (r.jsonBody['points'] as List).cast<Map>();
        batches.add((key: key, ops: [for (final p in points) p['op']]));
        if (down) throw http.ClientException('offline');
        if (closed) {
          return rawJson({'saved': 0, 'skipped': 1, 'reason': 'غير نشطة'});
        }
        final before = replies[key];
        if (before != null) {
          if (loseReply) throw http.ClientException('timeout');
          return rawJson(before);
        }
        final fresh = [
          for (final p in points)
            if (p['op'] != null && ops.add('${p['op']}')) p,
        ].length;
        replies[key] = {'saved': fresh, 'skipped': points.length - fresh};
        // نُفذت وضاع الرد: أخطر حالات التكرار.
        if (loseReply) throw http.ClientException('timeout');
        return rawJson(replies[key]!);
      })
      ..on('POST tracking/s1/end', (_) {
        if (down) throw http.ClientException('offline');
        ended++;
        return rawJson({'session': 's1', 'status': 'منتهية'});
      });
  }

  final TestHarness h;
  final Set<String> ops = {};
  final Map<String, Map<String, dynamic>> replies = {};
  final List<({String key, List<Object?> ops})> batches = [];
  bool down = false, loseReply = false, closed = false;
  int ended = 0;
}

void main() {
  late TestHarness h;
  late FakeLocationSource place;
  late _Server server;
  TrackingSession session() => h.container.trackingSession;

  setUp(() async {
    place = FakeLocationSource();
    h = TestHarness.create(location: place);
    await h.seedSession();
    server = _Server(h);
  });
  tearDown(() => h.dispose());

  Future<void> walk(int from, int to) async {
    for (var i = from; i < to; i++) {
      place.move(i);
    }
    await pumpEventQueue();
  }

  test('رد ضائع: الدفعة تعاد بمفتاحها ونقاطها، ولا نقطة تتكرر', () async {
    await session().start();
    await walk(0, 3);
    server.loseReply = true;
    await expectLater(session().flush(), throwsA(isA<NetworkException>()));
    expect(session().pending, 3);

    // نقاط جديدة لا تدخل الدفعة المتجمدة.
    await walk(3, 5);
    server.loseReply = false;
    await session().flush();

    final keys = {for (final b in server.batches) b.key};
    expect(keys, hasLength(2));
    final first = server.batches.first;
    for (final b in server.batches.where((b) => b.key == first.key)) {
      expect(b.ops, first.ops);
    }
    expect(server.ops, hasLength(5));
    expect(session().saved, 5);
    expect(session().pending, 0);
    session().forget();
  });

  test('إرسالان معاً = إرسال واحد، وما جُمع أثناءه يتبعه', () async {
    await session().start();
    await walk(0, 4);
    final a = session().flush();
    final b = session().flush();
    place.move(4);
    await Future.wait([a, b]);
    await session().flush();
    expect(server.batches.expand((b) => b.ops).toSet(), hasLength(5));
    expect(server.batches.expand((b) => b.ops), hasLength(5));
    expect(session().saved, 5);
    session().forget();
  });

  test('عشرون نقطة تُرسل وحدها دون انتظار المؤقت', () async {
    await session().start();
    await walk(0, 20);
    await pumpEventQueue();
    expect(session().saved, 20);
    session().forget();
  });

  test('إنهاء دون اتصال يوقف الجمع ويبقي النقاط، والإعادة تكمله', () async {
    await session().start();
    await walk(0, 3);
    server.down = true;
    await expectLater(session().end(), throwsA(isA<NetworkException>()));
    expect(place.listening, isFalse);
    expect(session().active, isTrue);
    expect(session().pending, 3);
    session().resume();
    expect(session().collecting, isFalse, reason: 'طُلب إنهاؤها');

    server.down = false;
    await session().end();
    expect(server.ops, hasLength(3));
    expect(server.ended, 1);
    expect(session().active, isFalse);
  });

  test('جلسة اليوم نفسها ثانية: المعرّفات لا تصطدم بما سبق', () async {
    await session().start();
    await walk(0, 2);
    await session().end();
    await session().start();
    await walk(2, 4);
    await session().end();
    expect(server.ops, hasLength(4));
  });

  test('جلسة أغلقها الخادم: يتوقف الجمع ويُقال', () async {
    await session().start();
    await walk(0, 1);
    server.closed = true;
    await session().flush();
    expect(session().active, isFalse);
    expect(session().closedByServer, isTrue);
    expect(place.listening, isFalse);
  });

  test('إذن مرفوض: لا جلسة على الخادم', () async {
    place.allowed = false;
    expect(await session().start(), isFalse);
    expect(h.transport.sent('POST tracking/start'), isEmpty);
  });

  test('الخروج من الحساب يرسل المعلق وينهي الجلسة', () async {
    h.transport.onData('POST auth/logout', {'revoked': true});
    await session().start();
    await walk(0, 2);
    await h.container.signOut();
    expect(server.ops, hasLength(2));
    expect(server.ended, 1);
    expect(session().active, isFalse);
    expect(place.listening, isFalse);
  });

  testWidgets('الشاشة: موافقة لكل جلسة، ومغادرتها توقف الجمع لا الجلسة', (
    tester,
  ) async {
    await openAt(tester, '/tracking', harness: h);
    final start = find.widgetWithText(FilledButton, 'بدء التتبع');
    expect(tester.widget<FilledButton>(start).onPressed, isNull);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.text('جلسة تتبع نشطة'), findsOneWidget);
    expect(place.listening, isTrue);

    place.lose();
    await tester.pumpAndSettle();
    expect(find.textContaining('تعذرت قراءة الموقع'), findsOneWidget);
    place.move(1);
    await tester.pumpAndSettle();
    expect(find.textContaining('تعذرت قراءة الموقع'), findsNothing);

    final router = GoRouter.of(tester.element(find.byType(Scaffold).last))
      ..pop();
    await tester.pumpAndSettle();
    expect(place.listening, isFalse);
    expect(session().active, isTrue);
    expect(session().saved, 1, reason: 'ما جُمع يُرسل عند المغادرة');

    unawaited(router.push('/tracking'));
    await tester.pumpAndSettle();
    expect(place.listening, isTrue);

    // إنهاء دون اتصال: السؤال صريح، والترك قرار صاحبه.
    place.move(2);
    await tester.pumpAndSettle();
    server.down = true;
    await tester.tap(find.text('إنهاء التتبع'));
    await tester.pumpAndSettle();
    expect(find.text('نقاط لم تُرسل: 1'), findsOneWidget);
    await tester.tap(find.text('الاحتفاظ بها'));
    await tester.pumpAndSettle();
    expect(session().pending, 1);

    server.down = false;
    await tester.tap(find.text('إنهاء التتبع'));
    await tester.pumpAndSettle();
    expect(session().active, isFalse);
    expect(server.ops, hasLength(2));
    // الموافقة لا تبقى للجلسة التالية.
    expect(tester.widget<FilledButton>(start).onPressed, isNull);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
