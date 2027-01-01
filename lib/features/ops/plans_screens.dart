/// الخطة الاستراتيجية على الهاتف: أين نحن منها اليوم، وما الذي تأخر ولماذا،
/// ومراجعتها. الكتابة والاعتماد في الويب. ولا رقم للخطة كلها: الخادم لا يعطيه،
/// فلا يُحسب هنا.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/record_view.dart' show groupNum;
import 'company_parts.dart';

/// رمز القسم على الويب.
const kPlan = '🧭';

/// أحوال السطور بترتيب الخادم: ما تأخر أولاً.
const _states = [
  'late',
  'behind',
  'stopped',
  'unknown',
  'on_track',
  'done',
  'not_started',
  'withheld',
];

Tone _tone(String state) => switch (state) {
  'late' || 'stopped' => Tone.bad,
  'behind' => Tone.warn,
  'on_track' || 'done' => Tone.ok,
  _ => Tone.neutral,
};

/// لون السطر في صف المربعات. والمجهول والمحجوب مفرّغان: لا يُحسبان على أحد.
Color? _fill(LynColors c, String state) => switch (_tone(state)) {
  Tone.neutral => state == 'not_started' ? c.lineStrong : null,
  final t => c.hue(toneHue(t)).mark,
};

Tone _planTone(String state) => state == 'in_force' ? Tone.ok : Tone.neutral;

/// الخطط: النافذة بحالها كاملة، وما بقي (مسودات وما انتهى) سطراً سطراً.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company.
  final Map<String, String> initial;

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks(widget.initial);

  Future<void> _pick(List<J> companies) async {
    final v = await pickOption(context, context.l.salesCompany, [
      J({'key': '', 'label': context.l.planAllCompanies}),
      ...companies,
    ]);
    if (v == null || !mounted) return;
    _picks.set({'company': v});
    await _view.currentState?.reload();
  }

  Future<void> _open(J p, Future<void> Function() reload) async {
    await context.push('/ops/plans/${p.str('id')}');
    if (mounted) await reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.planTitle)),
      body: LoadView<J>(
        stands: _picks.stands,
        key: _view,
        load: () =>
            _picks.load((q) => context.hub.ops.plans(q['company'] ?? '')),
        builder: (context, d, reload) {
          final companies = d.l('companies');
          final company = _picks.shown['company'] ?? '';
          final many = companies.length > 1;
          bool live(J p) => p.str('state') == 'in_force';
          final rest = [
            for (final p in d.l('items'))
              if (!live(p)) p,
          ];
          return LynList(
            children: [
              if (many)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: LinkChip(
                    company.isEmpty
                        ? l.planAllCompanies
                        : labelOf(companies, company),
                    icon: LynIcons.building2,
                    onTap: () => _pick(companies),
                  ),
                ),
              for (final p in d.l('items').where(live))
                Padding(
                  padding: const EdgeInsets.only(top: Gap.m),
                  child: Panel(
                    onTap: () => _open(p, reload),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Head(p, company: many),
                        const SizedBox(height: Gap.l),
                        _Now(p),
                      ],
                    ),
                  ),
                ),
              if (d.l('items').isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: EmptyView(message: l.planNone, hint: l.planWeb),
                ),
              if (rest.isNotEmpty) ...[
                SectionHead(
                  rest.length == d.l('items').length ? l.planAll : l.planOthers,
                ),
                Panel.rows([
                  for (final p in rest)
                    LynRow(
                      title: serverText(context, p.str('name')),
                      titleLines: 2,
                      subtitle: listed(context, [
                        if (many) p.str('company'),
                        _span(context, p),
                        serverText(context, p.str('ended_why')),
                      ]),
                      subtitleLines: 4,
                      trailing: StatusPill(
                        p.str('state_label'),
                        tone: _planTone(p.str('state')),
                      ),
                      onTap: () => _open(p, reload),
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

String _span(BuildContext context, J p) => context.l.salesFromTo(
  dayText(context, p.str('from')),
  dayText(context, p.str('to')),
);

/// رمز القسم، واسم الخطة، ولمن هي، وحالها.
class _Head extends StatelessWidget {
  const _Head(this.p, {this.company = true});

  final J p;
  final bool company;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IconTile(glyph: kPlan, hue: Hue.teal, size: 48),
        const SizedBox(width: Gap.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                serverText(context, p.str('name')),
                style: context.text.titleLarge,
              ),
              Text(
                listed(context, [
                  if (company) p.str('company'),
                  l.planVersion(p.i('version')),
                  if (p.s('owner') case final who?) l.planOwner(who),
                ]),
                style: context.text.bodySmall,
              ),
              const SizedBox(height: Gap.s),
              StatusPill(p.str('state_label'), tone: _planTone(p.str('state'))),
            ],
          ),
        ),
      ],
    );
  }
}

