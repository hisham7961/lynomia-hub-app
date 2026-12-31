/// قراءة سجل بأدوار حقوله (وجه الوحدة) — المحجوب أو الفارغ يعود `null` فلا
/// يُرسم، والمرجع الذي لم يحله الخادم لا يُعرض معرّفه الخام أبداً.
library;

import 'package:decimal/decimal.dart';
import 'package:flutter/widgets.dart';

import '../../core/config/currencies.dart';
import '../../core/ui/context_x.dart';
import '../../design/tokens.dart';
import 'faces.g.dart';
import 'module_repository.dart';
import 'module_schema.dart';

/// أسماء حقول المرحلة كما يعرّفها سجل الوحدات.
const _stageKeys = ['status', 'state', 'stage'];

FieldSpec? stageField(ModuleSchema s) {
  for (final k in _stageKeys) {
    final f = s.field(k);
    if (f != null && f.type == 'sel' && !f.multi) return f;
  }
  return null;
}

/// رقم خادمي بفواصل الآلاف بدقته — لا `double`. `trim` يسقط كسراً كله أصفار.
String groupNum(String raw, {bool trim = false}) {
  if (Decimal.tryParse(raw) == null) return raw;
  final neg = raw.startsWith('-');
  final parts = raw.replaceFirst(RegExp('^[-+]'), '').split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final frac = parts.length > 1 ? parts[1] : '';
  final zero = RegExp(r'^0*$').hasMatch(frac);
  return '${neg ? '-' : ''}$whole${zero && (trim || frac.isEmpty) ? '' : '.$frac'}';
}

/// مبلغ بمنازل عملته: الدينار بثلاث وغيره باثنتين. تُكمَّل أصفار الخانات ولا
/// تُقرَّب خانة وصلت، وعملة لا تُعرف تبقى كما وصلت.
String cash(String raw, String? currency) {
  final places = currencyPlaces(currency);
  final n = Decimal.tryParse(raw);
  if (n == null || places == null) return groupNum(raw);
  final frac = raw.contains('.') ? raw.split('.').last.length : 0;
  return groupNum(frac < places ? n.toStringAsFixed(places) : raw);
}

class RecordView {
  RecordView(this.module, this.schema, this.rec)
    : _roles = kFaces[module]?.$2 ?? const {};

  final String module;
  final ModuleSchema? schema;
  final RecordData rec;
  final Map<String, String> _roles;

  Face? get face => kFaces[module]?.$1;
  Hue get hue => kModuleHues[module] ?? Hue.graphite;
  String get title => schema == null ? rec.id : rec.display(schema!);

  FieldSpec? field(String role) {
    final k = _roles[role];
    return k == null ? null : schema?.field(k);
  }

  Object? raw(String role) {
    final f = field(role);
    final v = f == null ? null : rec[f.key];
    return v == null || v == '' ? null : v;
  }

  /// قيمة الدور نصاً للعرض.
  String? text(BuildContext context, String role) {
    final f = field(role);
    return f == null ? null : fieldText(context, f);
  }

  String? fieldText(BuildContext context, FieldSpec f) {
    final v = rec[f.key];
    if (v == null || v == '' || v is List && v.isEmpty) return null;
    if (f.type == 'sec' || f.type == 'file' || f.type == 'img') return null;
    if (f.type == 'ref') {
      final names = [
        for (final id in v is List ? v : [v])
          ?rec.refName(f.key, id.toString()),
      ];
      return names.isEmpty ? null : names.join('، ');
    }
    if (f.type == 'num') return groupNum(v.toString(), trim: true);
    if (f.type == 'date' || f.type == 'dt') {
      final d = DateTime.tryParse(v.toString());
      if (d == null) return v.toString();
      return f.type == 'date'
          ? context.date(d)
          : '${context.day(d.toLocal())} ${context.clock(d.toLocal())}';
    }
    if (f.type == 'bool') return null;
    return v is List ? v.join('، ') : v.toString();
  }

  DateTime? date(String role) {
    final v = raw(role);
    if (v == null) return null;
    final d = DateTime.tryParse(v.toString());
    return field(role)?.type == 'dt' ? d?.toLocal() : d;
  }

  double? number(String role) => double.tryParse(raw(role)?.toString() ?? '');

  /// مبلغ بعملته — النص بدقة الخادم.
  String? money(String role) {
    final v = raw(role);
    if (v == null) return null;
    final cur = rec['currency']?.toString() ?? '';
    return '${cash(v.toString(), cur)}${cur.isEmpty ? '' : ' $cur'}';
  }

  bool yes(String role) {
    final v = raw(role);
    return v == true || v == 1 || v == '1';
  }

  /// مهمة عند موظف رقمي: الخادم يعيد معرّف إسناده ومسؤولها البشري خالٍ. من لا
  /// يصله حقل المسؤول لا يُقال له شيء.
  bool get digital =>
      module == 'tasks' &&
      schema?.field('assigneeId') != null &&
      (rec['assigneeId']?.toString() ?? '').isEmpty &&
      (rec['assignee_deployment_id']?.toString() ?? '').isNotEmpty;

  /// مهمة يُعرف أن لا مسؤول لها: قد تُسند إلى موظف رقمي.
  bool get unassigned =>
      module == 'tasks' &&
      schema?.field('assigneeId') != null &&
      !digital &&
      (rec['assigneeId']?.toString() ?? '').isEmpty;

  FieldSpec? get stage => schema == null ? null : stageField(schema!);

  String? get status {
    final f = stage;
    final v = f == null ? null : rec[f.key]?.toString();
    return v == null || v.isEmpty ? null : v;
  }

  /// موضع القيمة بين خيارات حقلها: (الموضع، العدد).
  (int, int)? step(String role) {
    final f = field(role);
    final o = f?.options ?? const [];
    final i = o.indexOf(raw(role)?.toString() ?? '');
    return i < 0 ? null : (i, o.length);
  }
}
