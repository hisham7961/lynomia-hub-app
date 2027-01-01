/// ما يسبق الثقة بالرقم وما يتبعه: هل يطابق المصدر، وسعر الصرف المسجل، وإقفال
/// الفترة، وتصنيف الحسابات.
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
import 'company_parts.dart';

Tone _tone(String t) => switch (t) {
  'ok' => Tone.ok,
  'wn' => Tone.warn,
  'bad' => Tone.bad,
  _ => Tone.neutral,
};

String _moment(BuildContext context, DateTime at) =>
    '${context.date(at)} ${context.clock(at)}';

/// المصادر: كل قسم مستورد، هل اكتمل، وهل يطابق أودو.
class SourcesScreen extends StatefulWidget {
  const SourcesScreen({super.key, this.initial = const {}});

  final Map<String, String> initial;

  @override
  State<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends State<SourcesScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks(widget.initial);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.srcTitle)),
      body: LoadView<J>(
        stands: _picks.stands,
        key: _view,
        load: () =>
            _picks.load((q) => context.hub.ops.sources(q['company'] ?? '')),
        emptyWhen: (d) => d.l('parts').isEmpty,
        emptyMessage: l.srcNone,
        builder: (context, d, _) => LynList(
          children: [
            CompanyChip(
              d,
              onPick: (v) {
                _picks.set({'company': v});
                _view.currentState?.reload();
              },
            ),
            for (final p in d.l('parts'))
              Padding(
                padding: const EdgeInsets.only(top: Gap.m),
                child: _Part(
                  p,
                  onMonths: p.has('open')
                      ? () => context.push(
                          pathOf('/ops/sources/months', {
                            'company': d.str('company'),
                            'figure': p.str('open'),
                          }),
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part(this.p, {this.onMonths});

  final J p;
  final VoidCallback? onMonths;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final through = p.at('through');
    final small = context.text.bodySmall;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NameWithState(
            p.str('label'),
            serverText(context, p.str('state')),
            tone: _tone(p.str('tone')),
          ),
          if (p.b('on'))
            Text(
              through == null
                  ? l.figuresNotThrough
                  : l.salesThrough(_moment(context, through)),
              style: small,
            ),
          if (p.has('since'))
            Text(l.srcSince(dayText(context, p.str('since'))), style: small),
          for (final g in p.strings('gaps')) Said(g),
          for (final c in p.l('check')) ...[
            const Divider(height: Gap.xl),
            Text(
              serverText(context, c.str('label')),
              style: context.text.titleSmall,
            ),
            Text(_compared(context, c), style: small),
            for (final m in c.l('months'))
              Said(
                [
                  m.has('month')
                      ? monthText(context, m.str('month'))
                      : l.srcNow,
                  serverText(context, m.str('words')),
                  if (m.has('reason')) serverText(context, m.str('reason')),
                ].join(': '),
              ),
          ],
          if (onMonths != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(onPressed: onMonths, child: Text(l.srcMonths)),
            ),
        ],
      ),
    );
  }

  static String _compared(BuildContext context, J c) {
    final l = context.l;
    if (!c.b('done')) return l.srcNotCompared;
    return listed(context, [
      if (c.i('differs') > 0) l.srcDiffers(c.i('differs')),
      if (c.i('moved') > 0) l.srcMoved(c.i('moved')),
      if (c.i('failed') > 0) l.srcFailed(c.i('failed')),
      if (c.i('agrees') > 0) l.srcAgrees(c.i('agrees')),
      if (c.at('at') case final at?) l.srcAt(_moment(context, at)),
    ]);
  }
}

/// رقم واحد شهراً شهراً: ما في أودو، وما عندنا، والفرق.
class SourceMonthsScreen extends StatefulWidget {
  const SourceMonthsScreen({super.key, required this.query});

  final Map<String, String> query;

  @override
  State<SourceMonthsScreen> createState() => _SourceMonthsScreenState();
}

class _SourceMonthsScreenState extends State<SourceMonthsScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks(widget.query);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.srcMonths)),
      body: LoadView<J>(
        stands: _picks.stands,
        key: _view,
        load: () => _picks.load(context.hub.ops.sourceMonths),
        builder: (context, d, _) => LynList(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LinkChip(
                labelOf(d.l('figures'), d.str('figure')),
                icon: LynIcons.filter,
                onTap: () async {
                  final v = await pickOption(
                    context,
                    l.srcFigure,
                    d.l('figures'),
                  );
                  if (v == null) return;
                  _picks.set({'figure': v, 'company': d.str('company')});
                  await _view.currentState?.reload();
                },
              ),
            ),
            const SizedBox(height: Gap.m),
            if (d.i('off') > 0)
              Text(
                l.srcDiffers(d.i('off')),
                style: context.text.titleMedium!.copyWith(
                  color: context.lyn.fg(Tone.bad),
                ),
              ),
            if (d.l('rows').isEmpty)
              Panel(child: Text(l.srcNotCompared))
            else
              for (final r in d.l('rows'))
                Padding(
                  padding: const EdgeInsets.only(top: Gap.m),
                  child: _Month(r, d),
                ),
          ],
        ),
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month(this.r, this.d);

  final J r, d;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final day = r.str('day');
    final cur = r.str('currency');
    String of(String k) => r.has(k) ? money(r.str(k)) : l.stockUnknown;
    final when = d.b('now')
        ? l.srcNow
        : monthText(context, day.length < 7 ? day : day.substring(0, 7));
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            listed(context, [when, serverText(context, cur)]),
            style: context.text.titleSmall,
          ),
          Text(
            serverText(context, r.str('text')),
            style: context.text.bodyMedium!.copyWith(
              color: switch (r.str('state')) {
                'differs' => context.lyn.fg(Tone.bad),
                'moved' => context.lyn.fg(Tone.warn),
                'agrees' => context.lyn.fg(Tone.ok),
                _ => null,
              },
            ),
          ),
          const SizedBox(height: Gap.xs),
          FigureRow(l.srcTheirs, of('source')),
          FigureRow(l.srcOurs, of('mirror')),
          if (r.has('diff'))
            FigureRow(
              l.srcDiff,
              money(r.str('diff'), sign: true),
              strong: true,
            ),
          if (r.at('at') case final at?)
            Text(l.srcAt(_moment(context, at)), style: context.text.bodySmall),
        ],
      ),
    );
  }
}