/// الجواب: جملة الخادم، ثم سطور الخطة مربعات بأحوالها، ثم كم مضى من مدتها.
class _Now extends StatelessWidget {
  const _Now(this.p);

  final J p;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          serverText(context, p.str('sentence')),
          style: context.text.titleMedium,
        ),
        _Squares(p.l('counts')),
        const SizedBox(height: Gap.l),
        Text(
          context.l.planGone('${p.i('gone_pct')}'),
          style: context.text.labelMedium,
        ),
        const SizedBox(height: Gap.xs),
        Meter(p.n('gone_pct') / 100, hue: Hue.teal),
        const SizedBox(height: Gap.xs),
        Text(_span(context, p), style: context.text.bodySmall),
      ],
    );
  }
}

/// كل سطر في الخطة مربع بلون حاله، ثم عدد كل حال مكتوباً: اللون لا يقول وحده.
class _Squares extends StatelessWidget {
  const _Squares(this.counts);

  /// `{key, label, count}` بترتيب الأحوال.
  final List<J> counts;

  /// مما في السطور، حين لا يعدّها الخادم (المراجعة المحفوظة).
  factory _Squares.of(List<J> lines) => _Squares([
    for (final s in _states)
      if (lines.where((x) => x.str('state') == s).toList() case final of
          when of.isNotEmpty)
        J({'key': s, 'label': of.first.str('state_label'), 'count': of.length}),
  ]);

  @override
  Widget build(BuildContext context) {
    if (counts.isEmpty) return const SizedBox.shrink();
    final c = context.lyn;
    BoxDecoration box(String state, double r) {
      final fill = _fill(c, state);
      return BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(r),
        border: fill == null
            ? Border.all(color: c.lineStrong, width: 1.5)
            : null,
      );
    }

    final all = [
      for (final s in counts)
        for (var i = 0; i < s.i('count'); i++) s.str('key'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Gap.l),
        ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, size) {
              const gap = 4.0;
              final row = ((size.maxWidth + gap) / (16 + gap)).floor();
              final n = all.length < row ? all.length : row;
              final w = ((size.maxWidth - gap * (n - 1)) / n - .01).clamp(
                4.0,
                56.0,
              );
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final s in all)
                    Container(width: w, height: 18, decoration: box(s, 5)),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: Gap.m),
        Wrap(
          spacing: Gap.m,
          runSpacing: Gap.xs,
          children: [
            for (final s in counts)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: box(s.str('key'), 3),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '${s.str('label')} ${s.i('count')}',
                      style: context.text.bodySmall,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// الخطة: أين نحن منها، وما الذي تأخر، ومتى تُراجَع، وعلى ماذا بُنيت.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.planTitle)),
      body: LoadView<J>(
        load: () => context.hub.ops.plan(id),
        builder: (context, d, reload) {
          final review = d.o('review');
          final live = d.str('state') == 'in_force';
          final due = _Due(d, reload: reload);
          return LynList(
            children: [
              _Head(d),
              const SizedBox(height: Gap.l),
              if (d.str('state') == 'ended')
                NoticeBar(
                  [
                    l.planEnded,
                    if (d.s('ended_why') case final why?)
                      l.planEndedWhy(serverText(context, why)),
                  ].join('\n'),
                  tone: Tone.neutral,
                )
              else if (const {
                'draft',
                'waiting',
              }.contains(d.str('version_state')))
                NoticeBar(
                  d.str('version_state') == 'waiting'
                      ? l.planWaiting
                      : l.planDraft,
                ),
              Panel(padding: const EdgeInsets.all(20), child: _Now(d)),
              if (review.b('may') && review.b('late')) due,
              if (d.s('aim') case final aim?) ...[
                const SizedBox(height: Gap.m),
                Paper(
                  hue: Hue.teal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.planAim, style: context.text.bodySmall),
                      const SizedBox(height: Gap.xs),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: Gap.l),
                        child: Text(
                          serverText(context, aim),
                          style: context.text.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              ..._lines(context, d.l('lines'), d.str('as_of')),
              if (live) ...[
                if (!review.b('late') || !review.b('may')) due,
                _Reviews(d),
              ],
              if (d.l('versions').isNotEmpty) _Versions(d),
              _Built(d.l('analysis')),
              const SizedBox(height: Gap.xl),
              Text(l.planWeb, style: context.text.bodySmall),
            ],
          );
        },
      ),
    );
  }
}

