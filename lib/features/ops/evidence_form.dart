/// إسناد ملف دليلاً: الملف، وتاريخه أو سريانه، والموعد القادم إن جُدّد الالتزام.
library;

import 'dart:async';
import 'dart:io' show FileSystemException;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/step_up_flow.dart';
import '../../core/ui/writing.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../files/file_source.dart';
import '../records/ref_picker.dart';
import 'company_parts.dart';

class EvidenceForm extends StatefulWidget {
  const EvidenceForm({super.key, required this.module, required this.id});

  final String module, id;

  @override
  State<EvidenceForm> createState() => _EvidenceFormState();
}

class _EvidenceFormState extends State<EvidenceForm> {
  /// الملف يُرسل دفعة واحدة من الذاكرة: ما فوق هذا يُسقط التطبيق قبل أن يصل.
  static const _most = 64 << 20;

  final _page = GlobalKey<WritingPageState>();
  final _note = TextEditingController();
  PickedFile? _file;
  DateTime? _issued, _until, _next;
  Map<String, String> _errors = const {};
  bool _dirty = false, _saving = false;

  /// مفتاح هذا الملف بحقوله هذه: يبقى بعد رد ضائع، ويسقط متى تغير شيء.
  String? _key;

  bool get _risk => widget.module == 'issues';

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _set(String field, VoidCallback change) => setState(() {
    change();
    _key = null;
    _dirty = true;
    // أحد التاريخين يكفي: كتابة أيهما تُسقط ما قيل عن غيابهما.
    _errors = {..._errors}
      ..remove(field)
      ..remove(field == 'valid_until' ? 'issued_at' : field);
  });

  /// سقف الخادم إن قاله، ودونه ما تحتمله الذاكرة.
  int _cap(J d) => switch (d.i('upload_max_bytes')) {
    > 0 && < _most && final n => n,
    _ => _most,
  };

  Future<void> _pick(FileOrigin from, int cap) async {
    final l = context.l;
    final PickedFile? file;
    try {
      file = await context.hub.fileSource.pick(from);
    } on Object {
      // إذن مرفوض أو منصة بلا منتقٍ.
      if (mounted) lynToast(context, l.proofNoAccess, error: true);
      return;
    }
    if (file == null) return;
    final size = await file.data.length();
    if (!mounted) return;
    if (size > cap) {
      setState(() => _errors = {..._errors, 'file': l.proofTooBig});
      return;
    }
    _set('file', () => _file = file);
  }