/// آخر سعر مسجل لكل زوج حتى يوم.
class ExchangeRatesScreen extends StatefulWidget {
  const ExchangeRatesScreen({super.key});

  @override
  State<ExchangeRatesScreen> createState() => _ExchangeRatesScreenState();
}

class _ExchangeRatesScreenState extends State<ExchangeRatesScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  final _picks = Picks(const {});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.rateTitle)),
      body: LoadView<J>(
        stands: _picks.stands,
        key: _view,
        load: () =>
            _picks.load((q) => context.hub.ops.exchangeRates(q['day'] ?? '')),
        builder: (context, d, _) => LynList(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LinkChip(
                l.rateOn(dayText(context, d.str('day'))),
                icon: LynIcons.calendarDays,
                onTap: () async {
                  final v = await pickDay(context, d.str('day'));
                  if (v == null) return;
                  _picks.set({'day': v});
                  await _view.currentState?.reload();
                },
              ),
            ),
            const SizedBox(height: Gap.m),
            if (d.l('rates').isEmpty)
              Panel(child: Text(l.rateNone))
            else
              Panel.rows([for (final r in d.l('rates')) _Rate(r)]),
            Said(l.rateWhere, small: true),
          ],
        ),
      ),
    );
  }
}

class _Rate extends StatelessWidget {
  const _Rate(this.r);

  final J r;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final small = context.text.bodySmall;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.rateSays(
              serverText(context, r.str('from')),
              money(r.str('rate')),
              serverText(context, r.str('to')),
            ),
            style: context.text.titleMedium,
          ),
          Text(
            listed(context, [
              l.rateOn(dayText(context, r.str('day'))),
              r.has('source')
                  ? serverText(context, r.str('source'))
                  : l.rateNoSource,
              if (r.b('inverted')) l.rateInverted,
            ]),
            style: small,
          ),
          if (r.b('old'))
            Text(
              l.rateOld,
              style: small!.copyWith(color: context.lyn.fg(Tone.warn)),
            ),
        ],
      ),
    );
  }
}

/// إقفال الفترات: حتى متى أُقفلت، وما ينتظر قراراً، ومن أقفل ومن فتح.
class ClosingScreen extends StatefulWidget {
  const ClosingScreen({super.key, this.initial = const {}});

  final Map<String, String> initial;

  @override
  State<ClosingScreen> createState() => _ClosingScreenState();
}

class _ClosingScreenState extends State<ClosingScreen> with ActsOnce {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks(widget.initial);

  @override
  Future<void> reread() => shown(_view.currentState);