/// ما تأخر ثم ما بقي، كل سطر بشريطه.
List<Widget> _lines(BuildContext context, List<J> all, String today) {
  final l = context.l;
  final late = [
    for (final x in all)
      if (x.b('late')) x,
  ];
  final rest = [
    for (final x in all)
      if (!x.b('late')) x,
  ];
  return [
    for (final (i, (title, of)) in [
      (l.planLate, late),
      (late.isEmpty ? l.planLines : l.planRest, rest),
    ].where((g) => g.$2.isNotEmpty).indexed) ...[
      SectionHead(title, count: of.length),
      if (i == 0 && of.any((x) => x.has('pct')))
        Padding(
          padding: const EdgeInsets.only(bottom: Gap.m),
          child: Text(l.planScale, style: context.text.bodySmall),
        ),
      Panel.rows([for (final x in of) PlanLine(x, today: today)]),
    ],
  ];
}

/// متى تُراجَع، وزرها لمن يسجّلها. والموعد الذي حان يسبق ما عداه.
class _Due extends StatelessWidget {
  const _Due(this.d, {required this.reload});

  final J d;
  final Future<void> Function() reload;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final review = d.o('review');
    if (!review.b('may')) return const SizedBox.shrink();
    final on = review.s('due_on');
    final late = review.b('late');
    Future<void> start() async {
      await context.push('/ops/plans/${d.str('id')}/review');
      if (context.mounted) await reload();
    }

    final text = [
      if (on != null)
        late
            ? l.planReviewWas(dayText(context, on))
            : l.planReviewNext(dayText(context, on)),
      l.planReviewNote,
    ];
    if (late) {
      return Padding(
        padding: const EdgeInsets.only(top: Gap.m),
        child: SignalBlock(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HueText(l.planReviewDue, context.text.titleLarge),
              for (final t in text) HueText(t, context.text.bodyMedium),
              const SizedBox(height: Gap.m),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: context.lyn.onHot,
                  foregroundColor: context.lyn.hot,
                ),
                onPressed: start,
                child: Text(l.planReviewStart),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.planReviewStart),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final t in text) Text(t, style: context.text.bodyMedium),
              const SizedBox(height: Gap.m),
              FilledButton(onPressed: start, child: Text(l.planReviewToday)),
            ],
          ),
        ),
      ],
    );
  }
}

/// ما سُجّل من مراجعات، الأحدث أولاً، والموعد القادم حين لا زر له.
class _Reviews extends StatelessWidget {
  const _Reviews(this.d);

  final J d;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final review = d.o('review');
    final all = d.l('reviews');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.planReviews),
        if (!review.b('may') || review.s('due_on') == null)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.m),
            child: Text(switch (review.s('due_on')) {
              final on? => l.planReviewNext(dayText(context, on)),
              _ => l.planReviewNoDate,
            }, style: context.text.bodyMedium),
          ),
        if (all.isEmpty)
          Panel(child: Text(l.planReviewsNone, style: context.text.bodyMedium))
        else
          Panel.rows([
            for (final r in all)
              LynRow(
                icon: LynIcons.history,
                hue: Hue.teal,
                title: dayText(context, r.str('day')),
                subtitle: r.has('sentence')
                    ? serverText(context, r.str('sentence'))
                    : null,
                subtitleLines: 4,
                onTap: () => context.push(
                  '/ops/plans/${d.str('id')}/reviews/${r.str('id')}',
                ),
              ),
          ]),
      ],
    );
  }
}

