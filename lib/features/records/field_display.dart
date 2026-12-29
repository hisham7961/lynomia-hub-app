/// عرض قيم الحقول القراءة (§20) — كل نوع يبثه المخطط له عارض:
/// text ta num date dt bool sel ref tags url file img sec — والمجهول يُعرض
/// نصاً بأمان (لا انهيار إصدار §93). التغطية موثقة في docs/schema-field-coverage.md.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;
import 'package:url_launcher/url_launcher.dart';

import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/module_repository.dart';
import '../modules/module_schema.dart';
import '../modules/record_view.dart' show groupNum;

class FieldValueView extends StatelessWidget {
  const FieldValueView({
    super.key,
    required this.field,
    required this.value,
    this.record,
  });

  final FieldSpec field;
  final Object? value;

  /// السجل صاحب القيمة — منه أسماء المراجع كما حلّها الخادم.
  final RecordData? record;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final v = value;
    if (v == null || (v is String && v.isEmpty) || (v is List && v.isEmpty)) {
      return Text(l.fieldNoValue);
    }
    switch (field.type) {
      case 'bool':
        final on = v == true || v == 1 || v == '1';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lamp(on: on),
            const SizedBox(width: Gap.s),
            Text(on ? l.yes : l.no),
          ],
        );
      case 'num':
        // عرض عشري آمن (§81): القيمة الخادمية بدقتها — لا double ولا حساب محلي.
        return Text(
          groupNum(v.toString(), trim: true),
          textDirection: TextDirection.ltr,
        );
      case 'date':
      case 'dt':
        final parsed = DateTime.tryParse(v.toString());
        if (parsed == null) return Text(v.toString());
        final loc = Localizations.localeOf(context).toString();
        final fmt = intl.DateFormat.yMMMd(loc);
        return Text(
          field.type == 'date'
              ? fmt.format(parsed)
              : fmt.add_Hm().format(parsed.toLocal()),
        );
      case 'sel':
        final all = v is List ? v : [v];
        return Wrap(
          spacing: Gap.s,
          runSpacing: Gap.xs,
          children: [for (final s in all) StatusPill(s.toString())],
        );
      case 'tags':
        final tags = v is List ? v : v.toString().split(',');
        return Wrap(
          spacing: Gap.s,
          runSpacing: Gap.s,
          children: [
            for (final t in tags)
              LinkChip(t.toString().trim(), icon: LynIcons.tag),
          ],
        );
      case 'url':
        final uri = Uri.tryParse(v.toString());
        final ok =
            uri != null && (uri.isScheme('https') || uri.isScheme('http'));
        return InkWell(
          onTap: ok
              ? () => launchUrl(uri, mode: LaunchMode.externalApplication)
              : null,
          child: Text(
            v.toString(),
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: c.hue(Hue.azure).ink,
              decoration: ok ? TextDecoration.underline : null,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      case 'sec':
        // سري: يُقنع، ولا نسخ تلقائياً للحافظة (§142)، ولا يُخبأ (§62).
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('••••••••', textDirection: TextDirection.ltr),
            const SizedBox(width: 8),
            Tooltip(
              message: l.fieldSecretMasked,
              child: const Icon(LynIcons.lock, size: 16),
            ),
          ],
        );
      case 'file':
      case 'img':
        // المرفق حضور لا مسار — التنزيل عبر بوابة الملفات المصادقة (§69).
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              field.type == 'img' ? LynIcons.image : LynIcons.paperclip,
              size: 18,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                v.toString().split('/').last,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      case 'ref':
        return RefChips(field: field, value: v, record: record);
      default: // text/ta وأي نوع مستقبلي مجهول — نص آمن (§93)
        return Text(v is List ? v.join('، ') : v.toString());
    }
  }
}

/// رقائق مرجع بأسمائه المحلولة، كل واحدة تفتح سجلها. مرجع لم يحله الخادم
/// (خارج النطاق أو محذوف) يُقال عنه ذلك ولا يُطبع معرّفه.
class RefChips extends StatelessWidget {
  const RefChips({super.key, required this.field, this.value, this.record});

  final FieldSpec field;
  final Object? value;
  final RecordData? record;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Gap.s,
    runSpacing: Gap.s,
    children: [
      for (final id in value is List ? value! as List : [value])
        if (record?.refName(field.key, '$id') case final String name)
          LinkChip(
            name,
            icon: field.ref == 'users' || field.ref == 'hr'
                ? LynIcons.circleUser
                : LynIcons.gitBranch,
            onTap: field.ref == null || field.ref == 'users'
                ? null
                : () => context.push('/r/${field.ref}/$id'),
          )
        else
          LinkChip(context.l.recordNotFound, icon: LynIcons.lock),
    ],
  );
}
