/// الموظفون الرقميون: من هم، وما بيدهم الآن، وما ينتظر إنساناً، والإيقاف. ثم
/// المهمة بجولاتها: مسودة بمصادرها يقبلها إنسان أو يعيدها بسبب. الشروط والإسناد
/// وإعادة التشغيل لا نقطة لها في العقد، فيُقال إنها في Hub على الويب.
library;

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/record_view.dart' show groupNum;
import 'company_parts.dart';

const kRobot = '🤖';

/// كلفة بدقة الخادم بلا أصفار لا تقول شيئاً: `0.0010` هي 0.001.
String _cost(BuildContext context, String raw, String currency) {
  final v = ltr(groupNum(Decimal.tryParse(raw)?.toString() ?? raw));
  return currency == 'USD' ? context.l.wfUsd(v) : '$v $currency';
}

Tone _runTone(String state) => switch (state) {
  'review' || 'held' => Tone.warn,
  'blocked' => Tone.bad,
  'accepted' => Tone.ok,
  _ => Tone.neutral,
};

/// حاله الآن بكلمة، ثم سببها أو ما بيده. موقوف لا يُقال عنه إنه يعمل، ولا من
/// نماذجه نفسها لا تعمل ([off]).
({String label, Tone tone, String? about}) _standing(
  BuildContext context,
  J e,
  String? off,
) {
  final l = context.l;
  final now = e.o('now');
  if (e.str('state') != 'active') {
    return (
      label: e.str('state_label'),
      tone: Tone.neutral,
      about: e.has('draft_terms')
          ? l.wfDraftTerms(e.o('draft_terms').i('number'))
          : null,
    );
  }
  if (e.has('hold')) {
    return (label: l.wfHeld, tone: Tone.warn, about: e.o('hold').s('why'));
  }
  if (e.has('stopped_why') || off != null) {
    return (label: l.wfIdle, tone: Tone.warn, about: e.s('stopped_why'));
  }
  if (now.has('id')) {
    return (
      label: now.str('state_label'),
      tone: Tone.info,
      about: now.s('task') ?? l.wfHiddenTask,
    );
  }
  return (label: l.wfNoWork, tone: Tone.ok, about: null);
}

/// فعل بسبب مكتوب: ورقته، ثم الكتابة مرة واحدة، ثم قراءة الحال من جديد. وما كُتب
/// يبقى للمحاولة التالية من الفعل نفسه إن فشل الإرسال.
mixin _ByReason<W extends StatefulWidget> on State<W> {
  bool busy = false;
  final _kept = <String, String>{};

  Future<void> once(
    Future<void> Function() reload,
    Future<void> Function() op,
  ) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await op();
      await reload();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> byReason(
    Future<void> Function() reload, {
    required String title,
    required String label,
    required String action,
    required String done,
    required Future<J> Function(String why) send,
    int max = 300,
  }) async {
    if (busy) return;
    final why = await lynPrompt(
      context,
      title: title,
      label: label,
      action: action,
      initial: _kept[title],
      maxLines: 3,
      maxLength: max,
    );
    if (why == null || !mounted) return;
    _kept[title] = why;
    await once(reload, () async {
      if (await lynRun(context, () => send(why), done: done)) {
        _kept.remove(title);
      }
    });
  }

  Future<void> lift(J hold, Future<void> Function() reload) => byReason(
    reload,
    title: context.l.wfLift,
    label: context.l.wfLiftWhy,
    action: context.l.wfLift,
    done: context.l.wfLifted,
    send: (why) => context.hub.ops.liftWorkforceHold(hold.str('id'), why),
  );

  Future<void> stop(
    Map<String, String?> what,
    String who,
    Future<void> Function() reload,
  ) => byReason(
    reload,
    title: context.l.wfStopTitle(who),
    label: context.l.wfStopWhy,
    action: context.l.wfStopNow,
    done: context.l.wfStopped,
    send: (why) => context.hub.ops.holdWorkforce({...what, 'why': why}),
  );
}

/// إيقاف قائم: سببه ومن أمر به ومتى، ورفعه لمن يملكه.
class _Hold extends StatelessWidget {
  const _Hold(this.h, this.title, {this.wide, this.onLift});

  final J h;
  final String title;