/// سطر من الخطة: ما هو ولمن ومتى، وشريط ما تحقق بعلامة المنتظر، وسبب الخادم.
/// و[answer] مكان السؤال «لماذا تأخر؟» في المراجعة.
class PlanLine extends StatelessWidget {
  const PlanLine(this.x, {super.key, required this.today, this.answer});

  final J x;

  /// يوم هذه الأرقام: به يُقال «كان موعده» لا بيوم الهاتف.
  final String today;
  final Widget? answer;

  String _when(BuildContext context) {
    final l = context.l;
    final from = x.s('from'), due = x.s('due');
    if (x.str('state') == 'not_started' && from != null) {
      return l.planStarts(dayText(context, from));
    }
    if (due == null) return '';
    return due.compareTo(today) < 0
        ? l.planWasDue(dayText(context, due))
        : l.planDue(dayText(context, due));
  }

  String _figure(BuildContext context) {
    final l = context.l;
    final measured = x.str('kind') == 'measure' && x.has('value');
    final expected = x.has('expected') && x.str('state') != 'done';
    return listed(context, [
      if (measured)
        l.planOf(
          money(x.str('value')),
          [money(x.str('target')), x.str('unit')].join(' ').trim(),
        ),
      if (x.has('pct'))
        expected
            ? l.planPctExpected('${x.i('pct')}', '${x.i('expected')}')
            : l.planPct('${x.i('pct')}'),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final state = x.str('state');
    final figure = _figure(context);
    final ink = context.text.bodyMedium!.copyWith(color: c.ink);
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (figure.isNotEmpty) Text(figure, style: ink),
        if (x.s('why') case final why?)
          Text(serverText(context, why), style: context.text.bodyMedium),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NameWithState(
            x.str('name'),
            x.str('state_label'),
            tone: _tone(state),
          ),
          Text(
            listed(context, [
              // بعض ما حُجب اسمه نوعه نفسه.
              if (x.str('kind_label') != x.str('name')) x.str('kind_label'),
              x.str('person'),
              _when(context),
            ]),
            style: context.text.bodySmall,
          ),
          if (x.has('pct')) ...[
            const SizedBox(height: Gap.xs),
            ScaleBar(
              value: x.n('pct'),
              max: 100,
              mark: x.has('expected') && state != 'done'
                  ? x.n('expected')
                  : null,
              color: _fill(c, state) ?? c.ink3,
            ),
            const SizedBox(height: Gap.xs),
          ],
          if (answer == null && _Working.has(x))
            Fold(label: l.planHow, header: about, child: _Working(x))
          else
            about,
          if (x.s('said') case final said?)
            Padding(
              padding: const EdgeInsets.only(top: Gap.xs),
              child: Text(
                l.planSaid(serverText(context, said)),
                style: ink.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ?answer,
        ],
      ),
    );
  }
}

/// من أين جاء رقم السطر: مصدره ومدته، وملاحظات الخادم، والنتائج التي يُحسب
/// منها، وسجله لمن يفتحه.
class _Working extends StatelessWidget {
  const _Working(this.x);

  final J x;

  static bool has(J x) =>
      (x.s('source') != null && x.has('pct')) ||
      x.s('record_id') != null ||
      x.strings('notes').isNotEmpty ||
      x.l('parts').isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final small = context.text.bodySmall;
    final period = x.o('period');
    final parts = x.l('parts');
    final weighed = parts.map((p) => p.s('weight')).toSet().length > 1;
    final hand = x.str('source') == 'by_hand';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.xs,
      children: [
        if (x.has('pct') && x.s('source') != null)
          Text(
            listed(context, [
              switch (x.str('source')) {
                'measured' => l.planMeasured,
                'by_hand' => l.planByHand,
                _ => l.planMixed,
              },
              if (period.has('from'))
                l.salesFromTo(
                  dayText(context, period.str('from')),
                  dayText(context, period.str('to')),
                )
              else if (x.s('as_of') case final at?)
                hand
                    ? l.planChanged(dayText(context, at))
                    : l.planAsOf(dayText(context, at)),
            ]),
            style: small,
          ),
        for (final n in x.strings('notes'))
          Text(serverText(context, n), style: small),
        if (x.s('record_name') case final name?)
          Text(
            listed(context, [l.planProject(name), x.str('record_status')]),
            style: small,
          ),
        if (parts.isNotEmpty) ...[
          Text(l.planParts, style: context.text.labelMedium),
          for (final p in parts) _Part(p, weighed: weighed),
        ],
        if ((x.s('module'), x.s('record_id')) case (final module?, final id?))
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: LinkChip(
              x.str('kind') == 'goal' ? l.planOpenGoal : l.planOpenProject,
              onTap: () => context.push('/r/$module/$id'),
            ),
          ),
      ],
    );
  }
}

