/// إلى أين نتجه: هل نصل إلى الموازنة، ومتى يضيق النقد، وماذا نفعل، و«ماذا لو».
/// كل متوقع معه مداه وأساسه من الخادم (F-022)، وما لا يُعرف يقول سببه. التجربة
/// تُحسب على الخادم ولا تُكتب.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/writing.dart';
import '../../design/icons.dart';
import '../../design/range_chart.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'company_parts.dart';

const _levers = ['sales', 'price', 'delay', 'expense', 'once'];

Tone _reachTone(String? reach) => switch (reach) {
  'yes' || 'done' => Tone.ok,
  'maybe' || 'unlikely' => Tone.warn,
  'no' || 'missed' => Tone.bad,
  _ => Tone.neutral,
};

/// المدى بطرفيه، أو سبب غيابه: لا متوقع بلا واحد منهما.
String _range(AppLocalizations l, J x) => x.has('low') && x.has('high')
    ? l.outBetween(money(x.str('low')), money(x.str('high')))
    : x.has('tries')
    ? l.outNoRange(x.i('tries'))
    : l.outNoRangePlain;

class OutlookScreen extends StatefulWidget {
  const OutlookScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company · basis.
  final Map<String, String> initial;

  @override
  State<OutlookScreen> createState() => _OutlookScreenState();
}

class _OutlookScreenState extends State<OutlookScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks(widget.initial);

  void _set(Map<String, String> change) {
    _picks.set(change);
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.outTitle)),
      body: LoadView<J>(
        stands: _picks.stands,
        key: _view,
        load: () => _picks.load(context.hub.ops.outlook),
        builder: (context, d, reload) {
          final reach = d.o('reach'), cash = d.o('cash');
          final company = d.str('company');
          final follow = d.o('followup');
          return LynList(
            children: [
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                children: [
                  CompanyChip(
                    d,
                    onPick: (v) => _set({
                      'company': v,
                      // مبلغ جُرب بعملة شركة لا يُحسب لغيرها.
                      for (final k in _levers) k: '',
                    }),
                  ),
                  if (d.l('bases').length > 1)
                    LinkChip(
                      labelOf(d.l('bases'), d.str('basis')),
                      icon: LynIcons.target,
                      onTap: () async {
                        final v = await pickOption(
                          context,
                          l.outBasis,
                          d.l('bases'),
                        );
                        if (v != null) _set({'basis': v});
                      },
                    ),
                ],
              ),
              _Reach(d),
              if (d.has('cash')) _Cash(d),
              _Do(d),
              if (d.b('forecast_on'))
                _WhatIf(
                  d,
                  key: ValueKey(company),
                  onTry: (levers) => _set(levers),
                ),
              for (final of in ['cash', 'budget'])
                if (follow.has(of))
                  FollowUp(
                    follow.o(of),
                    about: '$company/$of',
                    create: (input) => context.hub.ops.outlookFollowUp({
                      'of': of,
                      'company': company,
                      ...input,
                    }),
                    reject: (why) =>
                        context.hub.ops.rejectOutlookFollowUp(of, company, why),
                    reload: reload,
                    ownTitle: of == 'cash' ? l.outOwnCash : l.outOwnBudget,
                    proposedNote: of == 'cash'
                        ? l.outProposedCash
                        : l.outProposedBudget,
                    rejected: l.outRejected,
                  ),
              SourcePanel([
                if (reach.has('definition'))
                  '${reach.str('label')}: ${reach.str('definition')}',
                if (reach.has('as_of')) l.outAsOf(reach.str('as_of')),
                if (cash.has('as_of') &&
                    cash.str('as_of') != reach.str('as_of'))
                  l.outBooksAsOf(cash.str('as_of')),
              ], through: reach.at('complete_through')),
            ],
          );
        },
      ),
    );
  }
}

/// الجواب بجملته من الخادم، بلون حكمه.
class _Answer extends StatelessWidget {
  const _Answer(this.text, this.tone);

  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) => Text(
    serverText(context, text),
    style: context.text.titleLarge!.copyWith(
      color: tone == Tone.neutral ? context.lyn.ink : context.lyn.fg(tone),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.s),
    child: Text(serverText(context, text), style: context.text.bodySmall),
  );
}