  /// ما يشمله إن كان أوسع من هذا الموظف.
  final String? wide;
  final VoidCallback? onLift;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.m),
      child: Panel(
        tone: Tone.warn,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  LynIcons.pause,
                  size: 20,
                  color: context.lyn.fg(Tone.warn),
                ),
                const SizedBox(width: Gap.s),
                Expanded(child: Text(title, style: context.text.titleSmall)),
              ],
            ),
            const SizedBox(height: Gap.s),
            Text(
              serverText(context, h.str('why')),
              style: context.text.bodyMedium!.copyWith(color: context.lyn.ink),
            ),
            const SizedBox(height: Gap.xs),
            Text(
              listed(context, [
                if (h.s('by') case final by?) l.wfHeldBy(by),
                context.ago(h.at('at')),
              ]),
              style: context.text.bodySmall,
            ),
            if (wide != null)
              Text(
                l.wfHeldWide(serverText(context, wide!)),
                style: context.text.bodySmall,
              ),
            if (h.b('can_lift')) ...[
              const SizedBox(height: Gap.m),
              OutlinedButton(onPressed: onLift, child: Text(l.wfLift)),
            ],
          ],
        ),
      ),
    );
  }
}

/// كلفة الشهر على سقفه. وما لا تُعرف كلفته يُقال ولا يُحسب صفراً.
class _Cost extends StatelessWidget {
  const _Cost(this.m, {this.total = false});

  final J m;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cur = m.str('currency');
    final month = _cost(context, m.str('month'), cur);
    final part = m.n('cap') > 0 ? m.n('month') / m.n('cap') : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          m.has('cap')
              ? l.wfMonthOf(month, _cost(context, m.str('cap'), cur))
              : l.wfMonth(month),
          style: context.text.bodySmall,
        ),
        if (part != null) ...[
          const SizedBox(height: 6),
          Meter(part, hue: part >= .8 ? Hue.coral : Hue.aqua, height: 6),
        ],
        if (total) ...[
          const SizedBox(height: Gap.xs),
          Text(
            l.wfCostTotal(_cost(context, m.str('total'), cur)),
            style: context.text.bodySmall,
          ),
        ],
        if (m.i('unknown') > 0)
          Text(l.wfUnknownCalls(m.i('unknown')), style: context.text.bodySmall),
      ],
    );
  }
}

class WorkforceScreen extends StatefulWidget {
  const WorkforceScreen({super.key});

  @override
  State<WorkforceScreen> createState() => _WorkforceScreenState();
}

