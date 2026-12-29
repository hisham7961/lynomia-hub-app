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
  J o(String k) => J((m[k] as Map?)?.cast<String, dynamic>() ?? const {});
  List<J> l(String k) => [
    for (final e in (m[k] as List? ?? const []).whereType<Map>())
      J(e.cast<String, dynamic>()),
  ];
  List<String> strings(String k) => [
    for (final e in m[k] as List? ?? const []) e.toString(),
  ];
  DateTime? at(String k) => DateTime.tryParse(str(k))?.toLocal();
  DeepTarget? target([String k = 'target']) => DeepTarget.fromJson(m[k]);
}
