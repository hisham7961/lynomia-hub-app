/// خطط الاستمرارية: متى تُمرَّن كل خطة وهل تعود الخدمة في زمنها، وتسجيل تمرين.
/// الكتابة والاعتماد في الويب.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/step_up_flow.dart';
import '../../core/ui/writing.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'company_parts.dart';
import 'compliance_screens.dart' show Verdict, planTone, whenText;

String _next(BuildContext context, J p) => whenText(
  context,
  p.s('due'),
  p.i('days'),
  next: context.l.contNext,
  was: context.l.contNextWas,
);

String _last(BuildContext context, J p) {
  final e = p.o('last');
  // «لم تُتمرَّن بعد» تقولها حالها نفسها.
  if (!e.has('day') && p.str('state') == 'untried') return '';
  return e.has('day')
      ? context.l.contLast(
          dayText(context, e.str('day')),
          e.str('outcome_label'),
        )
      : context.l.contNever;
}

/// زمن بالدقائق كما يُقال: «6 ساعات و40 دقيقة».
String _spent(BuildContext context, int minutes) {
  final l = context.l;
  final h = minutes ~/ 60, m = minutes % 60;
  return h == 0
      ? l.minutesN(m)
      : m == 0
      ? l.hoursN(h)
      : l.hoursMinutes(l.hoursN(h), l.minutesN(m));
}

Tone _outcome(String key) => switch (key) {
  'passed' => Tone.ok,
  'partly' => Tone.warn,
  _ => Tone.bad,
};

class ContinuityScreen extends StatefulWidget {
  const ContinuityScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company.
  final Map<String, String> initial;

  @override
  State<ContinuityScreen> createState() => _ContinuityScreenState();
}

class _ContinuityScreenState extends State<ContinuityScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late String _company = widget.initial['company'] ?? '';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.contTitle)),
      body: LoadView<J>(
        key: _view,
        load: () => context.hub.ops.continuity(_company),
        builder: (context, d, reload) {
          final items = d.l('items');
          final company = d.str('company');
          return LynList(
            children: [
              CompanyChip(
                d,
                onPick: (v) {
                  setState(() => _company = v);
                  unawaited(_view.currentState?.reload());
                },
              ),
              const SizedBox(height: Gap.s),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: EmptyView(message: l.contNone, hint: l.contWeb),
                )
              else
                Panel.rows([
                  for (final p in items)
                    _PlanRow(
                      p,
                      onTap: () async {
                        await context.push('/ops/continuity/${p.str('id')}');
                        if (context.mounted) await reload();
                      },
                    ),
                ]),
              FollowUp(
                d.o('followup'),
                about: company,
                create: (input) => context.hub.ops.dutiesFollowUp(
                  'continuity',
                  {'company': company, ...input},
                ),
                reject: (why) => context.hub.ops.rejectDutiesFollowUp(
                  'continuity',
                  company,
                  why,
                ),
                reload: reload,
                ownTitle: l.contOwnTask,
                proposedNote: l.dutyProposedNote,
                rejected: l.customersRejected,
              ),
              if (items.isNotEmpty) ...[
                const SizedBox(height: Gap.xl),
                Text(l.contWeb, style: context.text.bodySmall),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// خطة: حالها، وما تغطيه، وموعد تمرينها وآخره، وما قد يبطئها.
class _PlanRow extends StatelessWidget {
  const _PlanRow(this.p, {required this.onTap});

  final J p;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final small = context.text.bodySmall;
    final draft = !p.has('version');
    final slower = p.i('slower');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NameWithState(
              p.str('title'),
              serverText(context, p.str('state_label')),
              tone: planTone(p.str('state')),
            ),
            if (p.s('covers') case final covers?)
              Text(serverText(context, covers), style: context.text.bodyMedium),
            if (!draft) ...[
              Text(
                [
                  _next(context, p),
                  _last(context, p),
                ].where((s) => s.isNotEmpty).join('\n'),
                style: small,
              ),
              if (slower > 0)
                Text(
                  l.contSlowerN(slower),
                  style: small!.copyWith(color: context.lyn.fg(Tone.bad)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// الخطة: هل يُعتمد عليها اليوم، وبكم تعود، وما يبطئها، وتمارينها.
class ContinuityPlanScreen extends StatelessWidget {
  const ContinuityPlanScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.contPlan)),
      body: LoadView<J>(
        load: () => context.hub.ops.continuityPlan(id),
        builder: (context, d, reload) {
          final p = d.o('plan');
          final draft = !p.has('version');
          final done = d.l('exercises');
          final record = d.b('can_record') && !draft
              ? Padding(
                  padding: const EdgeInsets.only(top: Gap.l),
                  child: FilledButton(
                    onPressed: () async {
                      await context.push('/ops/continuity/$id/exercise');
                      if (context.mounted) await reload();
                    },
                    child: Text(l.contRecord),
                  ),
                )
              : null;
          return LynList(
            children: [
              Verdict(
                tone: planTone(p.str('state')),
                name: p.str('title'),
                verdict: p.str('state_label'),
                lines: [if (draft) l.contDraft else p.s('covers')],
                when: _next(context, p),
              ),
              ?record,
              if (!draft) ...[
                const SizedBox(height: Gap.l),
                _Limits(p),
                ..._deps(context, p),
                SectionHead(l.contExercises, count: done.length),
                if (done.isEmpty)
                  Panel(
                    child: Text(l.contNever, style: context.text.bodyMedium),
                  )
                else
                  Panel.rows([for (final e in done) _Exercise(e)]),
              ],
              const SizedBox(height: Gap.xl),
              OutlinedButton(
                onPressed: () => context.push('/r/policies/$id'),
                child: Text(l.proofOpenRecord),
              ),
              const SizedBox(height: Gap.l),
              Text(l.contWeb, style: context.text.bodySmall),
            ],
          );
        },
      ),
    );
  }
}

/// أزمنة الخطة الثلاثة. وما حُجب يُقال محجوباً لا صفراً.
class _Limits extends StatelessWidget {
  const _Limits(this.p);

  final J p;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // ما تغطيه الخطة لازم لاعتمادها: غيابه حجب، وغياب زمن وحده لم يُكتب.
    String hours(String key) => p.has(key)
        ? l.hoursN(p.i(key))
        : p.has('covers')
        ? l.contUnwritten
        : l.contHidden;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FigureRow(l.contRto, hours('rto_hours')),
          FigureRow(l.contRpo, hours('rpo_hours')),
          if (p.has('every_days'))
            FigureRow(l.contEvery, l.daysN(p.i('every_days'))),
          FigureRow(l.contVersion, ltr('${p.i('version')}')),
        ],
      ),
    );
  }
}

