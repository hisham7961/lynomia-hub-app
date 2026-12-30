/// الامتثال على الهاتف: ما يحتاج قراراً الآن، والالتزامات بحالها كما يحكم بها
/// الخادم من الدليل وسريانه والموعد (لا كما كُتبت)، والمخاطر بدرجتها. الرابط
/// بسجل دليلاً، وسحب الدليل، وإجراءات العمل والتقويم في الويب.
library;

import 'dart:async';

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
import 'company_parts.dart';

const kDuty = '⚖';
const kContinuity = '🧯';

Tone dutyTone(String state) => switch (state) {
  'late' => Tone.bad,
  'soon' || 'none' => Tone.warn,
  'ok' => Tone.ok,
  _ => Tone.neutral,
};

/// نبرة الخادم بلغته (`bad`، `wn`، `ok`).
Tone _named(String tone) => switch (tone) {
  'bad' => Tone.bad,
  'wn' => Tone.warn,
  'ok' => Tone.ok,
  _ => Tone.neutral,
};

/// يوم خادمي وبُعده كما حسبه الخادم: يومه هو لا يوم الهاتف.
String whenText(
  BuildContext context,
  String? day,
  int days, {
  required String Function(String day) next,
  required String Function(String day) was,
}) {
  if (day == null) return '';
  final l = context.l;
  if (days == 0) return next(l.dueToday);
  final at = dayText(context, day);
  return listed(context, [
    days < 0 ? was(at) : next(at),
    days < 0 ? l.daysAgo(-days) : l.daysLeft(days),
  ]);
}

/// حكم الخادم كبيراً بلونه: على ماذا، وما هو، ولماذا.
class Verdict extends StatelessWidget {
  const Verdict({
    super.key,
    required this.tone,
    required this.name,
    required this.verdict,
    this.lines = const [],
    this.when = '',
  });

  final Tone tone;
  final String name, verdict, when;
  final List<String?> lines;

  @override
  Widget build(BuildContext context) => HueHero(
    hue: toneHue(tone),
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HueText(serverText(context, name), context.text.titleMedium),
          const SizedBox(height: Gap.xs),
          HueText(serverText(context, verdict), context.text.headlineMedium),
          for (final t in lines)
            if (t != null && t.isNotEmpty) ...[
              const SizedBox(height: Gap.xs),
              HueText(serverText(context, t), context.text.bodyLarge),
            ],
          if (when.isNotEmpty) ...[
            const SizedBox(height: Gap.m),
            HueText(when, context.text.bodyMedium),
          ],
        ],
      ),
    ),
  );
}

class ComplianceScreen extends StatefulWidget {
  const ComplianceScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company · tab · state.
  final Map<String, String> initial;

  @override
  State<ComplianceScreen> createState() => _ComplianceScreenState();
}

class _ComplianceScreenState extends State<ComplianceScreen> with PagedItems {
  final _view = GlobalKey<LoadViewState<J>>();
  late String _company = widget.initial['company'] ?? '';
  late String _state = widget.initial['state'] ?? '';
  late String _tab = widget.initial['tab'] ?? 'week';

  @override
  Future<J> fetchPage(int page) => context.hub.ops.compliance({
    'company': _company,
    'state': _state,
    'page': '$page',
  });

