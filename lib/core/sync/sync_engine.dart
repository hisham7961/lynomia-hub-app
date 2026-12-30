/// محرك المزامنة التزايدية (§60–§66) — يطيع `sync_class` الخادمي ولا يتجاوزه.
///
/// لكل وحدة قابلة للتخبئة: مؤشر keyset معتم + سجلات بنسخها + شواهد حذف،
/// معزولة بنيوياً بمفتاح `(user, company, client, module)` — مؤشر شركة لا
/// يخدم أخرى أبداً (§64). تغير `sync_version` ⇒ إعادة مزامنة كاملة من الصفر.
/// `SENSITIVE_NO_PERSIST`/`ONLINE_ONLY`/`NOT_APPLICABLE` لا تُكتب إطلاقاً —
/// وتُمحى بقاياها إن وُجدت (ترقية تصنيف خادمية).
library;

import '../api/api_client.dart';
import '../api/view_context.dart';
import '../errors/api_exception.dart';
import '../storage/encrypted_cache.dart';

class SyncResult {
  const SyncResult({
    required this.module,
    required this.syncClass,
    required this.cacheable,
    this.recordCount = 0,
    this.fullResync = false,
  });

  final String module;
  final String syncClass;
  final bool cacheable;
  final int recordCount;
  final bool fullResync;
}

/// تغير المستخدم أو السياق أثناء الدورة — تُترك بلا أثر.
class SyncAborted implements Exception {
  const SyncAborted();
}

class SyncEngine {
  SyncEngine({
    required this.api,
    required this.cache,
    required this.viewContext,
    required this.userIdOf,
    this.now = DateTime.now,
  });

  final ApiClient api;
  final EncryptedJsonCache cache;
  final ViewContext viewContext;

  /// هوية المستخدم الحالية — تدخل مفتاح العزل (§64).
  final String Function() userIdOf;
  final DateTime Function() now;

  String _ns(String module) =>
      'sync_u_${userIdOf()}_${viewContext.cacheKey}_$module';

  /// بصمة المستخدم والسياق — ما يتغير بتبديل شركة أو حساب.
  String get scopeKey => '${userIdOf()}|${viewContext.cacheKey}';

  static const _pageLimit = 200;

  /// سقف صفحات الدورة الواحدة: وحدة ضخمة تُكمل في الدورات التالية من مؤشرها.
  static const _maxPages = 25;

  /// عمر اللقطة قبل إعادة بنائها: المشي التزايدي لا يرى سجلاً خرج من نطاق
  /// المستخدم ولا حقلاً حُجب عنه، فلا يبقى أثره أكثر من هذا.
  static const _maxAge = Duration(hours: 24);