/// هل نصل؟
class _Reach extends StatelessWidget {
  const _Reach(this.d);

  final J d;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final r = d.o('reach'), y = r.o('year_end'), f = r.o('forecast');
    final cur = d.str('currency_label');
    final head = SectionHead(l.outReach);
    if (r.str('state') != 'ok') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [head, UnknownPanel(r.str('label'), r.s('reason'))],
      );
    }
    final so = r.o('so_far'), left = r.o('left'), parts = r.o('parts');
    final expense = d.str('basis') == 'books.expense';
    final months = r.l('months');
    final plan = r.has('plan');
    final forecasted = f.str('state') == 'ok';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        head,
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.outYear(r.str('label'), monthText(context, r.str('year'))),
                style: context.text.bodySmall,
              ),
              const SizedBox(height: Gap.xs),
              _Answer(d.str('verdict'), _reachTone(y.s('reach'))),
              if (r.has('closed')) _Note(r.str('closed')),
              if (y.has('expected')) ...[
                const SizedBox(height: Gap.l),
                Text(l.outYearEnd, style: context.text.bodySmall),
                MoneyFigure(y.str('expected'), cur),
                Text(_range(l, y), style: context.text.bodyMedium),
                if (forecasted) _Note(f.str('basis')),
              ] else if (y.has('actual')) ...[
                const SizedBox(height: Gap.l),
                Text(l.outYearEnded, style: context.text.bodySmall),
                MoneyFigure(y.str('actual'), cur),
              ] else if (r.has('year_reason'))
                _Note(r.str('year_reason')),
              if (r.has('forecast') && !forecasted)
                _Note(l.outNoForecast(f.str('reason'))),
              const SizedBox(height: Gap.s),
              if (plan) FigureRow(l.outBudget, money(r.str('plan'))),
              if (r.has('budget_reason')) _Note(r.str('budget_reason')),
              if (r.has('so_far'))
                FigureRow(
                  l.outSoFar(monthText(context, so.str('to'))),
                  money(so.str('actual')),
                  note: listed(context, [
                    switch (so.str('standing')) {
                      'on' => l.outOn,
                      'better' => l.outBetter,
                      'worse' => l.outWorse,
                      _ => '', // والفرق بعده مكتوب
                    },
                    money(so.str('difference'), sign: true),
                    if (so.has('pct'))
                      ltr('${money(so.str('pct'), sign: true)}%'),
                  ]),
                ),
              if (left.i('months') > 0)
                FigureRow(
                  l.outLeft,
                  money(left.str('amount')),
                  note: !left.has('monthly')
                      ? (expense ? l.outSpent : l.outReached)
                      : left.i('months') == 1
                      ? l.outInDays(l.daysN(left.i('days')))
                      : l.outMonthly(
                          money(left.str('monthly')),
                          l.daysN(left.i('days')),
                        ),
                ),
              if (r.has('parts')) ...[
                const SizedBox(height: Gap.s),
                Text(l.outParts, style: context.text.titleSmall),
                FigureRow(
                  l.outPartQty,
                  money(parts.str('quantity'), sign: true),
                  note: parts.has('units') && parts.has('planned_units')
                      ? l.outPartUnits(
                          money(parts.str('units')),
                          money(parts.str('planned_units')),
                        )
                      : null,
                ),
                parts.has('price')
                    ? FigureRow(
                        l.outPartPrice,
                        money(parts.str('price'), sign: true),
                        note: l.outPartPriceNote,
                      )
                    : FigureRow(
                        l.outPartRest,
                        money(parts.str('rest'), sign: true),
                        note: parts.has('other')
                            ? l.outPartOther(money(parts.str('other')))
                            : null,
                      ),
              ] else if (r.has('parts_reason'))
                _Note(r.str('parts_reason')),
              const SizedBox(height: Gap.l),
              RangeChart(
                _line(context, months),
                say: '${l.outChartSay(r.str('label'))} ${d.str('verdict')}',
                done: l.outDone,
                ahead: l.outAhead,
                range: l.outRangeKey,
                line: l.outBudget,
                format: (v) => shortMoney(l, v, of: cur),
              ),
              for (final n in r.strings('notes').toSet()) _Note(n),
              const SizedBox(height: Gap.s),
              Fold(
                label: l.outMonthsTable,
                header: Text(l.outMonthsTable, style: context.text.titleSmall),
                child: FigureTable(
                  [
                    l.outMonth,
                    if (plan) l.outBudget,
                    l.outActual,
                    l.outAhead,
                    l.outRangeCol,
                  ],
                  [
                    for (final m in months)
                      [
                        [
                          monthText(context, m.str('month')),
                          if (m.str('state') == 'current') l.outPartial,
                        ].join('\n'),
                        if (plan) m.has('plan') ? money(m.str('plan')) : '—',
                        m.has('actual')
                            ? money(m.str('actual'))
                            : m.str('state') == 'ahead'
                            ? ''
                            : l.outUnknown,
                        if (m.has('expected')) money(m.str('expected')) else '',
                        !m.has('expected')
                            ? ''
                            : m.has('low')
                            ? l.outTo(money(m.str('low')), money(m.str('high')))
                            : l.outNoRangePlain,
                      ],
                  ],
                ),
              ),
              if (forecasted) ...[
                const SizedBox(height: Gap.xs),
                Fold(
                  label: l.outHow,
                  header: Text(l.outHow, style: context.text.titleSmall),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${f.str('method_label')}: ${f.str('method_text')}',
                        style: context.text.bodyMedium,
                      ),
                      if (f.o('turn').has('off'))
                        _Note(
                          l.outTurn(
                            f.o('turn').i('months'),
                            ltr('${money(f.o('turn').str('off'))}%'),
                          ),
                        ),
                      if (f.has('lean'))
                        _Note(
                          f.o('lean').b('more')
                              ? l.outLeanMore(f.o('lean').i('months'))
                              : l.outLeanLess(f.o('lean').i('months')),
                        ),
                      if (f.l('tried').isNotEmpty) ...[
                        const SizedBox(height: Gap.s),
                        FigureTable(
                          [l.outMonth, l.outSaid, l.outWas],
                          [
                            for (final t in f.l('tried'))
                              [
                                monthText(context, t.str('month')),
                                money(t.str('said')),
                                money(t.str('was')),
                              ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// المجموع منذ أول السنة، والمتقطع يبدأ من آخر ما حصل.
  static List<RangePoint> _line(BuildContext context, List<J> months) {
    final last = months.lastIndexWhere((m) => m.o('total').has('actual'));
    return [
      for (final (i, m) in months.indexed)
        if (m.o('total') case final t)
          () {
            final joint =
                i == last && i + 1 < months.length && !t.has('expected');
            return RangePoint(
              monthText(context, m.str('month')),
              actual: t.s('actual'),
              expected: joint ? t.s('actual') : t.s('expected'),
              low: joint ? t.s('actual') : t.s('low'),
              high: joint ? t.s('actual') : t.s('high'),
              line: t.s('plan'),
            );
          }(),
    ];
  }
}

/// متى يضيق النقد؟
class _Cash extends StatelessWidget {
  const _Cash(this.d);

  final J d;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = d.o('cash');
    final head = SectionHead(l.outCash);
    if (c.str('state') != 'ok') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [head, UnknownPanel(l.outCashUnknown, c.s('reason'))],
      );
    }
    final forecast = c.has('expected');
    final line = forecast ? c.o('expected') : c.o('recorded');
    final cur = d.str('currency_label');
    final floor = c.s('floor');
    final weeks = c.l('weeks');
    final day = c.str('as_of');
    final below = line.o('below').has('week')
        ? line.o('below').i('week')
        : null;
    final basis = [
      for (final b in c.l('basis'))
        if (weeks.any((w) => w.o('parts').n(b.str('key')) != 0)) b,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        head,
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.outWeeks(dayText(context, day)),
                style: context.text.bodySmall,
              ),
              const SizedBox(height: Gap.xs),
              _Answer(
                d.str('cash_verdict'),
                line.has('below')
                    ? Tone.bad
                    : line.has('may_below')
                    ? Tone.warn
                    : Tone.ok,
              ),
              const SizedBox(height: Gap.l),
              Text(
                l.outLowest(dayText(context, line.o('lowest').str('day'))),
                style: context.text.bodySmall,
              ),
              MoneyFigure(line.o('lowest').str('amount'), cur),
              const SizedBox(height: Gap.s),
              FigureRow(
                l.outOpening(dayText(context, day)),
                money(c.str('opening')),
              ),
              FigureRow(
                l.outAfterWeeks,
                money(line.str('end')),
                // المدى في آخر أسبوع، من صفه.
                note: weeks.isEmpty
                    ? null
                    : _range(
                        l,
                        J({
                          'low': weeks.last.s(
                            forecast ? 'low' : 'recorded_low',
                          ),
                          'high': weeks.last.s(
                            forecast ? 'high' : 'recorded_high',
                          ),
                        }),
                      ),
              ),
              floor == null
                  ? FigureRow(l.outFloor, l.outUnset, note: l.outFloorZero)
                  : FigureRow(l.outFloor, money(floor)),
              if (!forecast) _Note(l.outRecordedOnly(c.str('expected_reason'))),
              const SizedBox(height: Gap.l),
              RangeChart(
                [
                  for (final p in c.l('past'))
                    if (p.str('day').compareTo(day) < 0)
                      RangePoint(
                        dayText(context, p.str('day')),
                        at: DateTime.tryParse(p.str('day')),
                        actual: p.s('amount'),
                        line: floor,
                      ),
                  RangePoint(
                    dayText(context, day),
                    at: DateTime.tryParse(day),
                    actual: c.s('opening'),
                    expected: c.s('opening'),
                    low: c.s('opening'),
                    high: c.s('opening'),
                    line: floor,
                  ),
                  for (final p in c.l('days'))
                    RangePoint(
                      dayText(context, p.str('day')),
                      at: DateTime.tryParse(p.str('day')),
                      expected: p.s('value'),
                      low: p.s('low'),
                      high: p.s('high'),
                      line: floor,
                    ),
                ],
                say: '${l.outCashSay} ${d.str('cash_verdict')}',
                done: l.outCashDone,
                ahead: forecast ? l.outAhead : l.outRecorded,
                range: forecast ? l.outCashRange : l.outCashRangeRecorded,
                line: l.outFloor,
                format: (v) => shortMoney(l, v, of: cur),
              ),
              for (final n in [...c.strings('gaps'), ...c.strings('notes')])
                _Note(n),
              const SizedBox(height: Gap.s),
              Fold(
                label: l.outWeekTable,
                header: Text(l.outWeekTable, style: context.text.titleSmall),
                child: FigureTable(
                  [
                    l.outWeek,
                    l.outWeekLowest,
                    forecast ? l.outWeekEnd : l.outWeekEndRecorded,
                    l.outRangeCol,
                    if (forecast) l.outWeekEndRecorded,
                  ],
                  strong: {
                    for (final (i, w) in weeks.indexed)
                      if (below != null && w.i('week') == below) i,
                  },
                  [
                    for (final w in weeks)
                      [
                        '${w.i('week')} · ${dayText(context, w.str('to'))}',
                        money(w.str('lowest')),
                        money(w.str(forecast ? 'expected' : 'recorded')),
                        w.has(forecast ? 'low' : 'recorded_low')
                            ? l.outTo(
                                money(w.str(forecast ? 'low' : 'recorded_low')),
                                money(
                                  w.str(forecast ? 'high' : 'recorded_high'),
                                ),
                              )
                            : l.outNoRangePlain,
                        if (forecast) money(w.str('recorded')),
                      ],
                  ],
                ),
              ),
              if (basis.isNotEmpty)
                Fold(
                  label: l.outFlowTable,
                  header: Text(l.outFlowTable, style: context.text.titleSmall),
                  child: FigureTable(
                    [
                      l.outWeek,
                      for (final b in basis)
                        b.b('recorded')
                            ? b.str('label')
                            : l.outExpectedOf(b.str('label')),
                    ],
                    [
                      for (final w in weeks)
                        [
                          '${w.i('week')} · ${dayText(context, w.str('to'))}',
                          for (final b in basis)
                            w.o('parts').has(b.str('key'))
                                ? money(
                                    w.o('parts').str(b.str('key')),
                                    sign: true,
                                  )
                                : '—',
                        ],
                    ],
                  ),
                ),
              Fold(
                label: l.outFrom,
                header: Text(l.outFrom, style: context.text.titleSmall),
                child: _From(c),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// من أين كل رقم في النقد، وما كُتب في Hub، وما حُسب مرة وله قيدان.
class _From extends StatelessWidget {
  const _From(this.c);

  final J c;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final b in c.l('basis')) ...[
          Text(b.str('label'), style: context.text.titleSmall),
          Text(
            serverText(context, b.str('from')),
            style: context.text.bodySmall,
          ),
          const SizedBox(height: Gap.s),
        ],
        if (c.l('items').isNotEmpty) ...[
          const SizedBox(height: Gap.s),
          Text(l.outItems, style: context.text.titleSmall),
          for (final x in c.l('items'))
            FigureRow(
              x.str('name'),
              money(x.str('amount')),
              note: [
                dayText(context, x.str('on')),
                if (x.str('on') != x.str('day')) l.outItemPast,
              ].join(' · '),
            ),
        ],
        if (c.l('same').isNotEmpty) ...[
          const SizedBox(height: Gap.s),
          Text(l.outSame, style: context.text.titleSmall),
          Text(l.outSameNote, style: context.text.bodySmall),
          for (final x in c.l('same'))
            FigureRow(
              x.str('name'),
              money(x.str('amount')),
              note: listed(context, [
                ltr(x.str('document')),
                dayText(context, x.str('document_day')),
              ]),
            ),
        ],
        if (c.l('twice').isNotEmpty) ...[
          const SizedBox(height: Gap.s),
          Text(l.outTwice, style: context.text.titleSmall),
          for (final x in c.l('twice'))
            FigureRow(
              x.str('name'),
              money(x.str('amount')),
              note: listed(context, [
                x.str('with'),
                dayText(context, x.str('day')),
              ]),
            ),
        ],
      ],
    );
  }
}