  void _ask(VoidCallback change) {
    setState(change);
    unawaited(_view.currentState?.reload());
  }

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) await _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.dutiesTitle)),
      body: LoadView<J>(
        key: _view,
        load: loadFirst,
        builder: (context, d, reload) {
          final sections = d.strings('sections');
          final tabs = [
            for (final (k, label) in [
              ('week', l.dutyTabWeek),
              ('duties', l.dutyTabAll),
              ('risks', l.dutyTabRisks),
            ])
              if (sections.contains(k)) (k, label),
          ];
          final tab = tabs.any((t) => t.$1 == _tab) ? _tab : 'week';
          final company = d.str('company');
          final plans = pathOf('/ops/continuity', {'company': company});
          return LynList(
            children: [
              CompanyChip(
                d,
                onPick: (v) => _ask(() {
                  _company = v;
                  _state = '';
                }),
              ),
              if (tabs.length > 1) ...[
                const SizedBox(height: Gap.s),
                Segmented(
                  items: tabs,
                  value: tab,
                  onChanged: (v) => setState(() => _tab = v),
                ),
              ],
              ...switch (tab) {
                'duties' => _duties(context, d),
                'risks' => _risks(context, d),
                _ => _week(context, d, company, plans, reload),
              },
              if (sections.contains('plans')) ...[
                const SizedBox(height: Gap.xl),
                Panel(
                  padding: EdgeInsets.zero,
                  child: LynRow(
                    glyph: kContinuity,
                    hue: Hue.teal,
                    title: l.contTitle,
                    subtitle: l.contAbout,
                    subtitleLines: 3,
                    onTap: () => _open(plans),
                  ),
                ),
              ],
              if (sections.contains('procedures') ||
                  sections.contains('calendar')) ...[
                const SizedBox(height: Gap.l),
                Text(l.dutyWebOnly, style: context.text.bodySmall),
              ],
            ],
          );
        },
      ),
    );
  }

  // ── هذا الأسبوع ──

  List<Widget> _week(
    BuildContext context,
    J d,
    String company,
    String plans,
    Future<void> Function() reload,
  ) {
    final l = context.l;
    final now = <J>[], rest = <J>[];
    for (final w in d.l('week')) {
      (w.str('kind') == 'many' ? rest : now).add(w);
    }
    final blank =
        d.i('risks_count') == 0 &&
        d.l('states').every((s) => d.o('counts').i(s.str('key')) == 0);
    return [
      SectionHead(l.dutyWeekHead, count: now.isEmpty ? null : now.length),
      if (now.isEmpty)
        Panel(
          child: Text(
            [l.dutyWeekClear, if (blank) l.dutyWeekBlank].join('\n'),
            style: context.text.bodyMedium,
          ),
        )
      else
        Panel.rows([
          for (final w in now)
            _Decision(
              w,
              onTap: switch ((w.str('kind'), w.str('module'), w.str('id'))) {
                (_, _, '') => null,
                ('duty' || 'risk', final m, final id) => () => _open(
                  '/ops/compliance/$m/$id',
                ),
                ('plan', _, final id) => () => _open('/ops/continuity/$id'),
                (_, final m, final id) => () => _open('/r/$m/$id'),
              },
            ),
        ]),
      if (rest.isNotEmpty) ...[
        SectionHead(l.dutyIncomplete),
        Panel.rows([
          for (final w in rest)
            LynRow(
              title: serverText(context, w.str('title')),
              titleLines: 3,
              subtitle: serverText(
                context,
                '${w.str('why')}\n${l.dutyAsk(w.str('act'))}',
              ),
              subtitleLines: 5,
              onTap: switch (w.str('tab')) {
                'plans' => () => _open(plans),
                final t && ('duties' || 'risks') => () => setState(
                  () => _tab = t,
                ),
                _ => null,
              },
            ),
        ]),
      ],
      FollowUp(
        d.o('followup'),
        create: (input) => context.hub.ops.dutiesFollowUp('compliance', {
          'company': company,
          ...input,
        }),
        reject: (why) =>
            context.hub.ops.rejectDutiesFollowUp('compliance', company, why),
        reload: reload,
        ownTitle: l.dutyOwnTask,
        proposedNote: l.dutyProposedNote,
        rejected: l.customersRejected,
      ),
    ];
  }

  // ── الالتزامات ──

  List<Widget> _duties(BuildContext context, J d) {
    final l = context.l;
    final counts = d.o('counts');
    final live = [
      for (final s in d.l('states'))
        if (counts.i(s.str('key')) > 0 || s.str('key') == _state) s,
    ];
    final items = itemsOf(d);
    return [
      const SizedBox(height: Gap.m),
      Text(l.dutyJudged, style: context.text.bodySmall),
      const SizedBox(height: Gap.m),
      if (live.length > 1 || _state.isNotEmpty) ...[
        FilterChips(
          items: [
            ('', l.dutyAll),
            for (final s in live)
              (s.str('key'), '${s.str('label')} ${counts.i(s.str('key'))}'),
          ],
          value: _state,
          onChanged: (v) => _ask(() => _state = v),
        ),
        const SizedBox(height: Gap.m),
      ],
      if (items.isEmpty)
        Panel(
          child: Text(
            _state.isEmpty ? l.dutyNone : l.dutyNoneHere,
            style: context.text.bodyMedium,
          ),
        )
      else
        Panel.rows([
          for (final x in items)
            _DutyRow(
              x,
              onTap: () =>
                  _open('/ops/compliance/${x.str('module')}/${x.str('id')}'),
            ),
        ]),
      moreButton(d),
    ];
  }

  // ── المخاطر ──

  List<Widget> _risks(BuildContext context, J d) {
    final l = context.l;
    final all = d.l('risks');
    final total = d.i('risks_count');
    if (all.isEmpty) {
      return [
        const SizedBox(height: Gap.l),
        Panel(child: Text(l.riskNone, style: context.text.bodyMedium)),
      ];
    }
    return [
      const SizedBox(height: Gap.l),
      _Exposure(d.o('exposure')),
      const SizedBox(height: Gap.m),
      Panel.rows([
        for (final x in all)
          _RiskRow(
            x,
            onTap: () => _open('/ops/compliance/issues/${x.str('id')}'),
          ),
      ]),
      if (total > all.length) ...[
        const SizedBox(height: Gap.s),
        Text(l.riskShown(all.length, total), style: context.text.bodySmall),
      ],
    ];
  }
}

