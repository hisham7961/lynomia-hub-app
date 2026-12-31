/// محررات الحقول (§20) — كل نوع مخطط له محرر جوال:
/// text/url/sec ⇒ نص · ta ⇒ متعدد أسطر · num ⇒ رقمي · date/dt ⇒ منتقيات ·
/// bool ⇒ مفتاح · sel ⇒ قائمة/رقائق · ref ⇒ منتقي مرجع خادمي · tags ⇒ رقائق ·
/// file/img ⇒ تدار من تبويب المرفقات (لا حذف صامت — ملاحظة صريحة).
/// readonly من قناع الخادم يعرض معطلاً (§20).
library;

import 'package:flutter/material.dart';

import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../modules/module_repository.dart';
import '../modules/module_schema.dart';
import 'field_display.dart';
import 'ref_picker.dart';

/// حقل لا يعلنه `Form` بنفسه (تاريخ، رقائق، مرجع) تغيّر بيد المستخدم.
class FieldTouched extends Notification {
  const FieldTouched();
}

class FieldEditor extends StatelessWidget {
  const FieldEditor({
    super.key,
    required this.field,
    required this.initialValue,
    required this.onSaved,
    this.serverError,
    this.record,
    this.creating = true,
  });

  final FieldSpec field;
  final Object? initialValue;
  final void Function(Object?) onSaved;
  final String? serverError;

  /// السجل المفتوح للتعديل — منه أسماء المراجع المختارة.
  final RecordData? record;
  final bool creating;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    if (field.readonly) {
      return InputDecorator(
        decoration: _decoration(context).copyWith(
          suffixIcon: Tooltip(
            message: l.fieldReadOnly,
            child: const Icon(LynIcons.lock, size: 18),
          ),
        ),
        child: FieldValueView(
          field: field,
          value: initialValue,
          record: record,
        ),
      );
    }

    switch (field.type) {
      case 'ta':
        return _text(context, maxLines: 10);
      case 'num':
        return _text(
          context,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          ltr: true,
        );
      case 'url':
        return _text(context, keyboardType: TextInputType.url, ltr: true);
      case 'sec':
        return _text(context, obscure: true, ltr: true);
      case 'bool':
        return FormField<bool>(
          initialValue:
              initialValue == true || initialValue == 1 || initialValue == '1',
          onSaved: (v) => onSaved(v ?? false),
          builder: (state) => SwitchListTile(
            title: Text(field.label),
            subtitle: serverError != null
                ? Text(
                    serverError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  )
                : (field.hint != null ? Text(field.hint!) : null),
            value: state.value ?? false,
            onChanged: state.didChange,
            contentPadding: EdgeInsets.zero,
          ),
        );
      case 'date':
      case 'dt':
        return _DateEditor(
          field: field,
          initialValue: initialValue,
          onSaved: onSaved,
          decoration: _decoration(context),
          withTime: field.type == 'dt',
        );
      case 'sel':
        return field.multi
            ? _MultiSelectEditor(
                field: field,
                initialValue: initialValue,
                onSaved: onSaved,
                decoration: _decoration(context),
              )
            : _singleSelect(context);
      case 'tags':
        return _TagsEditor(
          field: field,
          initialValue: initialValue,
          onSaved: onSaved,
          decoration: _decoration(context),
        );
      case 'ref':
        return _RefEditor(
          field: field,
          record: record,
          initialValue: initialValue,
          onSaved: onSaved,
          decoration: _decoration(context),
        );
      case 'file':
      case 'img':
        // لا يُسقط الحقل صامتاً (§20): يُعرض بقيمته وملاحظة مسار الإدارة.
        return InputDecorator(
          decoration: _decoration(context)
              .copyWith(helperText: l.fieldAttachmentViaTab),
          child: FieldValueView(
            field: field,
            value: initialValue,
            record: record,
          ),
        );
      default: // text وأي نوع مجهول مستقبلي — محرر نصي آمن (§93)
        return _text(context);
    }
  }

  InputDecoration _decoration(BuildContext context) => InputDecoration(
    labelText: field.label + (field.required ? ' *' : ''),
    helperText: field.type == 'sec' && !creating
        ? context.l.formSecretKeep
        : field.hint,
    helperMaxLines: 3,
    errorText: serverError,
    errorMaxLines: 3,
  );

  Widget _text(
    BuildContext context, {
    int maxLines = 1,
    TextInputType? keyboardType,
    bool obscure = false,
    bool ltr = false,
  }) {
    final l = AppLocalizations.of(context)!;
    return TextFormField(
      initialValue: obscure ? '' : initialValue?.toString() ?? '',
      maxLines: obscure ? 1 : maxLines,
      minLines: obscure || maxLines == 1 ? null : 3,
      obscureText: obscure,
      keyboardType: keyboardType,
      textDirection: ltr ? TextDirection.ltr : null,
      decoration: _decoration(context),
      validator: (v) =>
          field.required &&
              (creating || !obscure) &&
              (v == null || v.trim().isEmpty)
          ? l.fieldRequired(field.label)
          : null,
      onSaved: (v) => onSaved(v?.trim() ?? ''),
    );
  }

  Widget _singleSelect(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final current = initialValue?.toString() ?? '';
    // قيمة محفوظة خارج الخيارات الحالية تبقى معروضة — وإلا محاها حفظ لا يخصها.
    final options = [
      if (current.isNotEmpty && !(field.options ?? const []).contains(current))
        current,
      ...?field.options,
    ];
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: options.contains(current) ? current : null,
      decoration: _decoration(context),
      items: [
        for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
      ],
      validator: (v) => field.required && (v == null || v.isEmpty)
          ? l.fieldRequired(field.label)
          : null,
      onChanged: (_) {},
      onSaved: onSaved,
    );
  }
}