/// ما تعتمد عليه الخطة على مقياس واحد، وعلامته زمن الخطة: ما تجاوزها يبطئها.
List<Widget> _deps(BuildContext context, J p) {
  final l = context.l;
  final c = context.lyn;
  final all = p.l('deps');
  final hidden = p.i('deps_hidden');
  final timed = all.where((x) => x.has('rto_hours')).toList();
  final rto = p.n('rto_hours');
  final max = timed.fold(
    rto,
    (m, x) => x.n('rto_hours') > m ? x.n('rto_hours') : m,
  );
  return [
    SectionHead(l.contDeps, count: all.isEmpty ? null : all.length),
    if (timed.isNotEmpty && p.has('rto_hours'))
      Padding(
        padding: const EdgeInsets.only(bottom: Gap.m),
        child: Text(l.contDepsNote, style: context.text.bodySmall),
      ),
    if (all.isEmpty && hidden == 0)
      Panel(
        child: Text(
          p.has('covers') ? l.contDepsNone : l.contHidden,
          style: context.text.bodyMedium,
        ),
      ),
    if (all.isNotEmpty)
      Panel.rows([
        for (final x in all)
          InkWell(
            onTap: () => context.push('/r/deps/${x.str('id')}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: Gap.m,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (x.b('slower'))
                    NameWithState(x.str('title'), l.contSlower, tone: Tone.bad)
                  else
                    Text(
                      serverText(context, x.str('title')),
                      style: context.text.titleSmall,
                    ),
                  if (x.has('rto_hours')) ...[
                    const SizedBox(height: Gap.xs),
                    ScaleBar(
                      value: x.n('rto_hours'),
                      max: max,
                      mark: p.has('rto_hours') ? rto : null,
                      // زمن محجوب لا يُحكم به: لا أخضر ولا أحمر.
                      color: x.b('slower')
                          ? c.bad
                          : x.has('slower')
                          ? c.ok
                          : c.ink3,
                    ),
                    const SizedBox(height: Gap.xs),
                  ],
                  Text(
                    x.has('rto_hours')
                        ? l.contRtoIs(l.hoursN(x.i('rto_hours')))
                        : x.m.containsKey('slower') && !x.has('slower')
                        ? l.contDepHidden
                        : l.contDepNoTime,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ]),
    if (hidden > 0)
      Padding(
        padding: const EdgeInsets.only(top: Gap.s),
        child: Text(l.contDepsHidden(hidden), style: context.text.bodySmall),
      ),
  ];
}

/// تمرين: يومه ونوعه ونتيجته، وزمن العودة مقابل زمن الخطة، وما كشفه.
class _Exercise extends StatelessWidget {
  const _Exercise(this.e);

  final J e;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final small = context.text.bodySmall;
    final late = e.has('in_time') && !e.b('in_time');
    final hidden = e.str('found') == '•••';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NameWithState(
            dayText(context, e.str('day')),
            serverText(context, e.str('outcome_label')),
            tone: _outcome(e.str('outcome')),
          ),
          Text(
            listed(context, [
              e.str('kind_label'),
              l.contOnVersion(e.i('version')),
            ]),
            style: small,
          ),
          if (e.has('took_minutes'))
            Text(
              listed(context, [
                l.contTook(_spent(context, e.i('took_minutes'))),
                if (e.has('in_time')) late ? l.contOverTime : l.contInTime,
              ]),
              style: context.text.bodyMedium!.copyWith(
                color: late ? context.lyn.fg(Tone.bad) : context.lyn.ink,
              ),
            ),
          if (e.s('found') case final found?)
            Text(
              l.contFound(hidden ? l.contHidden : serverText(context, found)),
              style: context.text.bodyMedium,
            ),
        ],
      ),
    );
  }
}