/// ما يحتاج قراراً: ما هو، ولماذا، والمطلوب، ومن المسؤول. وبُعد الموعد يُقال
/// حين يكون هو السبب: ما فات أو حلّ خلال أسبوع.
class _Decision extends StatelessWidget {
  const _Decision(this.w, {this.onTap});

  final J w;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tone = _named(w.str('tone'));
    final (glyph, kind) = switch (w.str('kind')) {
      'risk' => ('⚠', l.kindRisk),
      'plan' => (kContinuity, l.contPlan),
      'version' => ('✍', l.kindApproval),
      'extract' => ('📄', l.kindContract),
      _ => (kDuty, l.kindDuty),
    };
    final title = serverText(context, w.str('title'));
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: IconTile(glyph: glyph, tone: tone),
            ),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (w.has('days') && w.i('days') <= 7)
                    NameWithState(title, context.days(w.i('days')), tone: tone)
                  else
                    Text(title, style: context.text.titleSmall),
                  Text(
                    serverText(context, w.str('why')),
                    style: context.text.bodyMedium,
                  ),
                  Text(
                    serverText(context, l.dutyAsk(w.str('act'))),
                    style: context.text.bodyMedium!.copyWith(
                      color: context.lyn.ink,
                    ),
                  ),
                  Text(
                    listed(context, [
                      kind,
                      if (w.s('owner') case final who?) l.dutyOwner(who),
                    ]),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// التزام بحاله: ما هو، ولماذا هذه حاله، وما كُتب خلافها، وموعده.
class _DutyRow extends StatelessWidget {
  const _DutyRow(this.x, {required this.onTap});

  final J x;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final small = context.text.bodySmall;
    final about = listed(context, [
      x.str('kind'),
      x.str('authority'),
      if (x.s('owner') case final who?) l.dutyOwner(who),
    ]);
    final when = _dutyWhen(context, x);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NameWithState(
              x.str('title'),
              x.str('state_label'),
              tone: dutyTone(x.str('state')),
            ),
            if (about.isNotEmpty) Text(about, style: small),
            Text(
              serverText(context, x.str('why')),
              style: context.text.bodyMedium!.copyWith(color: context.lyn.ink),
            ),
            if (x.s('claim') case final claim?)
              Text(
                serverText(context, claim),
                style: context.text.bodyMedium!.copyWith(
                  color: context.lyn.fg(Tone.warn),
                ),
              ),
            if (when.isNotEmpty) Text(when, style: small),
            for (final n in x.strings('notes'))
              Text(serverText(context, n), style: small),
          ],
        ),
      ),
    );
  }
}

