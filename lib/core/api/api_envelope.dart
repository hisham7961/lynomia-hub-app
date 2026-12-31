/// غلاف ردود `/api/mobile/v1` (عقد `Api::*`).
library;

/// صفحة قائمة قياسية: `{data:[], total, page, last_page, meta, request_id}`.
class ListPage<T> {
  const ListPage({
    required this.items,
    required this.total,
    required this.page,
    required this.lastPage,
    required this.hasMore,
    this.requestId,
    this.meta = const {},
  });

  factory ListPage.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemOf,
  ) {
    final meta = (json['meta'] as Map?)?.cast<String, dynamic>() ?? const {};
    return ListPage(
      items: (json['data'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => itemOf(e.cast<String, dynamic>()))
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      hasMore: meta['has_more'] == true,
      requestId: json['request_id']?.toString(),
      meta: meta,
    );
  }

  final List<T> items;
  final int total;
  final int page;
  final int lastPage;
  final bool hasMore;
  final String? requestId;

  /// ما قاله الخادم عن القائمة، ومنه ما فهمه من الطلب.
  final Map<String, dynamic> meta;
}

/// وجهة الرابط العميق القانونية `{module, id, action}` (عقد §08).
class DeepTarget {
  const DeepTarget({
    required this.module,
    required this.id,
    this.action = 'show',
  });

  static DeepTarget? fromJson(Object? json) {
    if (json is! Map) return null;
    final module = json['module']?.toString();
    final id = json['id']?.toString();
    if (module == null || module.isEmpty || id == null || id.isEmpty) {
      return null;
    }
    return DeepTarget(
      module: module,
      id: id,
      action: json['action']?.toString() ?? 'show',
    );
  }

  final String module;
  final String id;
  final String action;

  /// مسار شاشته داخل التطبيق: لطلب الموافقة ورقة قراره، ولغيره سجله.
  String get routePath =>
      module == 'approvals' ? '/approvals/$id' : '/r/$module/$id';
}

/// شاشة سماها الخادم ولا مثيل لها هنا (السوق، والموصلات، والعمليات…): بابها
/// في Hub على الويب، ويُقال ذلك بدل زر لا يفتح.
bool screenOnWeb(Object? json) =>
    json is Map &&
    (json['name']?.toString() ?? '').isNotEmpty &&
    screenPath(json) == null;

/// مسار شاشة لا سجل وراءها (`screen`: مبيعات شركة، دفاترها، مخزونها، عملاؤها،
/// خطتها).
/// اسم أو قسم لا يعرفه هذا الإصدار يعود null كغيابه.
String? screenPath(Object? json) {
  if (json is! Map) return null;
  final raw = json['params'];
  final params = {
    if (raw is Map)
      for (final e in raw.entries)
        if (e.value != null) '${e.key}': '${e.value}',
  };
  final path = switch (json['name']) {
    'sales' => '/ops/sales',
    'sales_evidence' => '/ops/sales/evidence',
    'sources' => '/ops/sources',
    'changes' => '/ops/changes',
    'change' => '/ops/changes/one',
    'law_entity' => switch (params.remove('id')) {
      final id? => '/ops/law/entities/$id',
      _ => '/ops/law',
    },
    'books' => switch (params.remove('view') ?? 'index') {
      'index' => '/ops/books',
      final v && ('aging' || 'lines' || 'receipts') => '/ops/books/$v',
      final v &&
          ('statement/profit' ||
              'statement/balance' ||
              'statement/trial' ||
              'statement/cashflow' ||
              'statement/recorded_tax' ||
              'statement/expense_kinds' ||
              'statement/income_kinds') =>
        '/ops/books/$v',
      _ => null,
    },
    'stock' => '/ops/stock',
    'stock_item' => '/ops/stock/item',
    'customers' => '/ops/customers',
    'outlook' => '/ops/outlook',
    'workforce' => switch (params.remove('id')) {
      final id? => '/ops/workforce/$id',
      _ => '/ops/workforce',
    },
    'report' => switch (params.remove('report')) {
      final key? => '/ops/reports/run/$key',
      _ => '/ops/reports',
    },
    // الاستمرارية قسم في الويب، وشاشة هنا.
    'compliance' =>
      params['tab'] == 'plans' ? '/ops/continuity' : '/ops/compliance',
    'plan' => switch (params.remove('id')) {
      final id? => '/ops/plans/$id',
      _ => null,
    },
    _ => null,
  };
  if (path == null) return null;
  return Uri(
    path: path,
    queryParameters: params.isEmpty ? null : params,
  ).toString();
}