  Future<J> _send(J d, String what, Map<String, String?> more) => context
      .hub
      .ops
      .changeClosing({'company': d.str('company'), 'do': what, ...more});

  /// أول ما يُقفل وآخره: ما بعد آخر إقفال، حتى أمس.
  static (DateTime, DateTime) _span(J d) {
    final now = DateTime.now();
    final through = DateTime.tryParse(d.str('closed_through'));
    return (
      through == null
          ? DateTime(now.year - 10)
          : DateTime(through.year, through.month, through.day + 1),
      DateTime(now.year, now.month, now.day - 1),
    );
  }

  Future<void> _ask(J d) async {
    final (first, last) = _span(d);
    final hint = DateTime.tryParse(d.str('suggest')) ?? last;
    final day = await showDatePicker(
      context: context,
      helpText: context.l.closeDay,
      firstDate: first,
      lastDate: last,
      initialDate: hint.isBefore(first) || hint.isAfter(last) ? last : hint,
    );
    if (day == null || !mounted) return;
    final l = context.l;
    await actWhy(
      'ask${d.str('company')}',
      (note) => _send(d, 'ask', {
        'through': isoDay(day),
        'text': note.isEmpty ? null : note,
      }),
      title: l.closeAskThrough(context.date(day)),
      label: l.closeNote,
      action: l.closeAsk,
      required: false,
      done: l.closeAsked,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.closeTitle)),
      body: LoadView<J>(
        stands: _picks.stands,
        key: _view,
        load: () =>
            _picks.load((q) => context.hub.ops.closing(q['company'] ?? '')),
        builder: (context, d, _) {
          final can = d.o('can');
          final closed = d.s('closed_through');
          // يُعاد فتح آخر إقفال وحده: الذي تقف عنده الدفاتر الآن.
          final last =
              ([
                    for (final h in d.l('history'))
                      if (h.str('state') == 'closed') h,
                  ]..sort((a, b) {
                    final by = b.str('through').compareTo(a.str('through'));
                    return by != 0
                        ? by
                        : b.str('decided_at').compareTo(a.str('decided_at'));
                  }))
                  .firstOrNull;
          return LynList(
            children: [
              CompanyChip(
                d,
                onPick: (v) {
                  _picks.set({'company': v});
                  _view.currentState?.reload();
                },
              ),
              const SizedBox(height: Gap.m),
              Panel(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      closed == null
                          ? l.closeOpen
                          : l.closeThrough(dayText(context, closed)),
                      style: context.text.titleLarge,
                    ),
                    Said(l.closeMeans, small: true),
                    if (can.b('ask')) ...[
                      const SizedBox(height: Gap.m),
                      if (_span(d) case (final a, final b) when a.isAfter(b))
                        Text(l.closeNothingLeft)
                      else
                        FilledButton(
                          onPressed: busy ? null : () => _ask(d),
                          child: Text(l.closeAsk),
                        ),
                    ],
                    if (can.b('reopen') && last != null)
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => actWhy(
                                'reopen${last.str('id')}',
                                (why) => _send(d, 'reopen', {
                                  'id': last.str('id'),
                                  'text': why,
                                }),
                                title: l.closeReopenThrough(
                                  dayText(context, last.str('through')),
                                ),
                                label: l.approvalReason,
                                action: l.closeReopen,
                                minLength: 1,
                                done: l.closeReopened,
                              ),
                        child: Text(l.closeReopen),
                      ),
                  ],
                ),
              ),
              if (d.has('waiting')) _waiting(context, d, d.o('waiting'), can),
              if (d.l('history').isNotEmpty) ...[
                SectionHead(l.closeHistory),
                for (final h in d.l('history'))
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.m),
                    child: _Closed(h),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _waiting(BuildContext context, J d, J w, J can) {
    final l = context.l;
    final through = dayText(context, w.str('through'));
    final covers = w.o('covers'), stops = w.o('blockers');
    final blocked = stops.i('entries') + stops.i('documents') > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.closeWaiting),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.closeAskThrough(through), style: context.text.titleMedium),
              Text(
                listed(context, [
                  w.str('asked_by'),
                  if (w.at('asked_at') case final at?) _moment(context, at),
                ]),
                style: context.text.bodySmall,
              ),
              Said(w.str('note')),
              const SizedBox(height: Gap.s),
              FigureRow(l.closeEntries, covers.str('entries')),
              FigureRow(l.closeDocuments, covers.str('documents')),
              if (blocked)
                NoticeBar(
                  l.closeBlocked(stops.i('entries'), stops.i('documents')),
                ),
              if (d.has('why')) Said(d.str('why')),
              if (can.b('approve')) ...[
                const SizedBox(height: Gap.m),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () async {
                          if (await lynConfirm(
                                context,
                                title: l.closeApproveThrough(through),
                                body: l.closeMeans,
                                action: l.closeApprove,
                                cancel: l.actionCancel,
                              ) &&
                              mounted) {
                            await act(
                              () => _send(d, 'approve', {'id': w.str('id')}),
                              done: l.closeApproved,
                            );
                          }
                        },
                  child: Text(l.closeApprove),
                ),
              ],
              if (can.b('refuse'))
                TextButton(
                  onPressed: busy
                      ? null
                      : () => actWhy(
                          'refuse${w.str('id')}',
                          (why) => _send(d, 'refuse', {
                            'id': w.str('id'),
                            'text': why,
                          }),
                          title: l.closeRefuse,
                          label: l.approvalReason,
                          action: l.closeRefuse,
                          minLength: 1,
                          done: l.closeRefused,
                        ),
                  child: Text(l.closeRefuse),
                ),
              if (can.b('withdraw'))
                TextButton(
                  onPressed: busy
                      ? null
                      : () => act(
                          () => _send(d, 'withdraw', {'id': w.str('id')}),
                          done: l.closeWithdrawn,
                        ),
                  child: Text(l.closeWithdraw),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Closed extends StatelessWidget {
  const _Closed(this.h);

  final J h;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    Widget line(String what, String by, String at, [String why = '']) =>
        h.has(at) || h.has(by)
        ? Said(
            listed(context, [
              what,
              h.str(by),
              if (h.at(at) case final d?) _moment(context, d),
              if (h.has(why)) h.str(why),
            ]),
            small: true,
          )
        : const SizedBox.shrink();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NameWithState(
            dayText(context, h.str('through')),
            serverText(context, h.str('label')),
            tone: switch (h.str('state')) {
              'closed' => Tone.ok,
              'reopened' || 'refused' => Tone.warn,
              _ => Tone.neutral,
            },
          ),
          line(l.closeBy, 'asked_by', 'asked_at', 'note'),
          line(l.closeDecided, 'decided_by', 'decided_at', 'decision_reason'),
          line(l.closeOpened, 'reopened_by', 'reopened_at', 'reopen_reason'),
        ],
      ),
    );
  }
}