String _dutyWhen(BuildContext context, J x) => listed(context, [
  whenText(
    context,
    x.s('deadline'),
    x.i('days'),
    next: context.l.planDue,
    was: context.l.planWasDue,
  ),
  if (x.has('every')) context.l.dutyEvery(x.i('every')),
]);

/// التعرض بعملاته، وكم خطراً لا يُعرف مبلغه: المجهول لا يُحسب صفراً.
class _Exposure extends StatelessWidget {
  const _Exposure(this.x);

  final J x;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final known = x.o('known').m;
    final dark = x.i('unknown');
    return Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.riskExposure, style: context.text.bodyMedium),
          const SizedBox(height: Gap.xs),
          if (known.isEmpty)
            Text(l.stockUnknown, style: context.text.headlineSmall),
          for (final e in known.entries)
            BigFigure(
              '${money('${e.value}')} ${e.key}',
              style: context.text.headlineSmall,
            ),
          if (dark > 0 || known.length > 1) ...[
            const SizedBox(height: Gap.xs),
            Text(
              [
                if (known.length > 1) l.riskApart,
                if (dark > 0) l.riskNoAmount(dark),
              ].join(' '),
              style: context.text.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

String _score(BuildContext context, J x) => x.has('score')
    ? context.l.riskScore(x.i('score'), x.str('band'))
    : context.l.riskUnscored;

/// المبلغ ومن أين جاء، أو لماذا لا يُعرف كما قاله الخادم.
String _amount(BuildContext context, J x) => x.s('amount') == null
    ? context.l.riskAmount(serverText(context, x.str('amount_why')))
    : listed(context, [
        '${money(x.str('amount'))} ${x.str('currency')}',
        x.s('basis') ?? context.l.riskNoBasis,
      ]);

/// موعد المراجعة، ما لم يقله الخادم فيما ينقص الخطر.
String _review(BuildContext context, J x) {
  final day = x.s('review_on');
  if (day == null || x.str('needs').contains(day)) return '';
  final at = dayText(context, day);
  return x.b('late') ? context.l.riskReviewWas(at) : context.l.riskReview(at);
}

/// خطر بدرجته على مقياسها، ومبلغه، وما ينقصه.
class _RiskRow extends StatelessWidget {
  const _RiskRow(this.x, {required this.onTap});

  final J x;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tone = _named(x.str('tone'));
    final when = listed(context, [
      _review(context, x),
      if (x.s('owner') case final who?) l.dutyOwner(who),
    ]);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NameWithState(x.str('title'), _score(context, x), tone: tone),
            if (x.has('score')) ...[
              const SizedBox(height: Gap.xs),
              ScaleBar(
                value: x.n('score'),
                max: 16,
                color: context.lyn.hue(toneHue(tone)).mark,
              ),
              const SizedBox(height: Gap.xs),
            ],
            if (x.s('needs') case final needs?)
              Text(
                serverText(context, needs),
                style: context.text.bodyMedium!.copyWith(
                  color: context.lyn.ink,
                ),
              ),
            Text(_amount(context, x), style: context.text.bodyMedium),
            if (x.s('controls') case final text?)
              Text(
                l.riskControls(serverText(context, text)),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium,
              ),
            if (when.isNotEmpty) Text(when, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// سجل واحد: حكم الخادم عليه، وأدلته، وإسناد دليل لمن يملكه.
class DutyScreen extends StatelessWidget {
  const DutyScreen({super.key, required this.module, required this.id});

  final String module, id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final risky = module == 'issues';
    return Scaffold(
      appBar: AppBar(
        title: BarTitle(risky ? l.riskPageTitle : l.dutyPageTitle),
      ),
      body: LoadView<J>(
        load: () => context.hub.ops.duty(module, id),
        builder: (context, d, reload) {
          final duty = d.o('duty'), risk = d.o('risk');
          final settled = duty.str('state') == 'ok';
          final add = d.b('can_attach')
              ? Padding(
                  padding: const EdgeInsets.only(top: Gap.l),
                  child: FilledButton.icon(
                    onPressed: () async {
                      await context.push(
                        '/ops/compliance/$module/$id/evidence',
                      );
                      if (context.mounted) await reload();
                    },
                    icon: const Icon(LynIcons.paperclip, size: 18),
                    label: Text(l.proofAdd),
                  ),
                )
              : null;
          return LynList(
            children: [
              if (duty.has('id'))
                Verdict(
                  tone: dutyTone(duty.str('state')),
                  name: duty.str('title'),
                  verdict: duty.str('state_label'),
                  lines: [duty.s('why')],
                  when: _dutyWhen(context, duty),
                )
              else
                Verdict(
                  tone: _named(risk.str('tone')),
                  name: risk.str('title'),
                  verdict: _score(context, risk),
                  lines: [
                    if (risk.has('score'))
                      l.riskWeighed(
                        risk.str('likelihood'),
                        risk.str('severity'),
                      ),
                    risk.s('needs'),
                  ],
                  when: _review(context, risk),
                ),
              if (duty.s('claim') case final claim?) ...[
                const SizedBox(height: Gap.m),
                NoticeBar(serverText(context, claim)),
              ],
              if (!settled) ?add,
              SectionHead(l.proofHead),
              ..._proofs(context, d),
              if (settled) ?add,
              if (duty.has('id'))
                ..._dutyFacts(context, duty)
              else
                ..._riskFacts(context, risk),
              const SizedBox(height: Gap.xl),
              OutlinedButton(
                onPressed: () => context.push('/r/$module/$id'),
                child: Text(l.proofOpenRecord),
              ),
              if (d.b('can_attach')) ...[
                const SizedBox(height: Gap.l),
                Text(l.proofWeb, style: context.text.bodySmall),
              ],
            ],
          );
        },
      ),
    );
  }

  List<Widget> _proofs(BuildContext context, J d) {
    final l = context.l;
    final all = d.l('evidence');
    return [
      if (module == 'issues')
        Padding(
          padding: const EdgeInsets.only(bottom: Gap.m),
          child: Text(l.riskClosure, style: context.text.bodyMedium),
        ),
      if (all.isEmpty && !d.b('evidence_withheld'))
        Panel(child: Text(l.proofNone, style: context.text.bodyMedium)),
      for (final e in all)
        Padding(
          padding: const EdgeInsets.only(bottom: Gap.m),
          child: _Proof(e),
        ),
      if (d.b('evidence_withheld'))
        Text(l.proofWithheld, style: context.text.bodyMedium),
    ];
  }

  List<Widget> _dutyFacts(BuildContext context, J x) {
    final l = context.l;
    final about = listed(context, [
      x.str('kind'),
      x.str('authority'),
      if (x.s('source') case final from?) l.dutySource(from),
    ]);
    return [
      if (about.isNotEmpty || x.strings('notes').isNotEmpty) ...[
        SectionHead(l.recordAbout),
        Text(about, style: context.text.bodyLarge),
        for (final n in x.strings('notes'))
          Text(serverText(context, n), style: context.text.bodyMedium),
      ],
      if (x.s('impact') case final impact?) ...[
        SectionHead(l.dutyImpact),
        Text(serverText(context, impact), style: context.text.bodyLarge),
      ],
    ];
  }

  List<Widget> _riskFacts(BuildContext context, J x) {
    final l = context.l;
    return [
      SectionHead(l.recordAbout),
      Text(_amount(context, x), style: context.text.bodyLarge),
      if (x.s('controls') case final text?) ...[
        const SizedBox(height: Gap.m),
        Text(
          l.riskControls(serverText(context, text)),
          style: context.text.bodyLarge,
        ),
      ],
    ];
  }
}

/// دليل: ملفه، وما كُتب معه، وتاريخه وسريانه. وما سقط يقول سببه.
class _Proof extends StatelessWidget {
  const _Proof(this.e);

  final J e;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final stale = e.s('stale');
    return Paper(
      hue: stale == null ? Hue.teal : Hue.coral,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Gap.xl),
            child: Text(
              fileText(e.str('label')),
              style: context.text.titleSmall,
            ),
          ),
          if (e.s('statement') case final said?)
            Text(serverText(context, said), style: context.text.bodyMedium),
          const SizedBox(height: Gap.xs),
          Text(
            listed(context, [
              e.has('dated')
                  ? l.proofDated(dayText(context, e.str('dated')))
                  : l.proofAdded(dayText(context, e.str('added'))),
              e.has('valid_until')
                  ? l.proofValid(dayText(context, e.str('valid_until')))
                  : l.proofNoEnd,
            ]),
            style: context.text.bodySmall,
          ),
          if (stale != null)
            Text(
              serverText(context, stale),
              style: context.text.bodyMedium!.copyWith(color: c.fg(Tone.bad)),
            ),
        ],
      ),
    );
  }
}