/// نتيجة رئيسية: أين هي بين بدايتها وهدفها، وبيد من كُتبت. وما لا يُعرف يُقال.
class _Part extends StatelessWidget {
  const _Part(this.p, {required this.weighed});

  final J p;
  final bool weighed;

  String _unit(BuildContext context, String key) {
    final unit = p.str('unit');
    final v = p.str(key);
    return unit == '%'
        ? context.l.planPct1(groupNum(v))
        : [money(v), unit].join(' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final small = context.text.bodySmall;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.xs, bottom: Gap.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            serverText(context, p.str('name')),
            style: context.text.bodyMedium!.copyWith(color: c.ink),
          ),
          if (p.has('pct')) ...[
            const SizedBox(height: Gap.xs),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.up,
                borderRadius: BorderRadius.circular(3),
              ),
              child: PartBar(p.n('pct') / 100, c.ink3, height: 6),
            ),
            const SizedBox(height: Gap.xs),
          ],
          Text(
            listed(context, [
              if (p.s('value') != null)
                l.planPart(
                  _unit(context, 'value'),
                  money(p.str('start')),
                  money(p.str('target')),
                ),
              if (p.has('pct')) l.planPct('${p.i('pct')}'),
            ]),
            style: small,
          ),
          if (p.s('why') case final why?)
            Text(serverText(context, why), style: small),
          Text(
            listed(context, [
              if (!p.b('counted'))
                l.planPartNew
              else if (weighed && p.s('weight') != null)
                l.planPartWeight(money(p.str('weight'))),
              if (p.s('value') != null)
                p.b('by_hand') ? l.planByHand : l.planMeasured,
              if (p.s('as_of') case final at?)
                p.b('by_hand')
                    ? l.planChanged(dayText(context, at))
                    : l.planAsOf(dayText(context, at)),
            ]),
            style: small,
          ),
        ],
      ),
    );
  }
}

/// التحليل بمواضعه، وكل بند بمقام دليله كما يقوله الخادم.
class _Built extends StatelessWidget {
  const _Built(this.points);

  final List<J> points;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    Widget group(String kind) {
      final places = <String, List<J>>{};
      for (final p in points.where((p) => p.str('kind') == kind)) {
        places.putIfAbsent(p.str('place_label'), () => []).add(p);
      }
      return AutoGrid(
        min: MediaQuery.textScalerOf(context).scale(150),
        children: [
          for (final e in places.entries)
            Panel(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(e.key, style: context.text.labelMedium),
                  for (final p in e.value) ...[
                    const SizedBox(height: Gap.s),
                    Text(
                      serverText(context, p.str('text')),
                      style: context.text.bodyMedium!.copyWith(
                        color: context.lyn.ink,
                      ),
                    ),
                    Text(p.str('standing'), style: context.text.bodySmall),
                  ],
                ],
              ),
            ),
        ],
      );
    }

    bool any(String kind) => points.any((p) => p.str('kind') == kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.planBuilt),
        Text(
          points.isEmpty
              ? l.planNoAnalysis
              : l.planAnalysis(
                  points.length,
                  points.where((p) => p.b('proven')).length,
                ),
          style: context.text.bodyMedium,
        ),
        if (any('swot')) ...[const SizedBox(height: Gap.m), group('swot')],
        if (any('pestle')) ...[
          Padding(
            padding: const EdgeInsets.only(top: Gap.l, bottom: Gap.s),
            child: Text(l.planAround, style: context.text.titleSmall),
          ),
          group('pestle'),
        ],
      ],
    );
  }
}