class _WorkforceScreenState extends State<WorkforceScreen> with _ByReason {
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.wfTitle)),
      body: LoadView<J>(
        load: context.hub.ops.workforce,
        emptyWhen: (d) =>
            d.l('employees').isEmpty &&
            d.l('waiting').isEmpty &&
            d.l('holds').isEmpty,
        emptyMessage: l.wfEmpty,
        emptyHint: l.wfEmptyHint,
        builder: (context, d, reload) {
          final off = d.s('not_working');
          final all = d.l('employees'), waiting = d.l('waiting');
          bool gone(J e) => e.str('state') == 'retired';
          final crew = [...all.where((e) => !gone(e))];
          // ما يتغير في الصفحة التالية يُقرأ من جديد عند العودة.
          Future<void> open(String path) async {
            await context.push(path);
            if (context.mounted) await reload();
          }

          return LynList(
            children: [
              Text(l.wfIntro, style: context.text.bodyMedium),
              const SizedBox(height: Gap.m),
              if (off != null) NoticeBar(l.wfOffAll(serverText(context, off))),
              for (final h in d.l('holds'))
                _Hold(
                  h,
                  h.str('scope') == 'company'
                      ? l.wfHeldCompany(h.str('company'))
                      : l.wfHeldAll,
                  onLift: busy ? null : () => lift(h, reload),
                ),
              if (waiting.isNotEmpty) ...[
                SectionHead(l.wfWaiting, count: waiting.length),
                Panel.rows([
                  for (final w in waiting)
                    LynRow(
                      glyph: switch (w.str('kind')) {
                        'terms' => '📜',
                        'review' => '📝',
                        _ => '⏸',
                      },
                      tone: w.str('kind') == 'blocked' ? Tone.bad : Tone.warn,
                      title: serverText(
                        context,
                        w.s('title') ?? l.wfHiddenTask,
                      ),
                      titleLines: 2,
                      subtitle: [
                        w.str('name'),
                        w.str('label'),
                        ?w.s('why'),
                      ].join(' · '),
                      subtitleLines: 4,
                      onTap: () => open(
                        w.has('task_id')
                            ? '/ops/workforce/tasks/${w.str('task_id')}'
                            : '/ops/workforce/${w.str('deployment_id')}',
                      ),
                    ),
                ]),
              ],
              if (crew.isNotEmpty) ...[
                SectionHead(l.wfCrew, count: crew.length),
                Panel.rows([
                  for (final e in crew)
                    _Employee(
                      e,
                      off: off,
                      onTap: () => open('/ops/workforce/${e.str('id')}'),
                    ),
                ]),
              ],
              if (all.any(gone)) ...[
                SectionHead(l.wfRetired),
                Panel.rows([
                  for (final e in all.where(gone))
                    LynRow(
                      glyph: kRobot,
                      title: e.str('name'),
                      subtitle:
                          '${e.str('role_label')} · ${e.o('company').str('name')}',
                      onTap: () => open('/ops/workforce/${e.str('id')}'),
                    ),
                ]),
              ],
              if (crew.isNotEmpty && d.l('can_stop').isNotEmpty) ...[
                SectionHead(l.wfStopWider),
                Panel.rows([
                  for (final s in d.l('can_stop'))
                    LynRow(
                      icon: LynIcons.pause,
                      title: s.str('label'),
                      titleLines: 3,
                      onTap: busy
                          ? null
                          : () => stop(
                              {
                                'scope': s.str('scope'),
                                'company': s.s('company_id'),
                              },
                              s.str('label'),
                              reload,
                            ),
                    ),
                ]),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// موظف في القائمة: من هو، وحاله الآن بسببه، وكلفة شهره.
class _Employee extends StatelessWidget {
  const _Employee(this.e, {required this.off, required this.onTap});

  final J e;
  final String? off;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final at = _standing(context, e, off);
    final waiting = e.i('waiting');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(glyph: kRobot, tone: at.tone),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(e.str('name'), style: context.text.titleMedium),
                  Text(
                    listed(context, [
                      e.str('role_label'),
                      e.o('company').str('name'),
                    ]),
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(height: Gap.s),
                  Wrap(
                    spacing: Gap.s,
                    runSpacing: Gap.xs,
                    children: [
                      StatusPill(at.label, tone: at.tone),
                      if (waiting > 0)
                        StatusPill(l.wfWaitingN(waiting), tone: Tone.warn),
                    ],
                  ),
                  const SizedBox(height: Gap.xs),
                  if (at.about case final about?)
                    Text(
                      serverText(context, about),
                      style: context.text.bodyMedium!.copyWith(
                        color: context.lyn.ink,
                      ),
                    ),
                  _Responsible(e),
                  if (e.str('state') == 'active' && e.has('cost')) ...[
                    const SizedBox(height: Gap.s),
                    _Cost(e.o('cost')),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Responsible extends StatelessWidget {
  const _Responsible(this.e);

  final J e;

  @override
  Widget build(BuildContext context) =>
      Text(switch (e.o('responsible').s('name')) {
        final name? => context.l.wfResponsible(name),
        _ => context.l.wfNoResponsible,
      }, style: context.text.bodySmall);
}

/// صفحة الموظف: حاله، وما ينتظر، وعمله، وشروطه السارية بنصها، وكلفته، وإيقافه.
class WorkforceEmployeeScreen extends StatefulWidget {
  const WorkforceEmployeeScreen({super.key, required this.id});

  final String id;

  @override
  State<WorkforceEmployeeScreen> createState() =>
      _WorkforceEmployeeScreenState();
}

class _WorkforceEmployeeScreenState extends State<WorkforceEmployeeScreen>
    with _ByReason {
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.wfDigital)),
      body: LoadView<J>(
        load: () => context.hub.ops.workforceEmployee(widget.id),
        builder: (context, d, reload) {
          final e = d.o('employee'), terms = d.o('terms');
          final off = e.s('stopped_why') ?? d.s('not_working');
          final at = _standing(context, e, off);
          final hold = e.o('hold'), draft = e.o('draft_terms');
          final active = e.str('state') == 'active';
          final runs = d.l('runs');
          return LynList(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconTile(glyph: kRobot, tone: at.tone, size: 56),
                  const SizedBox(width: Gap.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.str('name'), style: context.text.headlineSmall),
                        Text(
                          l.wfAt(
                            e.str('role_label'),
                            e.o('company').str('name'),
                          ),
                          style: context.text.bodyMedium,
                        ),
                        _Responsible(e),
                        const SizedBox(height: Gap.s),
                        StatusPill(at.label, tone: at.tone),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.m),
              Text(
                serverText(context, e.str('about')),
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: Gap.m),
              if (e.has('hold'))
                _Hold(
                  hold,
                  l.wfHeldOne,
                  wide: hold.str('scope') == 'deployment'
                      ? null
                      : hold.str('scope_label'),
                  onLift: busy ? null : () => lift(hold, reload),
                )
              else if (active && off != null)
                NoticeBar(l.wfOff(serverText(context, off))),
              if (e.has('draft_terms')) ...[
                SectionHead(l.wfDraftTerms(draft.i('number'))),
                Panel(
                  child: Text(
                    draft.b('can_decide') ? l.wfDraftMine : l.wfDraftOther,
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
              SectionHead(l.wfWork),
              if (runs.isEmpty)
                Panel(child: Text(l.wfNoRuns, style: context.text.bodyMedium))
              else
                Panel.rows([
                  for (final r in runs)
                    _Run(
                      r,
                      onTap: r.s('task_id') == null
                          ? null
                          : () async {
                              await context.push(
                                '/ops/workforce/tasks/${r.str('task_id')}',
                              );
                              if (context.mounted) await reload();
                            },
                    ),
                ]),
              if (d.has('terms')) ...[
                SectionHead(l.wfTerms(terms.i('number'))),
                Panel(child: _Terms(terms)),
              ],
              if (e.has('cost') && e.str('state') != 'draft') ...[
                SectionHead(l.wfCost),
                Panel(child: _Cost(e.o('cost'), total: true)),
              ],
              if (e.o('can').b('hold')) ...[
                const SizedBox(height: Gap.xl),
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => stop(
                          {'scope': 'deployment', 'deployment': e.str('id')},
                          e.str('name'),
                          reload,
                        ),
                  icon: const Icon(LynIcons.pause, size: 18),
                  label: Text(l.wfStop),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// جولة في سجل عمله: مهمتها، وأين وصلت، ولماذا.
class _Run extends StatelessWidget {
  const _Run(this.r, {this.onTap});

  final J r;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    serverText(context, r.s('task') ?? l.wfHiddenTask),
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: Gap.xs),
                  Wrap(
                    spacing: Gap.s,
                    runSpacing: Gap.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusPill(
                        r.str('state_label'),
                        tone: _runTone(r.str('state')),
                      ),
                      Text(
                        listed(context, [
                          l.wfRound(r.i('round')),
                          if (r.b('by_itself')) l.wfByItself,
                          context.ago(r.at('at')),
                        ]),
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                  if (r.s('why') case final why?)
                    Text(
                      serverText(context, why),
                      style: context.text.bodySmall,
                    ),
                ],
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: Gap.s),
              Icon(LynIcons.chevronRight, size: 18, color: context.lyn.ink3),
            ],
          ],
        ),
      ),
    );
  }
}

/// الشروط السارية كما اعتُمدت. ومن المسؤول في رأس الصفحة.
class _Terms extends StatelessWidget {
  const _Terms(this.t);

  final J t;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final at = t.at('decided_at');
    final facts = [
      (l.wfTermsReads, [for (final s in t.l('skills')) s.str('label')]),
      (l.wfTermsLevel, [t.str('level_label')]),
      (l.wfTermsCadence, [t.str('cadence_label')]),
      (
        l.wfTermsCap,
        [
          l.wfTermsCaps(
            _cost(context, t.str('run_cap'), 'USD'),
            _cost(context, t.str('month_cap'), 'USD'),
          ),
        ],
      ),
      (l.wfTermsGuide, t.str('instructions').split('\n')),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (label, lines) in facts)
          if (lines.any((s) => s.trim().isNotEmpty))
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: Gap.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(label, style: context.text.bodySmall),
                    for (final s in lines.where((s) => s.trim().isNotEmpty))
                      Text(
                        serverText(context, s.trim()),
                        style: context.text.bodyMedium!.copyWith(
                          color: context.lyn.ink,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        for (final by in [
          if (t.s('written_by') case final by?) l.wfTermsWritten(by),
          if (t.s('decided_by') case final by? when at != null)
            l.wfTermsApproved(by, context.date(at)),
        ])
          Text(by, style: context.text.bodySmall),
      ],
    );
  }
}

/// عمل الموظف الرقمي على مهمة: الجولة الأخيرة كاملة وقرارها، ثم ما سبقها.
/// بابها رؤية المهمة لا القسم.
class WorkforceTaskScreen extends StatefulWidget {
  const WorkforceTaskScreen({super.key, required this.task});

  final String task;

  @override
  State<WorkforceTaskScreen> createState() => _WorkforceTaskScreenState();
}

class _WorkforceTaskScreenState extends State<WorkforceTaskScreen>
    with _ByReason {
  Future<void> _accept(J task, J round, Future<void> Function() reload) async {
    final l = context.l;
    if (busy ||
        !await lynConfirm(
          context,
          title: l.wfAcceptAsk,
          body: l.wfAcceptBody(task.str('title')),
          action: l.wfAcceptDo,
          cancel: l.actionCancel,
        ) ||
        !mounted) {
      return;
    }
    await once(
      reload,
      () => lynRun(
        context,
        () => context.hub.ops.acceptWorkforceRun(round.str('id')),
        done: l.wfAccepted,
      ),
    );
  }

  Future<void> _return(J round, Future<void> Function() reload) => byReason(
    reload,
    title: context.l.wfReturn,
    label: context.l.wfReturnWhy,
    action: context.l.wfReturnDo,
    done: context.l.wfReturned,
    max: 1000,
    send: (why) => context.hub.ops.returnWorkforceRun(round.str('id'), why),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.wfTaskTitle)),
      body: LoadView<J>(
        load: () => context.hub.ops.workforceTask(widget.task),
        builder: (context, d, reload) {
          final task = d.o('task'), rounds = d.l('rounds');
          return LynList(
            children: [
              Text(
                serverText(context, task.str('title')),
                style: context.text.headlineSmall,
              ),
              const SizedBox(height: Gap.s),
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusPill(task.str('status')),
                  LinkChip(
                    l.wfOpenTask,
                    onTap: () => context.push('/r/tasks/${task.str('id')}'),
                  ),
                ],
              ),
              const SizedBox(height: Gap.l),
              if (rounds.isEmpty)
                Panel(
                  child: Text(
                    task.b('digital') ? l.wfNoRounds : l.wfNotDigital,
                    style: context.text.bodyMedium,
                  ),
                )
              else ...[
                _RoundHead(rounds.first),
                const SizedBox(height: Gap.m),
                _Round(rounds.first),
                if (rounds.first.b('can_decide')) ...[
                  const SizedBox(height: Gap.l),
                  FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () => _accept(task, rounds.first, reload),
                    icon: const Icon(LynIcons.check, size: 18),
                    label: Text(l.wfAccept),
                  ),
                ],
                if (rounds.first.b('can_return')) ...[
                  const SizedBox(height: Gap.s),
                  OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () => _return(rounds.first, reload),
                    icon: const Icon(LynIcons.undo2, size: 18),
                    label: Text(l.wfReturn),
                  ),
                ],
                if (rounds.first.b('can_restart'))
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.s),
                    child: Text(l.wfRestartWeb, style: context.text.bodyMedium),
                  ),
                if (rounds.length > 1) ...[
                  SectionHead(l.wfEarlier),
                  for (final r in rounds.skip(1)) _Earlier(r),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

/// من عمل الجولة، وأيها هي، وأين وصلت.
class _RoundHead extends StatelessWidget {
  const _RoundHead(this.r);

  final J r;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final who = r.o('deployment');
    final tone = _runTone(r.str('state'));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(glyph: kRobot, tone: tone),
        const SizedBox(width: Gap.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                who.s('name') ?? l.wfDigital,
                style: context.text.titleMedium,
              ),
              Text(
                listed(context, [
                  who.str('role_label'),
                  l.wfRound(r.i('round')),
                  if (r.b('by_itself')) l.wfByItself,
                  context.ago(r.at('at')),
                ]),
                style: context.text.bodySmall,
              ),
              const SizedBox(height: Gap.xs),
              StatusPill(r.str('state_label'), tone: tone),
            ],
          ),
        ),
      ],
    );
  }
}