/// ماذا أفعل؟ مما قالته الأرقام، وكل ما له شاشة يُفتح.
class _Do extends StatelessWidget {
  const _Do(this.d);

  final J d;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cur = d.str('currency_label');
    String aging(String side, [String? bucket]) => pathOf('/ops/books/aging', {
      'company': d.str('company'),
      'side': side,
      'bucket': bucket,
    });
    final rows = [
      for (final t in d.l('todo'))
        ?switch (t.str('key')) {
          'short' => LynRow(
            title: l.outDoShort(
              '${money(t.str('amount'))} $cur',
              dayText(context, t.str('lowest_day')),
            ),
            titleLines: 3,
            subtitle: l.outDoShortNote(
              money(t.str('later')),
              money(t.str('bills')),
            ),
            subtitleLines: 4,
            onTap: () => context.push(aging('receivable')),
          ),
          'stuck' => LynRow(
            title: l.outDoStuck('${money(t.str('amount'))} $cur'),
            titleLines: 3,
            subtitle: t.b('measured')
                ? l.outDoStuckLate
                : l.outDoStuckUnmeasured,
            subtitleLines: 3,
            onTap: () => context.push(aging('receivable', 'older')),
          ),
          'pace' => LynRow(
            title: [
              for (final last in [t.i('months') == 1])
                (d.str('basis') == 'books.expense'
                    ? l.outDoPaceExpense
                    : l.outDoPace)(
                  '${money(t.str(last ? 'amount' : 'monthly'))} $cur',
                  last ? l.outInDays(l.daysN(t.i('days'))) : l.outPerMonth,
                ),
            ].single,
            titleLines: 3,
            subtitle: l.outDaysLeft(l.daysN(t.i('days'))),
          ),
          'no_floor' => LynRow(
            title: l.outDoNoFloor,
            titleLines: 2,
            subtitle: l.outDoNoFloorNote,
            subtitleLines: 3,
          ),
          'gaps' => LynRow(
            title: l.outDoGaps,
            titleLines: 2,
            subtitle: l.outDoGapsNote,
            subtitleLines: 3,
          ),
          'no_budget' => LynRow(
            title: l.outDoNoBudget,
            titleLines: 2,
            subtitle: l.outDoNoBudgetNote,
            subtitleLines: 3,
          ),
          _ => null, // حال أضافها خادم أحدث: لا يُختلق لها نص
        },
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [SectionHead(l.outDo), Panel.rows(rows)],
    );
  }
}

