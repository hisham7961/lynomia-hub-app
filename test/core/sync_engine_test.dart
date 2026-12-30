/// اختبارات المزامنة (§110) — مؤشر، شواهد حذف، عزل سياق، سياسة حساسة، إعادة كاملة.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lynomia_hub_app/core/errors/api_exception.dart';
import 'package:lynomia_hub_app/core/sync/sync_engine.dart';

import '../fakes/fakes.dart';

void main() {
  late TestHarness h;

  setUp(() async {
    h = TestHarness.create();
    await h.seedSession();
    h.container.account.user = null;
  });

  tearDown(() => h.dispose());

  Map<String, dynamic> syncPage({
    List<Map<String, dynamic>> records = const [],
    List<Map<String, dynamic>> tombstones = const [],
    String? nextCursor,
    bool hasMore = false,
    String syncVersion = 'v1',
    String syncClass = 'CACHEABLE_INCREMENTAL',
    bool cacheable = true,
  }) => {
    'module': 'tasks',
    'sync_class': syncClass,
    'cacheable': cacheable,
    'conflict_token': true,
    'records': records,
    'tombstones': tombstones,
    'has_tombstones': true,
    'next_cursor': nextCursor,
    'has_more': hasMore,
    'sync_version': syncVersion,
    'server_time': DateTime.now().toUtc().toIso8601String(),
  };

  test('مزامنة تزايدية بمؤشر: صفحتان بلا فقد، والمؤشر يثبت', () async {
    var call = 0;
    h.transport.on('GET sync/tasks', (req) {
      call++;
      if (call == 1) {
        expect(req.url.queryParameters.containsKey('cursor'), isFalse);
        return okData(
          syncPage(
            records: [
              {'id': 'a', 'title': 'أولى', 'version': 1},
              {'id': 'b', 'title': 'ثانية', 'version': 2},
            ],
            nextCursor: 'cur-1',
            hasMore: true,
          ),
        );
      }
      expect(req.url.queryParameters['cursor'], 'cur-1');
      return okData(
        syncPage(
          records: [
            {'id': 'c', 'title': 'ثالثة', 'version': 1},
          ],
          nextCursor: 'cur-2',
        ),
      );
    });

    final result = await h.container.sync.syncModule('tasks');
    expect(result.cacheable, isTrue);
    expect(result.recordCount, 3);

    final cached = await h.container.sync.readCached('tasks');
    expect(cached!.records.map((r) => r['id']), containsAll(['a', 'b', 'c']));
    expect(cached.conflictToken, isTrue);
  });

  test('شواهد الحذف تسقط السجل من الخبيئة (§65)', () async {
    var call = 0;
    h.transport.on('GET sync/tasks', (_) {
      call++;
      return call == 1
          ? okData(
              syncPage(
                records: [
                  {'id': 'a', 'title': 'حية', 'version': 1},
                  {'id': 'b', 'title': 'ستحذف', 'version': 1},
                ],
                nextCursor: 'c1',
              ),
            )
          : okData(
              syncPage(
                tombstones: [
                  {'id': 'b', 'deleted_at': '2026-09-08T00:00:00Z'},
                ],
                nextCursor: 'c2',
              ),
            );
    });

    await h.container.sync.syncModule('tasks');
    await h.container.sync.syncModule('tasks');

    final cached = await h.container.sync.readCached('tasks');
    expect(cached!.records.map((r) => r['id']), ['a']);
  });

  test('تغير sync_version ⇒ إعادة مزامنة كاملة من الصفر (§61)', () async {
    var call = 0;
    h.transport.on('GET sync/tasks', (req) {
      call++;
      if (call == 1) {
        return okData(
          syncPage(
            records: [
              {'id': 'old', 'title': 'قديمة', 'version': 1},
            ],
            nextCursor: 'c1',
          ),
        );
      }
      // النسخة تغيرت — الرد الأول بالنسخة الجديدة، ثم صفحة البداية
      if (req.url.queryParameters.containsKey('cursor') && call == 2) {
        return okData(
          syncPage(
            syncVersion: 'v2',
            records: [
              {'id': 'ignored', 'title': 'x', 'version': 1},
            ],
          ),
        );
      }
      return okData(
        syncPage(
          syncVersion: 'v2',
          records: [
            {'id': 'fresh', 'title': 'جديدة', 'version': 1},
          ],
        ),
      );
    });

    await h.container.sync.syncModule('tasks');
    final second = await h.container.sync.syncModule('tasks');

    expect(second.fullResync, isTrue);
    final cached = await h.container.sync.readCached('tasks');
    expect(cached!.records.map((r) => r['id']), [
      'fresh',
    ], reason: 'السجلات القديمة صفّرت مع النسخة الجديدة');
  });

  test('SENSITIVE_NO_PERSIST: لا سجل يبث ولا أثر يبقى (§62 §111)', () async {
    // أولاً وحدة كانت مخبأة ثم صارت حساسة — البقايا تمحى.
    h.transport.on(
      'GET sync/vault',
      (_) => okData(
        syncPage(
          syncClass: 'SENSITIVE_NO_PERSIST',
          cacheable: false,
          records: [],
        ),
      ),
    );

    final result = await h.container.sync.syncModule('vault');
    expect(result.cacheable, isFalse);
    expect(result.syncClass, 'SENSITIVE_NO_PERSIST');
    expect(
      await h.container.cache.existsOnDisk('sync_u_-_c_-_k_-_vault'),
      isFalse,
    );
    expect(await h.container.sync.readCached('vault'), isNull);
  });

  test('عزل السياق: مؤشر شركة لا يخدم أخرى (§64 §107)', () async {
    h.transport.on('GET sync/tasks', (req) {
      final company = req.headers['X-Lynomia-Company'];
      return okData(
        syncPage(
          records: [
            {'id': 'rec-${company ?? 'all'}', 'title': 'x', 'version': 1},
          ],
        ),
      );
    });

    h.container.viewContext.setCompany('A');
    await h.container.sync.syncModule('tasks');
    h.container.viewContext.setCompany('B');
    await h.container.sync.syncModule('tasks');

    final cachedB = await h.container.sync.readCached('tasks');
    expect(cachedB!.records.single['id'], 'rec-B');

    h.container.viewContext.setCompany('A');
    final cachedA = await h.container.sync.readCached('tasks');
    expect(
      cachedA!.records.single['id'],
      'rec-A',
      reason: 'كل سياق بخبيئته — لا تسرب عبر الشركات',
    );
  });

  Map<String, dynamic> one(String id) => {'id': id, 'title': id, 'version': 1};
  Future<List<Object?>?> ids() async =>
      (await h.container.sync.readCached('tasks'))?.records
          .map((r) => r['id'])
          .toList();

  test(
    'تبديل الشركة أثناء الدورة يُسقطها: لا أثر في أي من المساحتين',
    () async {
      h.container.viewContext.setCompany('A');
      h.transport.on('GET sync/tasks', (_) {
        h.container.viewContext.setCompany('B');
        return okData(syncPage(records: [one('rec-A')], nextCursor: 'c1'));
      });
      await expectLater(
        h.container.sync.syncModule('tasks'),
        throwsA(isA<SyncAborted>()),
      );
      expect(await ids(), isNull);
      h.container.viewContext.setCompany('A');
      expect(await ids(), isNull);
    },
  );

  test('الخروج أثناء الدورة لا يترك ملفاً على القرص', () async {
    h.transport.onData('GET bootstrap', bootstrapPayload());
    await h.container.account.loadBootstrap();
    h.transport.on('GET sync/tasks', (_) {
      unawaited(h.container.account.clearOnLogout());
      return okData(syncPage(records: [one('a')]));
    });
    await expectLater(
      h.container.sync.syncModule('tasks'),
      throwsA(isA<SyncAborted>()),
    );
    final dir = Directory('${h.tempDir.path}/cache');
    expect(dir.existsSync() ? dir.listSync() : const [], isEmpty);
  });

  test('انقطاع في وسط دورة تزايدية يحفظ ما اكتمل ويُكمل من مؤشره', () async {
    final cursors = <String?>[];
    var offline = false;
    h.transport.on('GET sync/tasks', (req) {
      final cursor = req.url.queryParameters['cursor'];
      cursors.add(cursor);
      if (offline && cursor == 'c2') throw http.ClientException('x');
      return okData(switch (cursor) {
        null => syncPage(records: [one('a')], nextCursor: 'c1'),
        'c1' => syncPage(records: [one('b')], nextCursor: 'c2', hasMore: true),
        _ => syncPage(records: [one('c')], nextCursor: 'c3'),
      });
    });
    await h.container.sync.syncModule('tasks');
    offline = true;
    await expectLater(
      h.container.sync.syncModule('tasks'),
      throwsA(isA<NetworkException>()),
    );
    expect(await ids(), unorderedEquals(['a', 'b']));
    offline = false;
    cursors.clear();
    await h.container.sync.syncModule('tasks');
    expect(cursors, ['c2']);
    expect(await ids(), unorderedEquals(['a', 'b', 'c']));
  });

  test('وحدة بلا شواهد حذف تُبنى كاملة كل مرة، فالمحذوف يختفي', () async {
    var records = [one('a'), one('b')];
    h.transport.on('GET sync/tasks', (req) {
      expect(req.url.queryParameters.containsKey('cursor'), isFalse);
      return okData({
        ...syncPage(records: records, nextCursor: 'c1'),
        'has_tombstones': false,
      });
    });
    await h.container.sync.syncModule('tasks');
    records = [one('a')];
    await h.container.sync.syncModule('tasks');
    expect(await ids(), ['a']);
  });

  test('لقطة عمرها يوم تُبنى من جديد: ما خرج من النطاق لا يبقى', () async {
    var clock = DateTime(2026, 9, 1);
    final engine = SyncEngine(
      api: h.container.api,
      cache: h.container.cache,
      viewContext: h.container.viewContext,
      userIdOf: () => 'u1',
      now: () => clock,
    );
    var records = [one('a'), one('b')];
    h.transport.on(
      'GET sync/tasks',
      (req) => okData(
        syncPage(
          records: req.url.queryParameters.containsKey('cursor') ? [] : records,
          nextCursor: 'c1',
        ),
      ),
    );
    Future<int> count() async =>
        (await engine.readCached('tasks'))!.records.length;
    await engine.syncModule('tasks');
    records = [one('a')];
    clock = clock.add(const Duration(hours: 1));
    await engine.syncModule('tasks');
    expect(await count(), 2);
    clock = clock.add(const Duration(hours: 25));
    await engine.syncModule('tasks');
    expect(await count(), 1);
  });

  test('سحب الصلاحية (403) يمحو الأثر', () async {
    h.transport.onData('GET sync/tasks', syncPage(records: [one('a')]));
    await h.container.sync.syncModule('tasks');
    h.transport.on('GET sync/tasks', (_) => apiError('FORBIDDEN', 403));
    await expectLater(
      h.container.sync.syncModule('tasks'),
      throwsA(isA<ApiException>()),
    );
    expect(await h.container.sync.hasDiskTrace('tasks'), isFalse);
  });
}