class _DateEditor extends StatefulWidget {
  const _DateEditor({
    required this.field,
    required this.initialValue,
    required this.onSaved,
    required this.decoration,
    required this.withTime,
  });

  final FieldSpec field;
  final Object? initialValue;
  final void Function(Object?) onSaved;
  final InputDecoration decoration;
  final bool withTime;

  @override
  State<_DateEditor> createState() => _DateEditorState();
}

class _DateEditorState extends State<_DateEditor> {
  DateTime? _value;

  /// ما لم يُلمس يعود كما جاء من الخادم — لا صيغة أخرى للحظة نفسها.
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    final at = DateTime.tryParse(widget.initialValue?.toString() ?? '');
    _value = widget.withTime ? at?.toLocal() : at;
  }

  void _set(DateTime? value) {
    setState(() {
      _value = value;
      _touched = true;
    });
    const FieldTouched().dispatch(context);
  }

  /// لحظة بمنطقتها صراحة — الخادم لا يخمّن منطقة الجهاز.
  static String _instant(DateTime d) {
    final off = d.timeZoneOffset, m = off.inMinutes.abs();
    String two(int n) => '$n'.padLeft(2, '0');
    return '${d.toIso8601String().split('.').first}'
        '${off.isNegative ? '-' : '+'}${two(m ~/ 60)}:${two(m % 60)}';
  }

  Future<void> _pick() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    var result = date;
    if (widget.withTime) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_value ?? DateTime.now()),
      );
      if (time == null) return;
      result = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    }
    if (mounted) _set(result);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return FormField<DateTime>(
      validator: (_) => widget.field.required && _value == null
          ? l.fieldRequired(widget.field.label)
          : null,
      onSaved: (_) {
        if (!_touched) {
          widget.onSaved(widget.initialValue);
        } else if (_value == null) {
          widget.onSaved(null);
        } else if (widget.withTime) {
          widget.onSaved(_instant(_value!));
        } else {
          final d = _value!;
          widget.onSaved(
            '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
          );
        }
      },
      builder: (state) => InkWell(
        onTap: _pick,
        child: InputDecorator(
          decoration: widget.decoration.copyWith(
            errorText: widget.decoration.errorText ?? state.errorText,
            suffixIcon: _value == null || widget.field.required
                ? const Icon(LynIcons.calendarDays)
                : IconButton(
                    tooltip: l.fieldClear,
                    icon: const Icon(LynIcons.close, size: 18),
                    onPressed: () => _set(null),
                  ),
          ),
          child: Text(
            _value == null
                ? l.fieldPickDate
                : widget.withTime
                ? '${context.date(_value!)} · ${context.clock(_value!)}'
                : context.date(_value!),
          ),
        ),
      ),
    );
  }
}

class _MultiSelectEditor extends StatefulWidget {
  const _MultiSelectEditor({
    required this.field,
    required this.initialValue,
    required this.onSaved,
    required this.decoration,
  });

  final FieldSpec field;
  final Object? initialValue;
  final void Function(Object?) onSaved;
  final InputDecoration decoration;

  @override
  State<_MultiSelectEditor> createState() => _MultiSelectEditorState();
}

