/// تسجيل مراجعة الخطة: سؤال واحد لكل ما تأخر، ثم خلاصتها وموعد التالية.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/step_up_flow.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'company_parts.dart';
import 'plans_screens.dart' show PlanLine;

/// تسجيل مراجعة اليوم: لماذا تأخر كل ما تأخر، ثم خلاصتها وموعد التالية.
/// أرقامها من الخادم ساعة الحفظ لا مما على الشاشة.
class PlanReviewForm extends StatefulWidget {
  const PlanReviewForm({super.key, required this.plan});

  final String plan;

  @override
  State<PlanReviewForm> createState() => _PlanReviewFormState();
}

class _PlanReviewFormState extends State<PlanReviewForm> {
  final _view = GlobalKey<LoadViewState<J>>();
  final _why = <String, TextEditingController>{};
  final _focus = <String, FocusNode>{};
  final _note = TextEditingController();
  Map<String, String> _errors = const {};
  late DateTime? _next = _month();
  String? _nextError;
  bool _dirty = false, _saving = false;

  static DateTime _month() {
    final now = DateTime.now();
    final last = DateTime(now.year, now.month + 2, 0).day;
    return DateTime(now.year, now.month + 1, now.day > last ? last : now.day);
  }

  @override
  void dispose() {
    for (final c in [..._why.values, _note]) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  TextEditingController _text(String key) =>
      _why.putIfAbsent(key, TextEditingController.new);
  FocusNode _node(String key) => _focus.putIfAbsent(key, FocusNode.new);

  void _touch([String? key]) {
    if (_dirty && !_errors.containsKey(key)) return;
    setState(() {
      _dirty = true;
      _errors = {..._errors}..remove(key);
    });
  }

  Future<void> _pickNext() async {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day + 1);
    final d = await showDatePicker(
      context: context,
      initialDate: _next == null || _next!.isBefore(first) ? first : _next,
      firstDate: first,
      lastDate: DateTime(now.year + 3),
    );
    if (d == null || !mounted) return;
    setState(() {
      _next = d;
      _nextError = null;
      _dirty = true;
    });
  }

  Future<void> _save(J d) async {
    if (_saving) return;
    final l = context.l;
    final asks = [for (final a in d.o('review').l('asks')) a.str('key')];
    final blank = {
      for (final k in asks)
        if (_text(k).text.trim().isEmpty) k: l.planWhyMissing,
    };
    if (blank.isNotEmpty) {
      setState(() => _errors = blank);
      _node(blank.keys.first).requestFocus();
      return;
    }
    setState(() {
      _saving = true;
      _errors = const {};
      _nextError = null;
    });
    try {
      final note = _note.text.trim();
      await runWithStepUp(
        context,
        () => context.hub.ops.reviewPlan(widget.plan, {
          'why': {for (final k in asks) k: _text(k).text.trim()},
          'note': note.isEmpty ? null : note,
          'next_on': _next == null ? null : isoDay(_next!),
        }),
      );
      if (!mounted) return;
      _dirty = false;
      lynToast(context, l.planSaved);
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      await _refused(e, asks);
    } on NetworkException catch (e) {
      // ما كُتب يبقى، والحفظ ثانيةً يحمل مفتاحه: لا مراجعتان.
      if (mounted) lynToast(context, describeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// رد الخادم بجانب حقوله. وما تأخر بعد أن فُتحت الشاشة يُسأل عنه الآن.
  Future<void> _refused(ApiException e, List<String> asks) async {
    final l = context.l;
    final fields = e.code == ApiErrorCode.validationFailed
        ? e.fieldErrors
        : const <String, List<String>>{};
    final why = {
      for (final k in fields.keys)
        if (k.startsWith('why.')) k.substring(4): l.planWhyMissing,
    };
    setState(() {
      _errors = why;
      _nextError = fields.containsKey('next_on') ? l.planNextLater : null;
    });
    final moved = why.keys.any((k) => !asks.contains(k));
    lynToast(
      context,
      moved
          ? l.planMoved
          : why.isNotEmpty
          ? l.formFix(why.length)
          : _nextError ?? describeError(context, e),
      error: true,
    );
    // تغيرت الأرقام، أو رُوجعت بيد أخرى: الشاشة تقرأ الحال كما هو الآن.
    if (moved || (why.isEmpty && _nextError == null)) {
      await _view.currentState?.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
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
        appBar: AppBar(title: Text(l.planReviewTitle)),
        body: LoadView<J>(
          key: _view,
          load: () => context.hub.ops.plan(widget.plan),
          builder: (context, d, _) => d.o('review').b('may')
              ? _form(context, d)
              : LynList(
                  children: [
                    Text(l.planCannotReview, style: context.text.titleMedium),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context, J d) {
    final l = context.l;
    final lines = {for (final x in d.l('lines')) x.str('key'): x};
    final asks = d.o('review').l('asks');
    final next = _next;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.xl),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kReadable),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      serverText(context, d.str('name')),
                      style: context.text.headlineSmall,
                    ),
                    const SizedBox(height: Gap.xs),
                    Text(
                      serverText(context, d.str('sentence')),
                      style: context.text.bodyLarge,
                    ),
                    Text(l.planReviewNote, style: context.text.bodyMedium),
                    if (asks.isNotEmpty)
                      SectionHead(l.planLate, count: asks.length),
                    for (final a in asks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Gap.m),
                        child: Panel(
                          padding: EdgeInsets.zero,
                          child: PlanLine(
                            lines[a.str('key')] ?? J({'name': a.str('label')}),
                            today: d.str('as_of'),
                            answer: _ask(context, a.str('key')),
                          ),
                        ),
                      ),
                    SectionHead(l.planSummary),
                    TextField(
                      controller: _note,
                      minLines: 3,
                      maxLines: null,
                      maxLength: 3000,
                      buildCounter: counterNear,
                      onChanged: (_) => _touch(),
                      decoration: InputDecoration(
                        labelText: l.planSummaryHint,
                        alignLabelWithHint: true,
                      ),
                    ),
                    SectionHead(l.planNextHead),
                    OutlinedButton.icon(
                      onPressed: _pickNext,
                      icon: const Icon(LynIcons.calendarDays, size: 18),
                      label: Text(
                        next == null ? l.planSetNext : context.date(next),
                      ),
                    ),
                    if (_nextError case final e?)
                      Padding(
                        padding: const EdgeInsets.only(top: Gap.xs),
                        child: Text(
                          e,
                          style: context.text.bodySmall!.copyWith(
                            color: context.lyn.bad,
                          ),
                        ),
                      ),
                    if (next != null)
                      TextButton(
                        onPressed: () => setState(() {
                          _next = null;
                          _nextError = null;
                          _dirty = true;
                        }),
                        child: Text(l.planNoNext),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.m),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : () => _save(d),
                child: _saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l.planSave),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _ask(BuildContext context, String key) => Padding(
    padding: const EdgeInsets.only(top: Gap.m),
    child: TextField(
      controller: _text(key),
      focusNode: _node(key),
      minLines: 2,
      maxLines: null,
      maxLength: 1000,
      buildCounter: counterNear,
      textInputAction: TextInputAction.newline,
      onChanged: (_) => _touch(key),
      decoration: InputDecoration(
        labelText: context.l.planWhy,
        alignLabelWithHint: true,
        errorText: _errors[key],
      ),
    ),
  );
}
