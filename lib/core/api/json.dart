/// قراءة آمنة لحمولة خادمية بلا نموذج لكل نقطة — النوع الخاطئ يعود خالياً لا انهياراً.
library;

import 'api_envelope.dart';

extension type const J(Map<String, dynamic> m) {
  /// نص غير فارغ أو null.
  String? s(String k) {
    final v = m[k]?.toString();
    return v == null || v.isEmpty ? null : v;
  }

  String str(String k) => s(k) ?? '';
  int i(String k) => n(k).round();
  double n(String k) => switch (m[k]) {
    final num v => v.toDouble(),
    final String v => double.tryParse(v) ?? 0,
    _ => 0,
  };
  bool has(String k) => m[k] != null;
  bool b(String k) => m[k] == true || m[k] == 1 || m[k] == '1';
  J o(String k) => switch (m[k]) {
    final Map v => J(v.cast<String, dynamic>()),
    _ => const J({}), // وخريطة PHP الفارغة تصل `[]`
  };
  List<dynamic> _list(String k) => switch (m[k]) {
    final List v => v,
    _ => const [],
  };
  List<J> l(String k) => [
    for (final e in _list(k).whereType<Map>()) J(e.cast<String, dynamic>()),
  ];
  List<String> strings(String k) => [for (final e in _list(k)) e.toString()];
  DateTime? at(String k) => DateTime.tryParse(str(k))?.toLocal();
  DeepTarget? target([String k = 'target']) => DeepTarget.fromJson(m[k]);
}