/// تسجيل تمرين: متى وكيف وما النتيجة، وزمن العودة إن قيس، وما كشفه، ومهمة له.
class ExerciseForm extends StatefulWidget {
  const ExerciseForm({super.key, required this.plan});

  final String plan;

  @override
  State<ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<ExerciseForm> {
  final _page = GlobalKey<WritingPageState>();
  final _hours = TextEditingController(), _minutes = TextEditingController();
  final _found = TextEditingController();
  final _foundAt = FocusNode();
  DateTime _day = _today();
  DateTime _due = _today().add(const Duration(days: 14));
  String _kind = '', _outcome = '', _who = '';
  bool _task = false, _dirty = false, _saving = false;
  Map<String, String> _errors = const {};

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    for (final c in [_hours, _minutes, _found]) {
      c.dispose();
    }
    _foundAt.dispose();
    super.dispose();
  }

  void _set(String field, VoidCallback change) => setState(() {
    change();
    _dirty = true;
    _errors = {..._errors}..remove(field);
  });

  bool get _table => _kind == 'tabletop';

  int? get _took {
    final h = int.tryParse(_hours.text.trim()) ?? 0;
    final m = int.tryParse(_minutes.text.trim()) ?? 0;
    return _table || h * 60 + m == 0 ? null : h * 60 + m;
  }