/// متن الجولة: ما طُلب إصلاحه، والمسودة بمصادرها، والمتابعة المقترحة، والقرار.
class _Round extends StatelessWidget {
  const _Round(this.r, {this.folded = false});

  final J r;

  /// داخل لوح مطوي: خلفية هادئة بدل ورقة على ورقة.
  final bool folded;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final f = r.o('followup'), cost = r.o('cost');
    Widget said(String s) => Padding(
      padding: const EdgeInsets.only(bottom: Gap.s),
      child: Text(s, style: context.text.bodyMedium),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.s('note') case final note?)
          said(l.wfAsked(serverText(context, note))),
        if (r.s('why') case final why?)
          NoticeBar(
            serverText(context, why),
            tone: _runTone(r.str('state')) == Tone.bad ? Tone.bad : Tone.warn,
          ),
        if (r.b('hidden')) said(l.wfHiddenDraft),
        if (r.s('draft') case final draft?) ...[
          if (r.s('caveat') case final c?)
            NoticeBar(serverText(context, c), icon: LynIcons.triangleAlert),
          if (folded)
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.lyn.up,
                borderRadius: BorderRadius.circular(Radii.m),
              ),
              child: Padding(
                padding: const EdgeInsets.all(Gap.m),
                child: _Draft(draft),
              ),
            )
          else
            Paper(child: _Draft(draft)),
          const SizedBox(height: Gap.s),
          if (r.s('figures_until') case final day?)
            said(l.wfUntil(dayText(context, day))),
          if (r.l('sources').isNotEmpty) ...[
            Text(l.wfSources, style: context.text.bodySmall),
            for (final s in r.l('sources'))
              Padding(
                padding: const EdgeInsets.only(top: Gap.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      ltr('[${s.str('n')}]'),
                      style: context.text.labelMedium!.copyWith(
                        color: context.lyn.hue(Hue.azure).ink,
                      ),
                    ),
                    const SizedBox(width: Gap.s),
                    Expanded(
                      child: Text(
                        serverText(context, s.str('label')),
                        style: context.text.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
        if (r.has('followup')) ...[
          SectionHead(l.wfProposed),
          Panel(
            onTap: f.s('task_id') == null
                ? null
                : () => context.push('/r/tasks/${f.str('task_id')}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  serverText(context, f.str('title')),
                  style: context.text.titleSmall,
                ),
                if (f.s('why') case final why?)
                  Text(
                    serverText(context, why),
                    style: context.text.bodyMedium,
                  ),
                const SizedBox(height: Gap.s),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StatusPill(
                    f.str('state_label'),
                    tone: switch (f.str('state')) {
                      'open' => Tone.warn,
                      'applied' => Tone.ok,
                      _ => Tone.neutral,
                    },
                  ),
                ),
                if (f.str('state') == 'open') ...[
                  const SizedBox(height: Gap.s),
                  Text(l.wfProposedWeb, style: context.text.bodySmall),
                ],
              ],
            ),
          ),
        ],
        if (r.s('decided_by') case final by?) ...[
          const SizedBox(height: Gap.m),
          Text(l.wfDecided(by), style: context.text.titleSmall),
          if (r.s('decision_note') case final note? when r.has('draft'))
            Text(serverText(context, note), style: context.text.bodyMedium),
        ],
        if (r.has('cost')) ...[
          const SizedBox(height: Gap.m),
          Text(
            listed(context, [
              l.wfRoundCost(
                _cost(context, cost.str('spent'), cost.str('currency')),
              ),
              if (cost.i('unknown') > 0) l.wfUnknownCalls(cost.i('unknown')),
            ]),
            style: context.text.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// نص المسودة فقرة فقرة: رقم المصدر حيث وضعه الخادم، وما لا مصدر له موسوم.
class _Draft extends StatelessWidget {
  const _Draft(this.text);

  final String text;

  /// علامة الخادم على فقرة بلا مصدر: تُقابَل هنا ولا تُعرض.
  static const _bare = '[بلا مصدر]';
  static final _mark = RegExp(r'\[#(\d+)\]|' + RegExp.escape(_bare));

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final english = Localizations.localeOf(context).languageCode != 'ar';
    InlineSpan mark(Match m) => m[1] == null
        ? TextSpan(
            text: '\u00A0${context.l.wfNoSource}\u00A0',
            style: context.text.labelLarge!.copyWith(
              color: c.fg(Tone.warn),
              backgroundColor: c.bg(Tone.warn),
            ),
          )
        : TextSpan(
            text: ltr('[${m[1]}]'),
            style: context.text.labelMedium!.copyWith(
              color: c.hue(Hue.azure).ink,
            ),
          );
    List<InlineSpan> spans(String p) {
      final out = <InlineSpan>[if (english) const TextSpan(text: '\u2068')];
      var at = 0;
      for (final m in _mark.allMatches(p)) {
        out
          ..add(TextSpan(text: p.substring(at, m.start)))
          ..add(mark(m));
        at = m.end;
      }
      return [
        ...out,
        TextSpan(text: p.substring(at)),
        if (english) const TextSpan(text: '\u2069'),
      ];
    }

    final paragraphs = [
      for (final p in text.split('\n'))
        if (p.trim().isNotEmpty) p.trim(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, p) in paragraphs.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : Gap.m),
            child: SelectableText.rich(
              TextSpan(children: spans(p)),
              style: context.text.bodyLarge!.copyWith(height: 1.8),
            ),
          ),
      ],
    );
  }
}