/// تصنيف حسابات المصروف والإيراد: ما لم يُصنف أولاً.
class BooksKindsScreen extends StatefulWidget {
  const BooksKindsScreen({super.key, this.initial = const {}});

  final Map<String, String> initial;

  @override
  State<BooksKindsScreen> createState() => _BooksKindsScreenState();
}

class _BooksKindsScreenState extends State<BooksKindsScreen> with ActsOnce {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks({
    for (final k in ['company', 'side']) k: ?widget.initial[k],
  });

  @override
  Future<void> reread() => shown(_view.currentState);

  void _set(Map<String, String> v) {
    _picks.set(v);
    _view.currentState?.reload();
  }

  /// تصنيف كُتب ولم يصل: يعود إلى ورقة حسابه وحده.
  final _drafts = <String, (String, String)>{};

  Future<void> _give(J d, J x) => once(() async {
    final l = context.l;
    final key = '${d.str('company')}/${x.str('key')}';
    final said = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _KindSheet(x, d.l('kinds'), _drafts[key]),
    );
    if (said == null || !mounted) return false;
    final (kind, note) = said;
    _drafts[key] = said;
    final ok = await tell(
      () => context.hub.ops.giveBooksKind({
        'company': d.str('company'),
        'account': x.str('key'),
        'kind': kind.isEmpty ? null : kind,
        'note': note.isEmpty ? null : note,
        'seen': x.str('seen'),
      }),
      done: l.kindSaved,
    );
    if (ok) _drafts.remove(key);
    return true;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.kindTitle)),
      body: LoadView<J>(
        stands: _picks.stands,
        key: _view,
        load: () => _picks.load(context.hub.ops.booksKinds),
        builder: (context, d, _) {
          final p = d.o('period');
          return LynList(
            children: [
              CompanyChip(d, onPick: (v) => _set({'company': v})),
              const SizedBox(height: Gap.s),
              Segmented<String>(
                items: [
                  ('expense', l.booksExpenses),
                  ('income', l.booksIncome),
                ],
                value: d.str('side'),
                onChanged: (v) =>
                    _set({'side': v, 'company': d.str('company')}),
              ),
              const SizedBox(height: Gap.m),
              if (d.has('reason'))
                UnknownPanel(l.kindNoList, d.s('reason'))
              else ...[
                Text(switch (d.i('waiting')) {
                  0 => l.kindAllDone,
                  final n => l.kindWaiting(n),
                }, style: context.text.titleMedium),
                if (p.has('from'))
                  Said(
                    l.kindPeriod(
                      dayText(context, p.str('from')),
                      dayText(context, p.str('to')),
                    ),
                    small: true,
                  ),
                if (!d.b('may')) Said(l.kindReadOnly, small: true),
                const SizedBox(height: Gap.m),
                if (d.l('items').isEmpty)
                  Panel(child: Text(l.kindEmpty))
                else
                  Panel.rows([
                    for (final x in d.l('items'))
                      _Account(
                        x,
                        d.str('currency'),
                        onTap: d.b('may') && !busy ? () => _give(d, x) : null,
                      ),
                  ]),
              ],
              for (final n in d.strings('notes')) Said(n, small: true),
            ],
          );
        },
      ),
    );
  }
}

