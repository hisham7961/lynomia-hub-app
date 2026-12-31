/// نموذج السجل العام (§19 §20 §96) — يُبنى من المخطط بكل الأنواع المبثوثة،
/// تحقق عميل للتجربة والخادم حاسم (422 بجانب الحقل)، وIf-Match على التعديل
/// مع مسار حل صريح لتعارض النسخة (§57).
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/step_up_flow.dart';
import '../../core/ui/writing.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/module_repository.dart';
import '../modules/module_schema.dart';
import 'field_editors.dart';

class RecordFormScreen extends StatefulWidget {
  const RecordFormScreen({
    super.key,
    required this.module,
    this.recordId,
    this.initial = const {},
  });

  final String module;

  /// null = إنشاء.
  final String? recordId;

  /// قيم يبدأ بها سجل جديد. ومن لا يكتب حقلاً لا يُملأ له.
  final Map<String, dynamic> initial;

  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

typedef _Base = ({ModuleSchema schema, RecordData? existing});

class _RecordFormScreenState extends State<RecordFormScreen> {
  final _form = GlobalKey<FormState>();
  final _page = GlobalKey<WritingPageState<_Base>>();

  /// ما بُني عليه النموذج: لا يتبدل تحت ما كُتب إلا بطلب صاحبه.
  _Base? _base;
  bool _replace = false;
  final Map<String, Object?> _values = {};
  Map<String, List<String>> _serverErrors = const {};
  bool _dirty = false;

  /// حفظ من هذه الصفحة خرج ولم يعد رده.
  bool _lost = false;
  bool _more = false;

  bool get isEdit => widget.recordId != null;

  Future<_Base> _load() async {
    final c = context.hub, denied = context.l.recordNoAccess;
    final schema = (await c.modules.schema()).modules[widget.module];
    if (schema == null) {
      throw ApiException(
        code: ApiErrorCode.forbidden,
        httpStatus: 403,
        message: denied,
      );
    }
    return (
      schema: schema,
      existing: isEdit
          ? await c.modules.show(widget.module, widget.recordId!)
          : null,
    );
  }

  void _start(_Base d) {
    if (_dirty && !_replace) return;
    _base = d;
    _replace = _dirty = false;
    _serverErrors = const {};
    _values.clear();
    for (final f in d.schema.fields) {
      if (d.existing case final had?) {
        _values[f.key] = had[f.key];
      } else if (!f.readonly && widget.initial[f.key] != null) {
        _values[f.key] = widget.initial[f.key];
      }
    }
  }

  /// قيمتان متساويتان دلالياً — الفارغ والغائب واحد.
  static bool _same(Object? a, Object? b) {
    String norm(Object? v) => v is List ? v.join('\u0000') : '${v ?? ''}';
    return norm(a) == norm(b);
  }

  static bool _on(Object? v) => v == true || v == 1 || v == '1';