/// «ماذا لو»: مقابض يحسبها الخادم، والنتيجة بجانب الأصل. لا شيء يُكتب.
class _WhatIf extends StatefulWidget {
  const _WhatIf(this.d, {super.key, required this.onTry});

  final J d;
  final ValueChanged<Map<String, String>> onTry;

  @override
  State<_WhatIf> createState() => _WhatIfState();
}

class _WhatIfState extends State<_WhatIf> {
  late final Map<String, TextEditingController> _in = {
    for (final k in _levers.take(4)) k: TextEditingController(text: _was(k)),
  };
  late bool _once = _had.b('once');

  /// آخر ما حسب به الخادم. ورد مقبض مردود يأتي بأصفار لم يحسب بها شيئاً.
  late J _had = widget.d.o('levers');

  /// ما في الخانات حين أُرسلت، أو حين بُنيت.
  late Map<String, String> _sent = {for (final k in _in.keys) k: _was(k)};
  late bool _sentOnce = _once;

  /// قيمة المقبض كما حسب بها الخادم، والصفر خانة خالية.
  String _was(String k) => _had.n(k) == 0 ? '' : _had.str(k);

  /// الخانات تتبع ما حسب به الخادم حين يتغير، وما كُتب ولم يُرسل يبقى.
  @override
  void didUpdateWidget(_WhatIf old) {
    super.didUpdateWidget(old);
    if (widget.d.has('lever_error')) return;
    final was = _had, now = _had = widget.d.o('levers');
    for (final e in _in.entries) {
      if (was.n(e.key) == now.n(e.key)) continue;
      if (e.value.text.trim() == _sent[e.key]) {
        _sent[e.key] = e.value.text = _was(e.key);
      }
    }
    if (was.b('once') != now.b('once') && _once == _sentOnce) {
      _sentOnce = _once = now.b('once');
    }
  }

