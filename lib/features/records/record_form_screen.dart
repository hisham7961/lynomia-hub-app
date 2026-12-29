/// نموذج السجل العام (§19 §20 §96) — يُبنى من المخطط بكل الأنواع المبثوثة،
/// تحقق عميل للتجربة والخادم حاسم (422 بجانب الحقل)، وIf-Match على التعديل
/// مع مسار حل صريح لتعارض النسخة (§57).
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/step_up_flow.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/module_repository.dart';
import '../modules/module_schema.dart';
import 'field_editors.dart';

class RecordFormScreen extends StatefulWidget {
  const RecordFormScreen({super.key, required this.module, this.recordId});

  final String module;

  /// null = إنشاء.
  final String? recordId;

  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends State<RecordFormScreen> {
  final _form = GlobalKey<FormState>();

  ModuleSchema? _schema;
  RecordData? _existing;
  final Map<String, Object?> _values = {};
  Map<String, List<String>> _serverErrors = const {};
  Object? _error;
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  bool _more = false;

  /// مفتاح idempotency ثابت لعملية الحفظ الواحدة عبر إعادة المحاولة (§58)؛
  /// يتجدد بعد نجاح أو تعديل جديد.
  String _opKey = const Uuid().v4();

  bool get isEdit => widget.recordId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final c = context.hub;
    try {
      final snapshot = await c.modules.schema();
      final schema = snapshot.modules[widget.module];
      RecordData? existing;
      if (isEdit) {
        existing = await c.modules.show(widget.module, widget.recordId!);
      }
      if (!mounted) return;
      setState(() {
        _schema = schema;
        _existing = existing;
        _values.clear();
        if (existing != null && schema != null) {
          for (final f in schema.fields) {
            _values[f.key] = existing[f.key];
          }
        }
        _loading = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// قيمتان متساويتان دلالياً — الفارغ والغائب واحد.
  static bool _same(Object? a, Object? b) {
    String norm(Object? v) => v is List ? v.join('\u0000') : '${v ?? ''}';
    return norm(a) == norm(b);
  }

  static bool _on(Object? v) => v == true || v == 1 || v == '1';

  Future<void> _save() async {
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
    final schema = _schema!;
    final c = context.hub;

    // يُرسل القابل للكتابة فقط — file/img تدار من المرفقات، وreadonly لا يُبث.
    // والتعديل يرسل ما تغيّر وحده: الغائب يبقى كما هو على الخادم.
    final body = <String, dynamic>{};
    for (final f in schema.fields) {
      if (f.readonly || f.type == 'file' || f.type == 'img') continue;
      final v = _values[f.key];
      final blank = v == null || v == '' || v is List && v.isEmpty;
      if (isEdit) {
        final old = _existing?[f.key];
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

    setState(() {
      _saving = true;
      _serverErrors = const {};
    });
    try {
      await runWithStepUp(
        context,
        () => isEdit
            ? c.modules.patch(
                widget.module,
                widget.recordId!,
                body,
                ifMatchVersion: _existing?.version,
              )
            : c.modules.create(widget.module, body, idempotencyKey: _opKey),
      );
      if (!mounted) return;
      _opKey = const Uuid().v4();
      _dirty = false;
      lynToast(context, isEdit ? l.recordSaved : l.recordCreated);
      context.pop();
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
          await _onVersionConflict(e);
        case ApiErrorCode.approvalRequired:
          // الكتابة المحمية صُفّت طلباً حقيقياً (§54) — ليس فشلاً.
          _dirty = false;
          final target = e.approvalTarget;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.approvalQueued),
              action: target == null
                  ? null
                  : SnackBarAction(
                      label: l.actionOpen,
                      onPressed: () =>
                          context.push('/approvals/${target['id']}'),
                    ),
            ),
          );
          context.pop();
        default:
          lynToast(context, describeError(context, e), error: true);
      }
    } on NetworkException {
      if (!mounted) return;
      // المفتاح نفسه يبقى — إعادة المحاولة لا تنشئ سجلين (§58).
      lynToast(context, l.errNetwork, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// تعارض نسخة (§57): لا كتابة صامتة فوق تعديل الغير — تحديث ثم إعادة تحرير.
  Future<void> _onVersionConflict(ApiException e) async {
    final l = context.l;
    final reload = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.recordVersionConflictTitle),
        content: Text(l.recordVersionConflictBody('${e.serverVersion ?? '?'}')),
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
    if (reload == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final schema = _schema;

    if (_loading) return Scaffold(appBar: AppBar(), body: const SkeletonList());
    if (schema == null || _error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error:
              _error ??
              ApiException(
                code: ApiErrorCode.forbidden,
                httpStatus: 403,
                message: l.recordNoAccess,
              ),
          onRetry: _load,
        ),
      );
    }

    // الأساسي أولاً: الإلزامي وأول أربعة حقول؛ وما بقي تفاصيل تُفتح عند الحاجة.
    final main = <FieldSpec>[], more = <FieldSpec>[];
    for (final (i, f) in schema.fields.indexed) {
      (f.required || i < 4 ? main : more).add(f);
    }

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (popped, _) async {
        if (popped) return;
        if (await lynConfirm(
              context,
              title: l.formDiscardTitle,
              body: l.formDiscardBody,
              action: l.formDiscard,
              cancel: l.formKeep,
              danger: true,
            ) &&
            mounted) {
          setState(() => _dirty = false);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) this.context.pop();
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${isEdit ? l.actionEdit : l.actionCreate} · ${schema.label}',
          ),
        ),
        // الحفظ في متناول الإبهام، ثابت مهما طال النموذج.
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.m),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.actionSave),
                ),
              ),
            ),
          ),
        ),
        body: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUnfocus,
          onChanged: () {
            if (!_dirty) setState(() => _dirty = true);
          },
          child: NotificationListener<FieldTouched>(
            onNotification: (_) {
              if (!_dirty) setState(() => _dirty = true);
              return true;
            },
            child: LynList(
              children: [
                if (isEdit)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.s),
                    child: Text(
                      _existing!.display(schema),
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
                      icon: Icon(
                        _more ? LynIcons.minus : LynIcons.plus,
                        size: 18,
                      ),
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
        key: ValueKey('${f.key}@${_existing?.version}'),
        field: f,
        initialValue: _values[f.key],
        serverError: _serverErrors[f.key]?.join('\n'),
        record: _existing,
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