class _Account extends StatelessWidget {
  const _Account(this.x, this.currency, {this.onTap});

  final J x;
  final String currency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final guess = x.o('suggestion');
    final by = [
      if (x.str('by') == 'stated') l.kindStated,
      if (x.has('person')) serverText(context, x.str('person')),
      if (x.at('at') case final at?) context.date(at),
      if (x.has('note')) serverText(context, x.str('note')),
    ];
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NameWithState(
              listed(context, [
                x.str('name'),
                if (x.has('code')) ltr(x.str('code')),
              ]),
              x.has('kind') ? x.str('kind_label') : l.kindNone,
              tone: x.has('kind') ? Tone.ok : Tone.warn,
            ),
            Text(
              x.has('amount')
                  ? '${money(x.str('amount'))} $currency'
                  : l.stockUnknown,
              style: context.text.bodyMedium,
            ),
            if (by.isNotEmpty)
              Text(listed(context, by), style: context.text.bodySmall),
            if (!x.has('kind') && guess.has('kind'))
              Text(
                l.kindMaybe(
                  guess.str('label'),
                  serverText(context, guess.str('why')),
                ),
                style: context.text.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

/// النوع والملاحظة. و«بلا تصنيف» لما صنفه شخص وحده.
class _KindSheet extends StatefulWidget {
  const _KindSheet(this.x, this.kinds, this.draft);

  final J x;
  final List<J> kinds;
  final (String, String)? draft;

  @override
  State<_KindSheet> createState() => _KindSheetState();
}

class _KindSheetState extends State<_KindSheet> {
  late final _note = TextEditingController(
    text: widget.draft?.$2 ?? widget.x.str('note'),
  );

  /// المقترح لا يُختار عن أحد: يُعلَّم ويبقى القرار لمن يلمسه.
  late String? _kind = widget.draft?.$1 ?? widget.x.s('kind');

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final guess = widget.x.o('suggestion').s('kind');
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          Gap.l,
          0,
          Gap.l,
          MediaQuery.viewInsetsOf(context).bottom + Gap.l,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              serverText(context, widget.x.str('name')),
              style: context.text.titleLarge,
            ),
            const SizedBox(height: Gap.s),
            for (final (key, label) in [
              for (final k in widget.kinds)
                (
                  k.str('key'),
                  k.str('key') == guess
                      ? l.kindSuggested(k.str('label'))
                      : k.str('label'),
                ),
              if (widget.x.str('by') == 'given') ('', l.kindNone),
            ])
              LynRow(
                title: label,
                titleLines: 2,
                trailing: _kind == key
                    ? const Icon(LynIcons.check, size: 18)
                    : null,
                onTap: () => setState(() => _kind = key),
              ),
            const SizedBox(height: Gap.s),
            TextField(
              controller: _note,
              inputFormatters: const [ServerLimit(300)],
              buildCounter: limitCounter(_note, 300, near: true),
              maxLines: null,
              decoration: InputDecoration(labelText: l.closeNote),
            ),
            const SizedBox(height: Gap.m),
            FilledButton(
              onPressed: _kind == null
                  ? null
                  : () => Navigator.pop(context, (_kind!, _note.text.trim())),
              child: Text(l.kindSave),
            ),
          ],
        ),
      ),
    );
  }
}