/// في صفحة السجل: حاله كما يحكم بها الخادم، وبابها. ما كُتب في السجل قد يخالفها.
/// ويغيب لمن لا يصله القسم، ولسجل لا يُحكم عليه.
class JudgedPanel extends StatefulWidget {
  const JudgedPanel(this.module, this.id, {super.key});

  /// ما قد يكون للخادم فيه حكم.
  static const modules = {'compliance', 'obligations', 'issues', 'policies'};

  final String module, id;

  @override
  State<JudgedPanel> createState() => _JudgedPanelState();
}

class _JudgedPanelState extends State<JudgedPanel> {
  J? _d;

  bool get _plan => widget.module == 'policies';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ops = context.hub.ops;
    try {
      final d = _plan
          ? await ops.continuityPlan(widget.id)
          : await ops.duty(widget.module, widget.id);
      if (mounted) setState(() => _d = d);
    } on ApiException {
      // القسم مطفأ أو محجوب، أو السجل ليس مما يُحكم عليه: لا شيء يُقال.
    } on NetworkException {
      // السجل نفسه مقروء؛ وحكمه يُقرأ حين يعود الاتصال.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = _d;
    if (d == null) return const SizedBox.shrink();
    final duty = d.o('duty'), risk = d.o('risk'), plan = d.o('plan');
    final (tone, state, said) = _plan
        ? (
            planTone(plan.str('state')),
            l.contNow(plan.str('state_label')),
            [
              whenText(
                context,
                plan.s('due'),
                plan.i('days'),
                next: l.contNext,
                was: l.contNextWas,
              ),
            ],
          )
        : duty.has('id')
        ? (
            dutyTone(duty.str('state')),
            l.dutyNow(duty.str('state_label')),
            [duty.str('why'), duty.str('claim')],
          )
        : (
            _named(risk.str('tone')),
            risk.has('score')
                ? l.riskNow(_score(context, risk))
                : l.riskUnscored,
            [risk.str('needs')],
          );
    final why = said.where((s) => s.isNotEmpty);
    return Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: Panel(
        padding: EdgeInsets.zero,
        child: LynRow(
          glyph: _plan ? kContinuity : kDuty,
          hue: toneHue(tone),
          title: serverText(context, state),
          titleLines: 3,
          subtitle: why.isEmpty ? null : serverText(context, why.join('\n')),
          subtitleLines: 5,
          onTap: () async {
            await context.push(
              _plan
                  ? '/ops/continuity/${widget.id}'
                  : '/ops/compliance/${widget.module}/${widget.id}',
            );
            if (mounted) await _load();
          },
        ),
      ),
    );
  }
}

/// حال خطة الاستمرارية كما يحكم بها الخادم.
Tone planTone(String state) => switch (state) {
  'late' || 'failed' => Tone.bad,
  'draft' || 'soon' => Tone.warn,
  'ok' => Tone.ok,
  _ => Tone.neutral,
};