/// مراجعة محفوظة: الخطة كما كانت يومها، ولماذا تأخر ما تأخر، وقرارها.
class PlanReviewScreen extends StatelessWidget {
  const PlanReviewScreen({super.key, required this.plan, required this.id});

  final String plan, id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.planReviewTitle)),
      body: LoadView<J>(
        load: () => context.hub.ops.planReview(plan, id),
        builder: (context, d, _) {
          final decision = d.o('decision');
          return LynList(
            children: [
              Text(
                l.planReviewOf(dayText(context, d.str('day'))),
                style: context.text.headlineSmall,
              ),
              Text(l.planReviewFixed, style: context.text.bodyMedium),
              const SizedBox(height: Gap.l),
              Panel(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      serverText(context, d.str('sentence')),
                      style: context.text.titleMedium,
                    ),
                    _Squares.of(d.l('lines')),
                  ],
                ),
              ),
              if (d.s('note') case final note?) ...[
                SectionHead(l.planSummary),
                Paper(
                  hue: Hue.teal,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: Gap.l),
                    child: Text(
                      serverText(context, note),
                      style: context.text.bodyLarge,
                    ),
                  ),
                ),
              ],
              SectionHead(l.planDecision),
              if (decision.has('id'))
                Panel.rows([
                  LynRow(
                    icon: LynIcons.stamp,
                    hue: Hue.teal,
                    title: serverText(context, decision.str('title')),
                    titleLines: 3,
                    subtitle: decision.s('status'),
                    onTap: () =>
                        context.push('/r/decisions/${decision.str('id')}'),
                  ),
                ])
              else
                Text(
                  d.b('decision_gone')
                      ? l.planDecisionGone
                      : d.b('decision_hidden')
                      ? l.planDecisionHidden
                      : d.m.containsKey('decision_hidden')
                      ? l.planDecisionNone
                      : l.planNoDecision,
                  style: context.text.bodyMedium,
                ),
              ..._lines(context, d.l('lines'), d.str('day')),
              if (d.s('next_on') case final on?) ...[
                const SizedBox(height: Gap.xl),
                Text(
                  l.planNextOn(dayText(context, on)),
                  style: context.text.bodyMedium,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

Tone _versionTone(String state) => switch (state) {
  'in_force' => Tone.ok,
  'waiting' => Tone.warn,
  _ => Tone.neutral,
};

/// لماذا كُتبت النسخة، ومتى اعتُمدت، أو لماذا أُلغيت.
String _versionAbout(BuildContext context, J v) => [
  if (v.s('because') case final why?)
    context.l.planBecause(serverText(context, why)),
  if (v.s('cancelled_why') case final why?)
    context.l.planCancelledWhy(serverText(context, why)),
  if (v.s('decided_on') case final on?)
    context.l.planDecidedOn(dayText(context, on)),
].join('\n');

/// نسخ الخطة، الأحدث أولاً: ما كان نافذاً ومتى، ولماذا تغير، وما الذي تغير.
class _Versions extends StatelessWidget {
  const _Versions(this.d);

  final J d;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final all = d.l('versions');
    final at = '/ops/plans/${d.str('id')}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.planVersions, count: all.length),
        Panel.rows([
          for (final v in all)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: v.b('can_open')
                      ? () => context.push('$at/versions/${v.i('version')}')
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        NameWithState(
                          l.planVersion(v.i('version')),
                          v.str('state_label'),
                          tone: _versionTone(v.str('state')),
                        ),
                        if (v.str('state') == 'draft')
                          Text(
                            l.planVersionDraft,
                            style: context.text.bodySmall,
                          ),
                        if (_versionAbout(context, v) case final about
                            when about.isNotEmpty)
                          Text(about, style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ),
                if (v.b('has_difference'))
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      14,
                      0,
                      14,
                      Gap.m,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LinkChip(
                        l.planChangedFrom(v.i('base_version')),
                        onTap: () => context.push(
                          pathOf('$at/difference', {'to': '${v.i('version')}'}),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ]),
      ],
    );
  }
}

/// نسخة كما كُتبت: أجزاؤها بأسماء حقولها، وما لا يراه القارئ كما أرسله الخادم.
class PlanVersionScreen extends StatelessWidget {
  const PlanVersionScreen({
    super.key,
    required this.plan,
    required this.number,
  });

  final String plan, number;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.planVersion(int.tryParse(number) ?? 0))),
      body: LoadView<J>(
        load: () => context.hub.ops.planVersion(plan, number),
        builder: (context, d, _) => LynList(
          children: [
            Text(
              serverText(context, d.str('name')),
              style: context.text.headlineSmall,
            ),
            Text(
              listed(context, [
                _span(context, d),
                if (d.s('owner') case final who?) l.planOwner(who),
              ]),
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: Gap.s),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusPill(
                d.str('state_label'),
                tone: _versionTone(d.str('state')),
              ),
            ),
            if (_versionAbout(context, d) case final about
                when about.isNotEmpty) ...[
              const SizedBox(height: Gap.s),
              Text(about, style: context.text.bodyMedium),
            ],
            for (final (title, text) in [
              (l.planAim, d.s('aim')),
              (l.planTradeOff, d.s('trade_off')),
            ])
              if (text != null) ...[
                const SizedBox(height: Gap.m),
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: context.text.bodySmall),
                      Text(
                        serverText(context, text),
                        style: context.text.titleSmall,
                      ),
                    ],
                  ),
                ),
              ],
            for (final p in d.l('parts')) ...[
              SectionHead(p.str('title'), count: p.l('items').length),
              Panel.rows([
                for (final x in p.l('items'))
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          serverText(context, x.str('name')),
                          style: context.text.titleSmall,
                        ),
                        for (final f in x.l('fields'))
                          Text(
                            '${f.str('label')}: '
                            '${serverText(context, f.str('text').trim())}',
                            style: context.text.bodyMedium,
                          ),
                      ],
                    ),
                  ),
              ]),
            ],
            _Built(d.l('analysis')),
          ],
        ),
      ),
    );
  }
}