  /// مزامنة وحدة واحدة حتى نفاد الصفحات (أو أول صفحة فقط عند [singlePage]).
  ///
  /// تُكتب اللقطة مرة في آخر الدورة؛ وانقطاعٌ في وسطها يحفظ ما اكتمل، إلا في
  /// إعادة البناء فتبقى اللقطة السابقة كما هي.
  Future<SyncResult> syncModule(
    String module, {
    bool singlePage = false,
  }) async {
    // النطاق يُثبَّت أول الدورة: خروج أو تبديل شركة في وسطها لا يكتب بيانات
    // نطاق في مساحة غيره، بل يُسقط الدورة.
    final scope = scopeKey;
    final ns = _ns(module);
    void sameScope() {
      if (scopeKey != scope) throw const SyncAborted();
    }

    final old = await cache.read(ns) ?? const <String, dynamic>{};
    final builtAt = DateTime.tryParse(old['built_at']?.toString() ?? '');
    // بلا شواهد حذف: الغياب إسقاط، فلا يصح إلا بناء كامل كل دورة (§65).
    var rebuild =
        old['records'] is! Map ||
        (old['has_tombstones'] != true && old['complete'] == true) ||
        builtAt == null ||
        now().toUtc().difference(builtAt) > _maxAge;
    var state = rebuild ? <String, dynamic>{} : {...old};
    var records = (state['records'] as Map?)?.cast<String, dynamic>() ?? {};
    var fullResync = false;
    var syncClass = 'ONLINE_ONLY';
    var pages = 0;

    Future<void> save() async {
      sameScope();
      await cache.write(ns, {
        ...state,
        'records': records,
      }, syncClass: syncClass);
      // خروج وقع أثناء الكتابة مسح ما قبلها — فلا يبقى ما بعدها.
      if (scopeKey != scope) {
        await cache.delete(ns);
        throw const SyncAborted();
      }
    }

    while (true) {
      final Map<String, dynamic> data;
      try {
        data = await api.getData(
          'sync/$module',
          query: {
            'limit': '$_pageLimit',
            'cursor': ?(state['cursor'] as String?),
          },
        );
      } on ApiException catch (e) {
        if (e.code == ApiErrorCode.forbidden ||
            e.code == ApiErrorCode.resourceNotFound) {
          await cache.delete(ns); // سُحبت الصلاحية ⇒ لا أثر
        }
        rethrow;
      } on NetworkException {
        if (pages > 0 && !rebuild) await save();
        rethrow;
      }
      sameScope();
      syncClass = data['sync_class']?.toString() ?? 'ONLINE_ONLY';

      if (data['cacheable'] != true || !isCacheableClass(syncClass)) {
        // سياسة صادقة بلا سجلات — ولا أثر قديماً على القرص (§61 §62). ودفاع
        // في العمق: صنف غير `CACHEABLE_*` لا يُكتب ولو ادّعى الرد `cacheable`.
        await cache.delete(ns);
        return SyncResult(
          module: module,
          syncClass: syncClass,
          cacheable: false,
        );
      }

      final serverVersion = data['sync_version']?.toString();
      final storedVersion = state['sync_version'];
      if (storedVersion != null && serverVersion != storedVersion) {
        // المخطط تبدل ⇒ إعادة كاملة من الصفر (§61).
        state = {'sync_version': serverVersion};
        records = {};
        rebuild = fullResync = true;
        continue;
      }

      for (final rec in (data['records'] as List? ?? const [])) {
        if (rec is! Map) continue;
        final id = rec['id']?.toString();
        if (id == null) continue;
        // الأحدث تعديلاً في الآخر — والقراءة تعكس الترتيب.
        records
          ..remove(id)
          ..[id] = rec.cast<String, dynamic>();
      }
      for (final tomb in (data['tombstones'] as List? ?? const [])) {
        if (tomb is Map) records.remove(tomb['id']?.toString()); // §65
      }

      pages++;
      final done = data['has_more'] != true;
      final at = now().toUtc().toIso8601String();
      state = {
        'cursor': data['next_cursor']?.toString() ?? state['cursor'],
        'sync_version': serverVersion,
        'conflict_token': data['conflict_token'] == true,
        'has_tombstones': data['has_tombstones'] == true,
        'built_at': state['built_at'] ?? at,
        'complete': done,
        // وقت اللقطة المعروض للمستخدم: آخر دورة **اكتملت**.
        'synced_at': done ? at : state['synced_at'],
      };
      if (done || singlePage || pages >= _maxPages) {
        await save();
        return SyncResult(
          module: module,
          syncClass: syncClass,
          cacheable: true,
          recordCount: records.length,
          fullResync: fullResync,
        );
      }
    }
  }

  /// قراءة اللقطة المخبأة (قد تكون بائتة — تُعلَّم واجهةً بحالتها §83).
  Future<CachedModule?> readCached(String module) async {
    final state = await cache.read(_ns(module));
    if (state == null) return null;
    return CachedModule(
      records: ((state['records'] as Map?)?.values ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList()
          .reversed
          .toList(),
      syncedAt: DateTime.tryParse(state['synced_at']?.toString() ?? ''),
      conflictToken: state['conflict_token'] == true,
    );
  }

  /// محو أثر وحدةٍ في السياق الحالي (صنفها صار غير قابل للتخبئة).
  Future<void> purgeModule(String module) => cache.delete(_ns(module));

  /// هل للوحدة أثرٌ على القرص في السياق الحالي؟ (لاختبارات إثبات عدم الهبوط)
  Future<bool> hasDiskTrace(String module) => cache.existsOnDisk(_ns(module));

  /// إسقاط خبيئة السياق الحالي كله (تبديل سياق §43 أو خروج §39).
  Future<void> purgeCurrentUser() =>
      cache.deleteByPrefix('sync_u_${userIdOf()}_');
}

/// الأصناف القابلة للتخبئة حصراً `CACHEABLE_*` (§60) — وما عداها لا يلمس القرص.
bool isCacheableClass(String syncClass) =>
    syncClass.startsWith('CACHEABLE') &&
    !EncryptedJsonCache.forbiddenClasses.contains(syncClass);

class CachedModule {
  const CachedModule({
    required this.records,
    this.syncedAt,
    this.conflictToken = false,
  });

  final List<Map<String, dynamic>> records;
  final DateTime? syncedAt;
  final bool conflictToken;
}