  void _wrong(Map<String, String> errors) {
    setState(() => _errors = errors);
    lynToast(context, errors.values.first, error: true);
    if (errors.keys.first != 'found') return;
    // رد الخادم يصل والحقول مقفلة: يُركَّز بعد أن تُفتح.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _foundAt.requestFocus();
    });
  }

  Future<void> _save(J d) async {
    if (_saving) return;
    final l = context.l;
    final found = _found.text.trim();
    // ما اختير قبل أن يسحب الخادم إذنه لا يُرسل بعده.
    final task = _task && d.b('can_open_task');
    final missing = {
      if (_kind.isEmpty) 'kind': l.exKindMissing,
      if (_outcome.isEmpty) 'outcome': l.exOutcomeMissing,
      // ما لم ينجح يُكتب، والمهمة تُفتح لشيء مكتوب.
      if (found.isEmpty)
        if (_outcome.isNotEmpty && _outcome != 'passed')
          'found': l.exFoundMissing
        else if (task)
          'found': l.exFoundForTask,
    };
    if (missing.isNotEmpty) return _wrong(missing);
    setState(() {
      _saving = true;
      _errors = const {};
    });
    J? r;
    final body = {
      'day': isoDay(_day),
      'kind': _kind,
      'outcome': _outcome,
      'took_minutes': _took,
      'found': found.isEmpty ? null : found,
      if (task) ...{
        'open_task': true,
        'assignee_id': _who.isEmpty ? null : _who,
        'task_due': isoDay(_due),
      },
    };
    try {
      await runWithStepUp(
        context,
        () async => r = await context.hub.ops.recordExercise(widget.plan, body),
      );
      if (!mounted) return;
      final opened = r?.s('task_id');
      final router = GoRouter.of(context);
      lynToast(
        context,
        opened == null ? l.exSaved : l.exSavedTask,
        action: opened == null
            ? null
            : SnackBarAction(
                label: l.actionOpen,
                onPressed: () => router.push('/r/tasks/$opened'),
              ),
      );
      closePage(context);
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
      // ما كُتب يبقى، والحفظ ثانيةً يحمل مفتاحه: لا تمرينان.
      if (mounted) lynToast(context, describeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => WritingPage(
    key: _page,
    title: context.l.exTitle,
    load: () => context.hub.ops.continuityPlan(widget.plan),
    allowed: (d) => d.b('can_record') && d.o('plan').has('version'),
    denied: context.l.exCannot,
    fields: _fields,
    action: context.l.exSave,
    dirty: _dirty,
    saving: _saving,
    onSave: _save,
  );

  List<Widget> _fields(BuildContext context, J d) {
    final l = context.l;
    final today = _today();
    return [
      Text(
        serverText(context, d.o('plan').str('title')),
        style: context.text.headlineSmall,
      ),
      const SizedBox(height: Gap.l),
      DayField(
        l.exDay,
        value: _day,
        clearable: false,
        // قبل أول اعتماد لا يُقبل تمرين.
        first: switch (d.at('record_from')) {
          final from? when !from.isAfter(today) => from,
          _ => DateTime(today.year - 10),
        },
        last: today,
        error: _errors['day'],
        onChanged: (v) => _set('day', () => _day = v ?? _day),
      ),
      _choice(l.exKind, 'kind', d.l('kinds'), _kind, (v) => _kind = v),
      _choice(
        l.exOutcome,
        'outcome',
        d.l('outcomes'),
        _outcome,
        (v) => _outcome = v,
      ),
      const SizedBox(height: Gap.xl),
      if (_table)
        Text(l.exTableNote, style: context.text.bodyMedium)
      else ...[
        Text(l.exTook, style: context.text.titleSmall),
        const SizedBox(height: Gap.s),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, c) in [
              (l.exHours, _hours),
              (l.exMinutes, _minutes),
            ]) ...[
              if (c == _minutes) const SizedBox(width: Gap.m),
              Expanded(
                child: TextField(
                  controller: c,
                  keyboardType: TextInputType.number,
                  inputFormatters: digits(5),
                  onChanged: (_) => _set('took_minutes', () {}),
                  decoration: InputDecoration(labelText: label),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: Gap.xs),
        if (_errors['took_minutes'] == null)
          Text(l.exTookHint, style: context.text.bodySmall),
      ],
      FieldError(_errors['took_minutes']),
      const SizedBox(height: Gap.xl),
      TextField(
        controller: _found,
        focusNode: _foundAt,
        minLines: 3,
        maxLines: null,
        inputFormatters: const [ServerLimit(5000)],
        buildCounter: limitCounter(_found, 5000, near: true),
        onChanged: (_) => _set('found', () {}),
        decoration: InputDecoration(
          labelText: l.exFound,
          alignLabelWithHint: true,
          errorText: _errors['found'],
        ),
      ),
      if (d.b('can_open_task')) ...[
        const SizedBox(height: Gap.s),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.exTask, style: context.text.titleSmall),
          value: _task,
          onChanged: (v) => _set('open_task', () => _task = v),
        ),
        if (_task) ...[
          const SizedBox(height: Gap.s),
          DropdownButtonFormField<String>(
            initialValue: _who,
            isExpanded: true,
            style: context.text.bodyLarge,
            decoration: InputDecoration(
              labelText: l.salesTaskWho,
              errorText: _errors['assignee_id'],
            ),
            items: [
              DropdownMenuItem(value: '', child: Text(l.salesTaskNobody)),
              for (final u in d.l('assignees'))
                DropdownMenuItem(
                  value: u.str('id'),
                  child: Text(u.str('name')),
                ),
            ],
            onChanged: (v) => _set('assignee_id', () => _who = v ?? ''),
          ),
          const SizedBox(height: Gap.m),
          DayField(
            l.exTaskDue,
            value: _due,
            clearable: false,
            first: today,
            last: DateTime(today.year + 3),
            error: _errors['task_due'],
            onChanged: (v) => _set('task_due', () => _due = v ?? _due),
          ),
        ],
      ],
    ];
  }

  /// خيارات قليلة كلها ظاهرة، كما سماها الخادم.
  Widget _choice(
    String title,
    String field,
    List<J> options,
    String value,
    ValueChanged<String> pick,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: Gap.xl),
      Text(title, style: context.text.titleSmall),
      const SizedBox(height: Gap.s),
      Wrap(
        spacing: Gap.s,
        runSpacing: Gap.xs,
        children: [
          for (final o in options)
            ChoiceChip(
              label: Text(serverText(context, o.str('label'))),
              selected: value == o.str('key'),
              onSelected: (_) => _set(field, () => pick(o.str('key'))),
            ),
        ],
      ),
      FieldError(_errors[field]),
    ],
  );
}