/// ما تغير بين نسختين: ما صار أسهل أولاً، ثم كل سطر بما كان وما صار.
class PlanDifferenceScreen extends StatelessWidget {
  const PlanDifferenceScreen({super.key, required this.plan, this.to});

  final String plan;
  final String? to;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.planDifference)),
      body: LoadView<J>(
        load: () => context.hub.ops.planDifference(plan, to),
        builder: (context, d, _) {
          final rows = d.l('rows');
          final eased = d.strings('eased');
          return LynList(
            children: [
              Text(
                serverText(context, d.str('name')),
                style: context.text.headlineSmall,
              ),
              Text(
                l.planBetween(d.o('from').i('version'), d.o('to').i('version')),
                style: context.text.bodyMedium,
              ),
              for (final (title, text) in [
                (l.planWhyChanged, d.s('because')),
                (l.planTradeOff, d.s('trade_off')),
              ])
                if (text != null) ...[
                  const SizedBox(height: Gap.m),
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(title, style: context.text.bodySmall),
                        Text(
                          serverText(context, text),
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              if (eased.isNotEmpty) ...[
                SectionHead(l.planEased),
                NoticeBar(
                  [for (final e in eased) serverText(context, e)].join('\n'),
                ),
              ],
              SectionHead(l.planEveryChange, count: rows.length),
              if (rows.isEmpty)
                Panel(child: Text(l.planSame, style: context.text.bodyMedium))
              else
                Panel.rows([
                  for (final x in rows)
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          NameWithState(
                            serverText(context, x.str('name')),
                            x.str('how_label'),
                            tone: switch (x.str('how')) {
                              'added' => Tone.info,
                              'removed' => Tone.warn,
                              _ => Tone.neutral,
                            },
                          ),
                          Text(x.str('part'), style: context.text.bodySmall),
                          for (final f in x.l('fields')) ...[
                            const SizedBox(height: Gap.s),
                            Text(
                              f.str('label'),
                              style: context.text.labelMedium,
                            ),
                            if (f.has('from'))
                              Text(
                                l.planWasValue(
                                  serverText(context, f.str('from')),
                                ),
                                style: context.text.bodyMedium,
                              ),
                            if (f.has('to'))
                              Text(
                                l.planNowValue(
                                  serverText(context, f.str('to')),
                                ),
                                style: context.text.bodyMedium!.copyWith(
                                  color: context.lyn.ink,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                ]),
            ],
          );
        },
      ),
    );
  }
}