  Future<void> _save(_Base _) async {
    final l = context.l;
    final form = _form.currentState!;
    // التحقق يفتح التفاصيل إن كان الخطأ فيها — لا رفض بلا سبب ظاهر.
    final bad = form.validateGranularly();
    if (bad.isNotEmpty) {
      setState(() => _more = true);
      lynToast(context, l.formFix(bad.length), error: true);
      return;
    }
    form.save();
    final (:schema, :existing) = _base!;
    final c = context.hub;

    // يُرسل القابل للكتابة فقط — file/img تدار من المرفقات، وreadonly لا يُبث.
    // والتعديل يرسل ما تغيّر وحده: الغائب يبقى كما هو على الخادم.
    final body = <String, dynamic>{};
    for (final f in schema.fields) {
      if (f.readonly || f.type == 'file' || f.type == 'img') continue;
      final v = _values[f.key];
      final blank = v == null || v == '' || v is List && v.isEmpty;
      if (isEdit) {
        final old = existing?[f.key];
        final kept = switch (f.type) {
          'sec' => blank, // الفارغ يُبقي السر القائم
          'bool' => _on(v) == _on(old), // غير المضبوط مُطفأ — لا «لا» لم تُختر
          _ => _same(v, old),
        };
        if (kept) continue;
      } else if (blank) {
        continue;
      }
      body[f.key] = v;
    }
    if (isEdit && body.isEmpty) {
      lynToast(context, l.formNothing);
      return;
    }

    setState(() => _serverErrors = const {});
    try {
      await runWithStepUp(
        context,
        () => isEdit
            ? c.modules.patch(
                widget.module,
                widget.recordId!,
                body,
                ifMatchVersion: existing?.version,
              )
            : c.modules.create(widget.module, body),
      );
      if (!mounted) return;
      _dirty = false;
      lynToast(context, isEdit ? l.recordSaved : l.recordCreated);
      closePage(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      switch (e.code) {
        case ApiErrorCode.validationFailed:
          // 422 خادمية بجانب حقولها (§96).
          setState(() {
            _serverErrors = e.fieldErrors;
            _more = true;
          });
          lynToast(
            context,
            e.fieldErrors.isEmpty
                ? describeError(context, e)
                : l.formFix(e.fieldErrors.length),
            error: true,
          );
        case ApiErrorCode.versionConflict:
          await _onVersionConflict(e, mine: _lost || e.maybeDone);
        case ApiErrorCode.approvalRequired:
          // الكتابة المحمية صُفّت طلباً حقيقياً (§54) — ليس فشلاً.
          _dirty = false;
          final target = e.approvalTarget;
          final router = GoRouter.of(context); // الشريط يبقى بعد صفحته
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.approvalQueued),
              action: target == null
                  ? null
                  : SnackBarAction(
                      label: l.actionOpen,
                      onPressed: () =>
                          router.push('/approvals/${target['id']}'),
                    ),
            ),
          );
          closePage(context, true);
        default:
          _lost = _lost || !e.settled;
          lynToast(context, describeError(context, e), error: true);
          // سُحب السجل أو الحق فيه: لا يبقى نموذجه.
          if (isWithdrawn(e)) await _page.currentState?.reload();
      }
    } on NetworkException catch (e) {
      if (!mounted) return;
      _lost = _lost || e.maybeDone;
      // إعادة الحفظ نفسه تحمل مفتاحه (`sendOnce`) — لا سجلين (§58).
      lynToast(context, describeError(context, e), error: true);
    }
  }

  /// تعارض نسخة (§57): لا كتابة صامتة فوق تعديل الغير — تحديث ثم إعادة تحرير.
  /// وإن كان له حفظ ضاع رده ([mine]) فقد يكون هو ما غيّرها: لا يُنسب إلى غيره.
  Future<void> _onVersionConflict(ApiException e, {required bool mine}) async {
    final l = context.l;
    final reload = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.recordVersionConflictTitle),
        content: Text(
          mine
              ? l.recordVersionMaybeMine
              : l.recordVersionConflictBody('${e.serverVersion ?? '?'}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.recordVersionConflictReload),
          ),
        ],
      ),
    );
    if (reload != true) return;
    _lost = false;
    _replace = true;
    await _page.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final schema = _base?.schema;
    return WritingPage<_Base>(
      key: _page,
      title: schema == null
          ? ''
          : '${isEdit ? l.actionEdit : l.actionCreate} · ${schema.label}',
      load: _load,
      onShown: _start,
      allowed: (_) => true,
      denied: '',
      action: l.actionSave,
      dirty: _dirty,
      onSave: _save,
      fields: (context, _) => [_body(context, _base!)],
    );
  }

  Widget _body(BuildContext context, _Base base) {
    final l = context.l;
    // الأساسي أولاً: الإلزامي وأول أربعة حقول؛ وما بقي تفاصيل تُفتح عند الحاجة.
    final main = <FieldSpec>[], more = <FieldSpec>[];
    for (final (i, f) in base.schema.fields.indexed) {
      (f.required || i < 4 ? main : more).add(f);
    }
    void touched() {
      if (!_dirty) setState(() => _dirty = true);
    }

    return Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUnfocus,
      onChanged: touched,
      child: NotificationListener<FieldTouched>(
        onNotification: (_) {
          touched();
          return true;
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (base.existing case final had?)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.s),
                child: Text(
                  had.display(base.schema),
                  style: context.text.titleLarge,
                ),
              ),
            SectionHead(l.formRequired),
            _fields(main),
            if (more.isNotEmpty) ...[
              const SizedBox(height: Gap.s),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() => _more = !_more),
                  icon: Icon(_more ? LynIcons.minus : LynIcons.plus, size: 18),
                  label: Text(l.formMore(more.length)),
                ),
              ),
              const SizedBox(height: Gap.s),
              // تبقى حية وهي مطوية — قيمها تُحفظ ولا تضيع.
              Visibility(
                visible: _more,
                maintainState: true,
                child: _fields(more),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// النص الطويل بعرضه كاملاً، وما قصر يتجاور على اللوحي.
  Widget _fields(List<FieldSpec> fields) {
    Widget editor(FieldSpec f) => Padding(
      padding: const EdgeInsets.only(bottom: Gap.xs),
      child: FieldEditor(
        // محتوى أُعيد تحميله يبني محرراته من جديد بقيم الخادم.
        key: ValueKey('${f.key}@${_base?.existing?.version}'),
        field: f,
        initialValue: _values[f.key],
        serverError: _serverErrors[f.key]?.join('\n'),
        record: _base?.existing,
        creating: !isEdit,
        onSaved: (v) => _values[f.key] = v,
      ),
    );
    final short = [
      for (final f in fields)
        if (f.type != 'ta') editor(f),
    ];
    final long = [
      for (final f in fields)
        if (f.type == 'ta') editor(f),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AutoGrid(min: 300, gap: Gap.l, children: short),
        for (final w in long) ...[const SizedBox(height: Gap.l), w],
      ],
    );
  }
}
