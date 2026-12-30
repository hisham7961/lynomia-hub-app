/// ما أثبتته المراجعة المستقلة (تتمة): الموقع والتتبع والصفحات والجرد.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../fakes/fakes.dart';
import '../widget/screens_test.dart' show openAt;

Finder _button(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle(const Duration(seconds: 5));
}

class _Geo extends GeolocatorPlatform {
  final points = StreamController<Position>.broadcast();

  static Position at(int i) => Position(
    latitude: 29 + i / 1000,
    longitude: 48,
    timestamp: DateTime.utc(2026, 1, 1, 0, i),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async => throw const LocationServiceDisabledException();

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) =>
      points.stream;
}

void main() {
  testWidgets('الجرد: الإجمالي من شكل الخادم (session.total) لا صفر', (
    tester,
  ) async {
    await openAt(
      tester,
      '/inventory/s1',
      wire: (t) => t.onData('GET inventory/sessions/s1', {
        'session': {
          'id': 's1',
          'open': true,
          'counts': {'موجود': 1, 'معلّق': 2},
          'total': 3,
          'scans_total': 1,
        },
        'items': <dynamic>[],
        'page': 1,
        'last_page': 1,
        'items_total': 3,
        'scans': <dynamic>[],
        'can': {'scan': true},
      }),
    );
    expect(find.text('عُثر على 1 من 3'), findsOneWidget);
  });

  testWidgets('الحضور: تعطل الموقع يُقال للمستخدم ولا يُرمى', (tester) async {
    GeolocatorPlatform.instance = _Geo();
    final h = await openAt(
      tester,
      '/workday',
      wire: (t) => t
        ..onData('GET attendance/today', {
          'date': '2026-01-05',
          'employee': {'id': 'e1', 'name': 'سارة'},
          'attendance': null,
          'state': 'none',
          'can': {'check_in': true, 'check_out': false},
          'modes': <dynamic>[],
          'location': {'recorded_by_server': true},
        })
        ..onData('GET work/today', {
          'compliance': <String, dynamic>{},
          'entries': <dynamic>[],
        })
        ..onData('POST attendance/check-in', {'ok': true}),
    );
    await _tap(tester, find.text('إرفاق موقعي مع التسجيل'));
    await _tap(tester, _button('تسجيل الحضور'));
    expect(tester.takeException(), isNull);
    expect(h.transport.requests, isNotEmpty);
  });

  testWidgets('القائمة: فشل صفحة لا يقفز فوقها', (tester) async {
    var down = true;
    final h = await openAt(
      tester,
      '/m/tasks',
      wire: (t) => t.on('GET tasks', (r) {
        final p = int.parse(r.url.queryParameters['page'] ?? '1');
        if (p == 2 && down) throw http.ClientException('قطع', r.url);
        return okList(
          [
            for (var i = 0; i < 25; i++)
              {'id': 'p$p-$i', 'title': 'مهمة $p-$i', 'status': 'جارية'},
          ],
          total: 75,
          page: p,
          lastPage: 3,
          hasMore: p < 3,
        );
      }),
    );
    Future<void> down1() async {
      await tester.drag(find.byType(ListView).last, const Offset(0, -6000));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    // قراءة الخبيئة بعد الفشل قرصية — تحتاج زمناً حقيقياً.
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await down1();
    await settle();
    down = false;
    await tester.drag(find.byType(ListView).last, const Offset(0, 300));
    await settle();
    await down1();
    await settle();
    final pages = [
      for (final r in h.transport.sent('GET tasks'))
        int.parse(r.url.queryParameters['page'] ?? '1'),
    ];
    // ثلاث محاولات فاشلة للثانية، ثم يجب أن تُطلب الثانية نفسها لا الثالثة.
    expect(pages.take(4), [1, 2, 2, 2]);
    expect(pages[4], 2, reason: '$pages');
  });

  testWidgets('التتبع: دفعة ضاع ردها تُعاد كما هي بمفتاحها', (tester) async {
    final geo = _Geo();
    GeolocatorPlatform.instance = geo;
    var down = true;
    final h = await openAt(
      tester,
      '/tracking',
      wire: (t) => t
        ..onData('POST tracking/start', {'session': 'k1'})
        ..on('POST tracking/k1/points', (r) {
          if (down) throw http.ClientException('ضاع الرد', r.url);
          return okData({'accepted': 1});
        }),
    );
    await _tap(tester, find.byType(CheckboxListTile));
    await _tap(tester, _button('بدء التتبع'));
    for (var i = 0; i < 20; i++) {
      geo.points.add(_Geo.at(i));
    }
    await tester.pump(const Duration(seconds: 10));
    geo.points.add(_Geo.at(20));
    down = false;
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 31));
    }
    final sent = h.transport.sent('POST tracking/k1/points');
    String key(RecordedRequest r) => {
      for (final e in r.headers.entries) e.key.toLowerCase(): e.value,
    }['idempotency-key']!;
    int size(RecordedRequest r) => (r.jsonBody['points'] as List).length;
    await tester.pumpWidget(const SizedBox());
    expect(
      {for (final r in sent.where((r) => size(r) == 20)) key(r)}.length,
      1,
    );
    expect(sent.map(size).toSet(), {20, 1});
    expect(key(sent.last), isNot(key(sent.first)));
  });

  testWidgets('التتبع: دفعات متداخلة لا تُسقط نقطة', (tester) async {
    final geo = _Geo();
    GeolocatorPlatform.instance = geo;
    final h = await openAt(
      tester,
      '/tracking',
      wire: (t) => t
        ..onData('POST tracking/start', {'session': 'k1'})
        ..onData('POST tracking/k1/points', {'accepted': 1}),
    );
    await _tap(tester, find.byType(CheckboxListTile));
    await _tap(tester, _button('بدء التتبع'));
    for (var i = 0; i < 60; i++) {
      geo.points.add(_Geo.at(i));
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 31));
    final sent = <String>[
      for (final r in h.transport.sent('POST tracking/k1/points'))
        for (final p in r.jsonBody['points'] as List)
          (p as Map)['op'] as String,
    ];
    await tester.pumpWidget(const SizedBox());
    expect(sent.toSet().length, 60, reason: 'وصلت ${sent.toSet().length}');
    expect(sent.length, 60, reason: 'أُرسلت ${sent.length} لستين نقطة');
  });
}