  Future<void> _save(J d) async {
    if (_saving) return;
    final l = context.l;
    final file = _file;
    final missing = {
      if (file == null) 'file': l.proofFileMissing,
      if (!_risk && _issued == null && _until == null)
        'issued_at': l.proofDateMissing,
    };
    if (missing.isNotEmpty) return _wrong(missing);
    setState(() {
      _saving = true;
      _errors = const {};
    });
    final key = _key ??= const Uuid().v4();
    final note = _note.text.trim();
    try {
      final bytes = await file!.data.readAsBytes();
      if (!mounted) return;
      await runWithStepUp(
        context,
        () => context.hub.ops.attachEvidence(
          widget.module,
          widget.id,
          name: file.name,
          bytes: bytes,
          key: key,
          fields: {
            if (_issued case final d?) 'issued_at': isoDay(d),
            if (_until case final d?) 'valid_until': isoDay(d),
            if (_next case final on? when d.b('can_move_due'))
              'next_due': isoDay(on),
            if (note.isNotEmpty) 'note': note,
          },
        ),
      );
      if (!mounted) return;
      lynToast(context, l.proofSaved);
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      _key = null;
      final said = _said(e);
      if (said.isNotEmpty) return _wrong(said);
      lynToast(context, describeError(context, e), error: true);
      // تغيرت الصلاحية أو السجل بعد أن فُتحت الصفحة: تُقرأ من جديد.
      unawaited(_page.currentState?.reload());
    } on NetworkException catch (e) {
      // الملف والتواريخ تبقى، والإرسال ثانيةً يحمل مفتاحه: لا ملفان.
      if (mounted) lynToast(context, describeError(context, e), error: true);
    } on FileSystemException {
      // ملف حُذف من الجهاز بين اختياره وإرساله.
      if (mounted) _wrong({'file': l.filesUploadFailed});
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _wrong(Map<String, String> errors) {
    setState(() => _errors = errors);
    lynToast(context, errors.values.first, error: true);
  }

  /// رد الخادم على كل حقل. وحدود الأيام نصها فيه كلمة إنجليزية، فتُقال هنا.
  Map<String, String> _said(ApiException e) => {
    if (e.code == ApiErrorCode.validationFailed)
      for (final f in e.fieldErrors.entries)
        if (f.value.isNotEmpty)
          f.key: switch (f.key) {
            'issued_at' => context.l.proofIssuedLate,
            'next_due' => context.l.proofNextLater,
            _ => serverText(context, f.value.first),
          },
  };

  @override
  Widget build(BuildContext context) => WritingPage(
    key: _page,
    title: context.l.proofFormTitle,
    load: () => context.hub.ops.duty(widget.module, widget.id),
    allowed: (d) => d.b('can_attach'),
    denied: context.l.proofCannot,
    fields: _fields,
    action: context.l.proofSend,
    dirty: _dirty,
    saving: _saving,
    onSave: _save,
  );

  List<Widget> _fields(BuildContext context, J d) {
    final l = context.l;
    final about = d.has('duty') ? d.o('duty') : d.o('risk');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final past = DateTime(now.year - 30);
    final far = DateTime(now.year + 30);
    final others = {..._errors}
      ..removeWhere(
        (k, _) => const {
          'file',
          'issued_at',
          'valid_until',
          'next_due',
          'note',
        }.contains(k),
      );
    return [
      Text(
        serverText(context, about.str('title')),
        style: context.text.headlineSmall,
      ),
      SectionHead(l.proofFile),
      _file == null ? _sources(context, _cap(d)) : _chosen(context, _file!),
      FieldError(_errors['file']),
      const SizedBox(height: Gap.xl),
      DayField(
        l.proofIssued,
        value: _issued,
        first: past,
        last: today,
        error: _errors['issued_at'],
        onChanged: (v) => _set('issued_at', () => _issued = v),
      ),
      const SizedBox(height: Gap.m),
      DayField(
        l.proofUntil,
        value: _until,
        first: past,
        last: far,
        error: _errors['valid_until'],
        hint: _until?.isBefore(today) ?? false
            ? l.proofUntilPast
            : _risk || _errors.containsKey('issued_at')
            ? null
            : l.proofDatesHint,
        onChanged: (v) => _set('valid_until', () => _until = v),
      ),
      if (d.b('can_move_due')) ...[
        const SizedBox(height: Gap.xl),
        DayField(
          l.proofNextDue,
          value: _next,
          first: today.add(const Duration(days: 1)),
          last: far,
          hint: l.proofNextHint,
          error: _errors['next_due'],
          onChanged: (v) => _set('next_due', () => _next = v),
        ),
      ],
      const SizedBox(height: Gap.xl),
      TextField(
        controller: _note,
        inputFormatters: const [ServerLimit(300)],
        buildCounter: limitCounter(_note, 300, near: true),
        maxLines: null,
        onChanged: (_) => _set('note', () {}),
        decoration: InputDecoration(
          labelText: l.proofNote,
          errorText: _errors['note'],
        ),
      ),
      for (final e in others.values) FieldError(e),
    ];
  }

  Widget _sources(BuildContext context, int cap) {
    final l = context.l;
    return Panel.rows([
      for (final (icon, label, from) in [
        (LynIcons.camera, l.filesCamera, FileOrigin.camera),
        (LynIcons.image, l.filesGallery, FileOrigin.gallery),
        (LynIcons.folder, l.filesDocument, FileOrigin.document),
      ])
        LynRow(icon: icon, title: label, onTap: () => _pick(from, cap)),
    ]);
  }

  Widget _chosen(BuildContext context, PickedFile file) => Panel(
    child: Row(
      children: [
        const IconTile(icon: LynIcons.paperclip, hue: Hue.teal),
        const SizedBox(width: Gap.m),
        Expanded(
          child: Text(fileText(file.name), style: context.text.titleSmall),
        ),
        TextButton(
          onPressed: _saving ? null : () => _set('file', () => _file = null),
          child: Text(context.l.proofFileOther),
        ),
      ],
    ),
  );
}

/// سجل في النظام يُسند دليلاً بدل ملف. ويُحكم عليه بتاريخه المسجل، فلا يُكتب
/// هنا إلا لما لا تاريخ له.
class EvidenceLinkForm extends StatefulWidget {
  const EvidenceLinkForm({super.key, required this.module, required this.id});

  final String module, id;

  @override
  State<EvidenceLinkForm> createState() => _EvidenceLinkFormState();
}

class _EvidenceLinkFormState extends State<EvidenceLinkForm> {
  final _page = GlobalKey<WritingPageState>();
  String _from = '';
  RefItem? _record;
  DateTime? _seen, _until;
  Map<String, String> _errors = const {};
  bool _dirty = false, _saving = false;

  void _set(String field, VoidCallback change) => setState(() {
    change();
    _dirty = true;
    _errors = {..._errors}..remove(field);
  });

  Future<void> _pick(J source) async {
    final key = source.str('key');
    final modules = context.hub.modules;
    final picked = await pickRef(
      context,
      ref: key,
      title: source.str('label'),
      load: (q) async {
        final schema =
            (modules.lastSchema ?? await modules.schema()).modules[key];
        final page = await modules.list(key, q: q);
        return [
          for (final r in page.items)
            (id: r.id, name: schema == null ? r.id : r.display(schema)),
        ];
      },
    );
    if (picked == null || !mounted) return;
    _set('link', () {
      _from = key;
      _record = picked;
    });
  }

  void _wrong(Map<String, String> errors) {
    setState(() => _errors = errors);
    lynToast(context, errors.values.first, error: true);
  }

  Future<void> _save(J d) async {
    if (_saving) return;
    final l = context.l;
    final record = _record;
    if (record == null) return _wrong({'link': l.proofLinkMissing});
    setState(() {
      _saving = true;
      _errors = const {};
    });
    try {
      await runWithStepUp(
        context,
        () => context.hub.ops.linkEvidence(widget.module, widget.id, {
          'link': 'm/$_from/${record.id}',
          if (_seen case final d?) 'seen_on': isoDay(d),
          if (_until case final d?) 'valid_until': isoDay(d),
        }),
      );
      if (!mounted) return;
      lynToast(context, l.proofLinked);
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      final said = {
        if (e.code == ApiErrorCode.validationFailed)
          for (final f in e.fieldErrors.entries)
            if (f.value.isNotEmpty) f.key: serverText(context, f.value.first),
      };
      if (said.isNotEmpty) return _wrong(said);
      lynToast(context, describeError(context, e), error: true);
      unawaited(_page.currentState?.reload());
    } on NetworkException catch (e) {
      if (mounted) lynToast(context, describeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => WritingPage(
    key: _page,
    title: context.l.proofLink,
    load: () => context.hub.ops.duty(widget.module, widget.id),
    allowed: (d) => d.b('can_attach') && d.l('linkable').isNotEmpty,
    denied: context.l.proofCannot,
    fields: _fields,
    action: context.l.proofLinkSend,
    dirty: _dirty,
    saving: _saving,
    onSave: _save,
  );

  List<Widget> _fields(BuildContext context, J d) {
    final l = context.l;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final about = d.has('duty') ? d.o('duty') : d.o('risk');
    return [
      Text(
        serverText(context, about.str('title')),
        style: context.text.headlineSmall,
      ),
      SectionHead(l.proofLinkFrom),
      Panel.rows([
        for (final m in d.l('linkable'))
          LynRow(
            title: m.str('label'),
            subtitle: _from == m.str('key') ? _record?.name : null,
            trailing: _from == m.str('key')
                ? const Icon(LynIcons.check, size: 18)
                : null,
            onTap: _saving ? null : () => _pick(m),
          ),
      ]),
      FieldError(_errors['link']),
      const SizedBox(height: Gap.xl),
      Text(l.proofLinkDates, style: context.text.bodyMedium),
      const SizedBox(height: Gap.m),
      DayField(
        l.proofSeen,
        value: _seen,
        first: DateTime(now.year - 30),
        last: today,
        error: _errors['seen_on'],
        onChanged: (v) => _set('seen_on', () => _seen = v),
      ),
      const SizedBox(height: Gap.m),
      DayField(
        l.proofUntil,
        value: _until,
        first: DateTime(now.year - 30),
        last: DateTime(now.year + 30),
        error: _errors['valid_until'],
        onChanged: (v) => _set('valid_until', () => _until = v),
      ),
      for (final e in _errors.entries)
        if (!const {'link', 'seen_on', 'valid_until'}.contains(e.key))
          FieldError(e.value),
    ];
  }
}