class _MultiSelectEditorState extends State<_MultiSelectEditor> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    final init = widget.initialValue;
    _selected = init is List
        ? init.map((e) => e.toString()).toSet()
        : (init?.toString().isNotEmpty ?? false)
        ? {init.toString()}
        : {};
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return FormField<Set<String>>(
      validator: (_) => widget.field.required && _selected.isEmpty
          ? l.fieldRequired(widget.field.label)
          : null,
      onSaved: (_) => widget.onSaved(_selected.toList()),
      builder: (state) => InputDecorator(
        decoration: widget.decoration.copyWith(
          errorText: widget.decoration.errorText ?? state.errorText,
        ),
        child: Wrap(
          spacing: Gap.s,
          runSpacing: Gap.s,
          children: [
            for (final o in widget.field.options ?? const <String>[])
              FilterChip(
                label: Text(o),
                selected: _selected.contains(o),
                onSelected: (on) {
                  setState(() => on ? _selected.add(o) : _selected.remove(o));
                  const FieldTouched().dispatch(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _TagsEditor extends StatefulWidget {
  const _TagsEditor({
    required this.field,
    required this.initialValue,
    required this.onSaved,
    required this.decoration,
  });

  final FieldSpec field;
  final Object? initialValue;
  final void Function(Object?) onSaved;
  final InputDecoration decoration;

  @override
  State<_TagsEditor> createState() => _TagsEditorState();
}

class _TagsEditorState extends State<_TagsEditor> {
  late final List<String> _tags;
  final _input = TextEditingController();

  @override
  void initState() {
    super.initState();
    final init = widget.initialValue;
    _tags = init is List
        ? init.map((e) => e.toString()).toList()
        : (init?.toString() ?? '')
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return;
    setState(() {
      if (!_tags.contains(t)) _tags.add(t);
      _input.clear();
    });
    const FieldTouched().dispatch(context);
  }

  @override
  Widget build(BuildContext context) => FormField<List<String>>(
    onSaved: (_) {
      _add(_input.text); // وسم كُتب ولم يُضغط له إدخال لا يضيع
      widget.onSaved(_tags);
    },
    builder: (state) => InputDecorator(
      decoration: widget.decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in _tags)
                InputChip(
                  label: Text(t),
                  onDeleted: () => setState(() => _tags.remove(t)),
                ),
            ],
          ),
          TextField(
            controller: _input,
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              hintText: context.l.fieldTagsHint,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
            onSubmitted: _add,
          ),
        ],
      ),
    ),
  );
}

/// منتقي مرجع خادمي (§19): خيارات يحسبها الخادم للمستخدم، ويُخزن المعرف.
class _RefEditor extends StatefulWidget {
  const _RefEditor({
    required this.field,
    required this.initialValue,
    required this.onSaved,
    required this.decoration,
    this.record,
  });

  final RecordData? record;
  final FieldSpec field;
  final Object? initialValue;
  final void Function(Object?) onSaved;
  final InputDecoration decoration;

  @override
  State<_RefEditor> createState() => _RefEditorState();
}

class _RefEditorState extends State<_RefEditor> {
  late List<({String id, String name})> _selected;

  @override
  void initState() {
    super.initState();
    final init = widget.initialValue;
    final ids = init is List
        ? init.map((e) => e.toString()).toList()
        : (init?.toString().isNotEmpty ?? false)
        ? [init.toString()]
        : <String>[];
    // اسم لم يحله الخادم يُقال بصدق — المعرّف لا يُعرض اسماً.
    _selected = [
      for (final id in ids)
        (id: id, name: widget.record?.refName(widget.field.key, id) ?? ''),
    ];
  }

  Future<void> _pick() async {
    final picked = await pickRef(
      context,
      ref: widget.field.ref!,
      title: widget.field.label,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (widget.field.multi) {
        if (!_selected.any((s) => s.id == picked.id)) _selected.add(picked);
      } else {
        _selected = [picked];
      }
    });
    const FieldTouched().dispatch(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return FormField<List<String>>(
      validator: (_) => widget.field.required && _selected.isEmpty
          ? l.fieldRequired(widget.field.label)
          : null,
      onSaved: (_) => widget.onSaved(
        widget.field.multi
            ? _selected.map((s) => s.id).toList()
            : (_selected.isEmpty ? null : _selected.first.id),
      ),
      builder: (state) => InkWell(
        onTap: widget.field.ref == null ? null : _pick,
        child: InputDecorator(
          decoration: widget.decoration.copyWith(
            errorText: widget.decoration.errorText ?? state.errorText,
            suffixIcon: const Icon(LynIcons.search),
          ),
          child: _selected.isEmpty
              ? Text(l.fieldPick, style: context.text.bodyLarge)
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in _selected)
                      InputChip(
                        label: Text(s.name.isEmpty ? l.recordNotFound : s.name),
                        onDeleted: () => setState(
                          () => _selected.removeWhere((x) => x.id == s.id),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