  @override
  void dispose() {
    for (final c in _in.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _send() {
    FocusScope.of(context).unfocus();
    _sent = {for (final e in _in.entries) e.key: e.value.text.trim()};
    _sentOnce = _once;
    widget.onTry({..._sent, 'once': _once ? '1' : ''});
  }

  void _fill(J x) {
    setState(() {
      for (final e in _in.entries) {
        e.value.text = x.n(e.key) == 0 ? '' : x.str(e.key);
      }
      _once = x.b('once');
    });
    _send();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = widget.d;
    final cur = d.str('currency_label');
    final words = d.strings('lever_words');
    Widget field(String k, String label, String hint) => Padding(
      padding: const EdgeInsets.only(bottom: Gap.m),
      child: TextField(
        key: ValueKey('lever-$k'),
        controller: _in[k],
        keyboardType: const TextInputType.numberWithOptions(
          signed: true,
          decimal: true,
        ),
        inputFormatters: [latinDigits],
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(labelText: label, hintText: hint),
        onSubmitted: (_) => _send(),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.outTry),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.outTryNote, style: context.text.bodySmall),
              const SizedBox(height: Gap.m),
              if (d.l('trials').isNotEmpty) ...[
                Wrap(
                  spacing: Gap.s,
                  runSpacing: Gap.s,
                  children: [
                    for (final t in d.l('trials'))
                      LinkChip(
                        t.str('name'),
                        icon: LynIcons.bookmark,
                        onTap: () => _fill(t.o('levers')),
                      ),
                  ],
                ),
                const SizedBox(height: Gap.m),
              ],
              field('sales', l.outLeverSales, '-10'),
              field('price', l.outLeverPrice, '5'),
              field('delay', l.outLeverDelay, '30'),
              field('expense', l.outLeverExpense(cur), '0'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.outLeverOnce),
                value: _once,
                onChanged: (v) => setState(() => _once = v),
              ),
              const SizedBox(height: Gap.s),
              FilledButton(onPressed: _send, child: Text(l.outTryGo)),
              if (d.has('lever_error')) ...[
                const SizedBox(height: Gap.m),
                NoticeBar(
                  l.outTryFailed(serverText(context, d.str('lever_error'))),
                  tone: Tone.bad,
                  icon: LynIcons.circleAlert,
                ),
              ],
              if (words.isNotEmpty) ...[
                const SizedBox(height: Gap.l),
                _After(d, words),
                TextButton(
                  onPressed: () => _fill(const J({})),
                  child: Text(l.outTryBack),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// التجربة بجانب الأصل، ولكل رقم مداه.
class _After extends StatelessWidget {
  const _After(this.d, this.words);

  final J d;
  final List<String> words;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final r = d.o('reach'), c = d.o('cash'), ct = d.o('cash_trial');
    J line(J of) => of.o(of.has('expected') ? 'expected' : 'recorded');
    final was = line(c), then = line(ct);
    String fall(J x) => x.has('below')
        ? l.outFallWeek(x.o('below').i('week'))
        : x.has('may_below')
        ? l.outFallMay(x.o('may_below').i('week'))
        : l.outFallNone;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.outIf(words.join('؛ ')), style: context.text.titleSmall),
          const SizedBox(height: Gap.s),
          if (r.has('trial')) ...[
            _Pair(
              l.outYearEndOf(r.str('label')),
              money(r.o('year_end').str('expected')),
              money(r.o('trial').str('expected')),
              wasNote: _range(l, r.o('year_end')),
              thenNote: _range(l, r.o('trial')),
            ),
          ],
          if (d.has('cash_trial') && c.str('state') == 'ok') ...[
            _Pair(
              l.outLowestPoint,
              money(was.o('lowest').str('amount')),
              money(then.o('lowest').str('amount')),
              wasNote: dayText(context, was.o('lowest').str('day')),
              thenNote: dayText(context, then.o('lowest').str('day')),
            ),
            _Pair(l.outFall, fall(was), fall(then)),
            _Pair(
              l.outAfterWeeks,
              money(was.str('end')),
              money(then.str('end')),
            ),
          ],
          if (ct.has('verdict')) _Note(ct.str('verdict')),
          for (final n in ct.strings('notes')) _Note(n),
        ],
      ),
    );
  }
}

/// رقم قبل التجربة وبعدها متجاورين، فلا يُسحب جدول ليُقارنا.
class _Pair extends StatelessWidget {
  const _Pair(this.label, this.was, this.then, {this.wasNote, this.thenNote});

  final String label, was, then;
  final String? wasNote, thenNote;

  @override
  Widget build(BuildContext context) {
    Widget side(
      String name,
      String value,
      String? note, {
      bool strong = false,
    }) => Expanded(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: context.text.bodySmall),
            Text(
              value,
              style: context.text.titleSmall!.copyWith(
                fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (note != null) Text(note, style: context.text.bodySmall),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: context.text.bodyMedium),
          const SizedBox(height: Gap.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              side(context.l.outNow, was, wasNote),
              const SizedBox(width: Gap.m),
              side(context.l.outThen, then, thenNote, strong: true),
            ],
          ),
        ],
      ),
    );
  }
}
