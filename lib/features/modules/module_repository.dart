/// محرك الوحدات العام (§19) — CRUD + إجراءات لأي وحدة يبثها المخطط.
///
/// وحدة جديدة على الخادم تظهر تلقائياً: المخطط يبثها، القوائم والنماذج تُبنى
/// منه، والإجراءات من `GET actions` — لا إصدار جوال جديد لمجرد الاكتشاف.
library;

import 'package:uuid/uuid.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_envelope.dart';
import 'module_schema.dart';

/// سجل عام: خريطة الحقول كما شكّلها الخادم لدور المستخدم.
class RecordData {
  const RecordData(this.fields, {this.refs = const {}});

  final Map<String, dynamic> fields;

  /// أسماء المراجع كما حلّها الخادم: `{حقل: {معرّف: اسم}}`.
  final Map<String, Map<String, String>> refs;

  String? refName(String field, String id) => refs[field]?[id];

  String get id => fields['id']?.toString() ?? '';

  /// نسخة القفل التفاؤلي (§57) — تُحفظ وتُبث `If-Match` عند الكتابة.
  int? get version => switch (fields['version']) {
    final int v => v,
    final String s => int.tryParse(s),
    _ => null,
  };

  Object? operator [](String key) => fields[key];

  /// اسم السجل: أول نص غير فارغ، ثم مرجع محلول أو خيار أو تاريخ يميزه (إجازة:
  /// «إجازة مرضية»). المعرف آخر ملجأ.
  String display(ModuleSchema schema) {
    for (final types in const [
      ['text'],
      ['ref', 'sel', 'date', 'dt'],
    ]) {
      for (final f in schema.fields) {
        if (!types.contains(f.type)) continue;
        final v = fields[f.key]?.toString() ?? '';
        final shown = f.type == 'ref' ? refName(f.key, v) ?? '' : v;
        if (shown.isNotEmpty) return shown;
      }
    }
    return id;
  }
}

class ActionSpec {
  const ActionSpec({
    required this.action,
    required this.label,
    this.to,
    this.requiresApproval = false,
    this.needs = const [],
  });

  factory ActionSpec.fromJson(Map<String, dynamic> j) => ActionSpec(
    action: j['action']?.toString() ?? '',
    label: j['label']?.toString() ?? '',
    to: j['to']?.toString(),
    requiresApproval: j['requires_approval'] == true,
    needs: (j['needs'] as List? ?? const []).map((e) => e.toString()).toList(),
  );

  final String action;
  final String label;

  /// حالة الانتقال لإجراء `status`.
  final String? to;

  /// تنفيذه سيصف طلب موافقة (§56).
  final bool requiresApproval;
  final List<String> needs;

  /// تمييز الهدام لواجهة التأكيد (§56) — الاستعادة ليست هدامة.
  bool get destructive => action == 'restore-version';
}

class ActionsEnvelope {
  const ActionsEnvelope({
    required this.module,
    required this.id,
    this.status,
    this.trashed = false,
    this.version,
    required this.actions,
  });

  factory ActionsEnvelope.fromJson(Map<String, dynamic> j) => ActionsEnvelope(
    module: j['module']?.toString() ?? '',
    id: j['id']?.toString() ?? '',
    status: j['status']?.toString(),
    trashed: j['trashed'] == true,
    version: switch (j['version']) {
      final int v => v,
      final String s => int.tryParse(s),
      _ => null,
    },
    actions: (j['actions'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => ActionSpec.fromJson(e.cast<String, dynamic>()))
        .toList(),
  );

  final String module;
  final String id;
  final String? status;
  final bool trashed;
  final int? version;
  final List<ActionSpec> actions;
}

class ModuleRepository {
  ModuleRepository(this.api);

  final ApiClient api;

  SchemaSnapshot? _schema;
  String? _schemaEtag;

  /// `GET schema` (ETag/304) — تُخبأ اللقطة في الذاكرة لعمر الجلسة (§93).
  Future<SchemaSnapshot> schema({bool force = false}) async {
    final resp = await api.send(
      ApiRequest('GET', 'schema', ifNoneMatch: force ? null : _schemaEtag),
    );
    if (resp.notModified && _schema != null) return _schema!;
    _schemaEtag = resp.etag;
    return _schema = SchemaSnapshot.fromJson(resp.dataMap);
  }