/// جولة سابقة مطوية: حالها ظاهر، ومتنها بلمسة.
class _Earlier extends StatefulWidget {
  const _Earlier(this.r);

  final J r;

  @override
  State<_Earlier> createState() => _EarlierState();
}

class _EarlierState extends State<_Earlier> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.s),
      child: Panel(
        padding: EdgeInsets.zero,
        child: LynResize(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                expanded: _open,
                child: LynRow(
                  title: context.l.wfRound(r.i('round')),
                  subtitle: context.ago(r.at('at')),
                  onTap: () => setState(() => _open = !_open),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusPill(
                        r.str('state_label'),
                        tone: _runTone(r.str('state')),
                      ),
                      const SizedBox(width: Gap.xs),
                      RotatedBox(
                        quarterTurns: _open ? 2 : 0,
                        child: const Icon(LynIcons.chevronDown, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
              if (_open)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: _Round(r, folded: true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// في سجل المهمة: من يعملها وأين وصلت، والباب إلى جولاتها. وإن تعذر السؤال بقي
/// الباب.
class DigitalWorkPanel extends StatefulWidget {
  const DigitalWorkPanel(this.task, {super.key, required this.onChanged});

  final String task;
  final Future<void> Function() onChanged;

  @override
  State<DigitalWorkPanel> createState() => _DigitalWorkPanelState();
}

class _DigitalWorkPanelState extends State<DigitalWorkPanel> {
  J? _last;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await context.hub.ops.workforceTask(widget.task);
      if (mounted) setState(() => _last = d.l('rounds').firstOrNull);
    } on ApiException {
      // الصفحة نفسها تقول السبب حين تُفتح.
    } on NetworkException {
      // كذلك.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final r = _last;
    final name = r?.o('deployment').s('name');
    return Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: Panel(
        padding: EdgeInsets.zero,
        child: LynRow(
          glyph: kRobot,
          hue: Hue.violet,
          title: l.wfTaskTitle,
          titleLines: 2,
          subtitle: [
            if (name != null) '$name · ${l.wfRound(r!.i('round'))}',
            ?r?.s('state_label'),
          ].join(' · '),
          subtitleLines: 3,
          onTap: () async {
            await context.push('/ops/workforce/tasks/${widget.task}');
            if (!mounted) return;
            await _load();
            await widget.onChanged();
          },
        ),
      ),
    );
  }
}