  /// آخر مخطط في الذاكرة — تُعرض به الخبيئة دون اتصال بتسمياتها.
  SchemaSnapshot? get lastSchema => _schema;

  void invalidateSchema() {
    _schema = null;
    _schemaEtag = null;
  }

  /// `GET {module}` — ترقيم/بحث/فرز من الحقول الظاهرة (§19).
  Future<ListPage<RecordData>> list(
    String module, {
    int page = 1,
    int per = 25,
    String? q,
    String? status,
    String? sort,
    String? dir,
  }) async {
    final r = await api.send(
      ApiRequest(
        'GET',
        module,
        query: {
          'page': '$page',
          'per': '$per',
          if (q != null && q.isNotEmpty) 'q': q,
          if (status != null && status.isNotEmpty) 'status': status,
          if (sort != null && sort.isNotEmpty) 'sort': sort,
          if (dir != null && dir.isNotEmpty) 'dir': dir,
        },
      ),
    );
    final refs = _refs(r);
    return ListPage.fromJson(r.envelope, (j) => RecordData(j, refs: refs));
  }

  Future<RecordData> show(String module, String id) async =>
      _record(await api.send(ApiRequest('GET', '$module/$id')));

  RecordData _record(ApiRawResponse r) => RecordData(r.dataMap, refs: _refs(r));

  /// `refs` في غلاف السجل وفي غلاف القائمة بالشكل نفسه.
  static Map<String, Map<String, String>> _refs(ApiRawResponse r) {
    final refs = r.envelope['refs'];
    return {
      if (refs is Map)
        for (final e in refs.entries)
          if (e.value is Map)
            e.key.toString(): {
              for (final n in (e.value as Map).entries)
                n.key.toString(): n.value.toString(),
            },
    };
  }

  /// `GET ops/options/{ref}` — خيارات حقل مرجعي بمرشّح نموذج الويب (ومنها المستخدمون).
  Future<List<({String id, String name})>> options(String ref, String q) async {
    final d = await api.getData('ops/options/$ref', query: {'q': q});
    return [
      for (final e in (d['items'] as List? ?? const []).whereType<Map>())
        (id: e['id'].toString(), name: e['name'].toString()),
    ];
  }

  /// إنشاء — Idempotency-Key لكل فعل مستخدم (ثابت عبر إعادة المحاولة §58).
  Future<RecordData> create(
    String module,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) async => RecordData(
    await api.sendData(
      'POST',
      module,
      body: body,
      idempotencyKey: idempotencyKey ?? const Uuid().v4(),
    ),
  );

  /// استبدال كامل — `If-Match` إلزامي من نسخة السجل (§57).
  Future<RecordData> update(
    String module,
    String id,
    Map<String, dynamic> body, {
    required int? ifMatchVersion,
  }) async => RecordData(
    await api.sendData(
      'PUT',
      '$module/$id',
      body: body,
      ifMatchVersion: ifMatchVersion,
    ),
  );

  Future<RecordData> patch(
    String module,
    String id,
    Map<String, dynamic> body, {
    required int? ifMatchVersion,
    String? idempotencyKey,
  }) async => RecordData(
    await api.sendData(
      'PATCH',
      '$module/$id',
      body: body,
      ifMatchVersion: ifMatchVersion,
      idempotencyKey: idempotencyKey,
    ),
  );

  Future<void> destroy(String module, String id, {int? ifMatchVersion}) =>
      api.sendData('DELETE', '$module/$id', ifMatchVersion: ifMatchVersion);

  /// `GET {module}/{id}/actions` — الخادم يشتق allowlist؛ يُعرض ما يصل فقط (§55).
  Future<ActionsEnvelope> actions(String module, String id) async =>
      ActionsEnvelope.fromJson(await api.getData('$module/$id/actions'));

  /// `POST {module}/{id}/actions/{action}` — من الـallowlist حصراً، لا منفذ عام.
  Future<Map<String, dynamic>> runAction(
    String module,
    String id,
    ActionSpec spec, {
    Map<String, dynamic> input = const {},
    String? idempotencyKey,
  }) => api.sendData(
    'POST',
    '$module/$id/actions/${spec.action}',
    body: {if (spec.to != null) 'to': spec.to, ...input},
    idempotencyKey: idempotencyKey ?? const Uuid().v4(),
  );
}
