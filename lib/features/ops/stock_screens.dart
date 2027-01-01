/// ماذا سينفد ومتى: الأصناف التي تحتاج قراراً على مقياس أيام واحد، ثم الصنف
/// بحسابه وتوريده. للقراءة وحدها إلا مهمة المتابعة، ولا أمر شراء من هنا.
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

/// نافذة معدل البيع على الخادم.
const _window = 90;

/// مقياس الأيام في القائمة كلها.
const _scale = 60.0;

Color _stateColor(LynColors c, String state) => switch (state) {
  'out' || 'short' => c.bad,
  'reorder' => c.warn,
  'ok' => c.ok,
  _ => c.ink3,
};

Tone _stateTone(String state) => switch (state) {
  'out' || 'short' => Tone.bad,
  'reorder' => Tone.warn,
  'ok' => Tone.ok,
  _ => Tone.neutral,
};

int? _daysTo(String from, String to) {
  final a = DateTime.tryParse('${from}T00:00:00Z');
  final b = DateTime.tryParse('${to}T00:00:00Z');
  return a == null || b == null ? null : b.difference(a).inDays;
}

/// العلامة على المقياس، بالأيام: مهلة طلب جديد، وبها يحكم الخادم؛ وإلا فأمر في
/// الطريق لم يفت موعده.
int? _supplyIn(J x) => x.has('lead') ? x.i('lead') : _arrivesIn(x);

/// يوم وصول ما في الطريق على مقياس التغطية نفسه: فرقه عن يوم النفاد من اليومين
/// كما أرسلهما الخادم.
int? _arrivesIn(J x) {
  if (!x.has('arrives') || x.b('late')) return null;
  final after = _daysTo(x.str('runs_out'), x.str('arrives'));
  return after == null ? null : x.i('cover') + after;
}

/// كمية بوحدة صنفها إن ذكرها المصدر.
String _qty(J x, String key) =>
    [money(x.str(key)), if (x.has('unit')) x.str('unit')].join(' ');

/// ما يكتبه الخادم بجانب هذه الأرقام: الوحدة، وأن المرتجع لا يُطرح.
class _Basis extends StatelessWidget {
  const _Basis(this.x);

  final J x;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final t in [
        ...x.strings('basis'),
        if (x.has('key') && !x.has('unit')) context.l.stockNoUnit,
      ])
        Padding(
          padding: const EdgeInsets.only(top: Gap.s),
          child: Text(serverText(context, t), style: context.text.bodySmall),
        ),
    ],
  );
}

class StockScreen extends StatefulWidget {
  const StockScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company · state.
  final Map<String, String> initial;

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> with PagedItems {
  final _view = GlobalKey<LoadViewState<J>>();

  @override
  Map<String, String> get firstPicks => widget.initial;

  @override
  Future<J> fetchPage(Map<String, String> q) => context.hub.ops.stock(q);

  void _set(Map<String, String> change) {
    picks.set(change);
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.stockTitle)),
      body: LoadView<J>(
        stands: picks.stands,
        key: _view,
        load: loadFirst,
        builder: (context, d, reload) {
          final counts = d.o('counts'), filter = d.str('filter');
          final sales = d.o('sales'), orders = d.o('purchases');
          final policy = d.o('policy');
          final items = itemsOf(d);
          final company = d.str('company');
          final known = d.str('state') == 'ok';
          return LynList(
            children: [
              CompanyChip(d, onPick: (v) => _set({'company': v})),
              if (!known)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.m),
                  child: UnknownPanel(l.stockQtyUnknown, d.s('reason')),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.m),
                  child: Text(
                    counts.i('all') == 0
                        ? l.stockNone
                        : sales.str('state') != 'ok'
                        ? l.stockRateUnknown(
                            serverText(context, sales.str('reason')),
                          )
                        : l.stockNeeds(counts.i('needs')),
                    style: sales.str('state') == 'ok' && counts.i('all') > 0
                        ? context.text.headlineSmall
                        : context.text.bodyMedium,
                  ),
                ),
                if (orders.str('state') != 'ok')
                  NoticeBar(
                    l.stockOrdersUnknown(
                      serverText(context, orders.str('reason')),
                    ),
                  ),
                if (filter == 'needs' && counts.i('unknown') > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.m),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LinkChip(
                        l.stockNotJudged(counts.i('unknown')),
                        icon: LynIcons.info,
                        onTap: () => _set({'state': 'unknown'}),
                      ),
                    ),
                  ),
              ],
              FollowUp(
                d.o('followup'),
                about: company,
                create: (input) => context.hub.ops.stockFollowUp({
                  'company': company,
                  ...input,
                }),
                reject: (why) =>
                    context.hub.ops.rejectStockFollowUp(company, why),
                reload: reload,
                ownTitle: l.stockOwnTask,
                proposedNote: l.stockProposedNote,
                rejected: l.stockRejected,
              ),
              if (known && counts.i('all') > 0) ...[
                const SizedBox(height: Gap.xl),
                FilterChips<String>(
                  items: [
                    for (final s in d.l('states'))
                      (
                        s.str('key'),
                        [s.str('label'), ?counts.s(s.str('key'))].join(' '),
                      ),
                  ],
                  value: filter,
                  onChanged: (v) => _set({'state': v}),
                ),
                const SizedBox(height: Gap.m),
                if (items.isEmpty)
                  Panel(
                    child: Text(
                      l.stockNoneState,
                      style: context.text.bodyMedium,
                    ),
                  )
                else ...[
                  Panel.rows([
                    for (final x in items)
                      _Item(
                        x,
                        onTap: () => context.push(
                          pathOf('/ops/stock/item', {
                            'company': company,
                            'item': x.str('key'),
                          }),
                        ),
                      ),
                  ]),
                  if (items.any((x) => x.has('cover'))) ...[
                    const SizedBox(height: Gap.s),
                    Text(l.stockScale, style: context.text.bodySmall),
                  ],
                  _Basis(d),
                ],
                moreButton(d),
              ],
              SectionHead(l.stockHow),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Gap.s,
                  children: [
                    for (final t in [
                      l.stockHowFree,
                      l.stockHowRate,
                      l.stockHowLead(
                        policy.has('lead')
                            ? l.daysN(policy.i('lead'))
                            : l.stockLeadUnset,
                      ),
                      l.stockHowSuggest(
                        l.daysN(policy.i('safety')),
                        l.daysN(policy.i('order')),
                      ),
                      if (d.i('unclassified') > 0)
                        l.stockUnclassified(d.i('unclassified')),
                      for (final n in {
                        for (final k in ['stock', 'sales', 'purchases'])
                          ...d.o(k).strings('notes'),
                      })
                        n,
                    ])
                      Text(
                        serverText(context, t),
                        style: context.text.bodySmall,
                      ),
                    Text(switch (d.o('stock').at('complete_through')) {
                      null => l.figuresNotThrough,
                      final at => l.salesThrough(
                        '${context.date(at)} ${context.clock(at)}',
                      ),
                    }, style: context.text.bodySmall),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// صنف على مقياس الأيام: كم يكفي، ومتى يصل البديل، وما المقترح.
class _Item extends StatelessWidget {
  const _Item(this.x, {required this.onTap});

  final J x;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final kind = x.str('state');
    final color = _stateColor(c, kind);
    final supply = _supplyIn(x);
    final incoming = x.n('incoming') > 0;
    final facts = [
      if (x.has('free')) l.stockFree(_qty(x, 'free')),
      if (x.n('rate') > 0) l.stockRate(money(x.str('rate'))),
      if (incoming)
        x.b('late')
            ? l.stockComingLate(money(x.str('incoming')))
            : x.has('arrives')
            ? l.stockComingOn(
                money(x.str('incoming')),
                dayText(context, x.str('arrives')),
              )
            : l.stockComing(money(x.str('incoming'))),
      if (x.has('class')) l.stockClass(x.str('class')),
    ];
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    serverText(context, x.str('name')),
                    style: context.text.titleSmall,
                  ),
                ),
                const SizedBox(width: Gap.m),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * .4,
                  ),
                  child: Text(
                    x.has('cover')
                        ? (kind == 'out' ? l.stockOut : l.daysN(x.i('cover')))
                        : kind == 'idle'
                        ? l.stockNoSales
                        : kind == 'out'
                        ? l.stockOut
                        : l.stockUnknown,
                    style: context.text.titleSmall!.copyWith(
                      color: switch (_stateTone(kind)) {
                        Tone.bad => c.fg(Tone.bad),
                        Tone.warn => c.fg(Tone.warn),
                        _ => c.ink,
                      },
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            if (x.has('cover')) ...[
              const SizedBox(height: Gap.xs),
              ScaleBar(
                value: x.n('cover'),
                max: _scale,
                mark: supply?.toDouble(),
                color: color,
              ),
              const SizedBox(height: Gap.xs),
            ],
            Text(listed(context, facts), style: context.text.bodySmall),
            if (x.has('suggest'))
              Padding(
                padding: const EdgeInsets.only(top: Gap.xs),
                child: Text(
                  l.stockOrder(_qty(x, 'suggest')),
                  style: context.text.titleSmall,
                ),
              )
            else if (x.has('why'))
              Text(
                serverText(context, x.str('why')),
                style: context.text.bodySmall,
              )
            else if (x.has('suggest_why') &&
                const ['out', 'short', 'reorder'].contains(kind))
              Text(
                serverText(context, x.str('suggest_why')),
                style: context.text.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

/// الصنف: متى ينفد ومتى يصل بديله على خط زمن واحد، ثم الحساب، ثم التوريد.
class StockItemScreen extends StatelessWidget {
  const StockItemScreen({super.key, required this.company, required this.item});

  final String company, item;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.stockTitle)),
      body: LoadView<J>(
        load: () => context.hub.ops.stockItem(company, item),
        builder: (context, x, _) => LynList(
          children: [
            Text(
              serverText(context, x.str('name')),
              style: context.text.headlineSmall,
            ),
            const SizedBox(height: Gap.s),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusPill(
                x.str('state_label'),
                tone: _stateTone(x.str('state')),
              ),
            ),
            const SizedBox(height: Gap.m),
            _When(x),
            _Suggest(x),
            SectionHead(l.stockHow),
            _Working(x),
            _Basis(x),
            SectionHead(l.stockPurchases),
            _Purchases(x),
            SectionHead(l.stockWhere),
            _Places(x),
          ],
        ),
      ),
    );
  }
}

/// السؤال وجوابه: ينفد يوم كذا، ويصل البديل يوم كذا، وبينهما فجوة أو لا.
class _When extends StatelessWidget {
  const _When(this.x);

  final J x;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final stock = x.o('stock');
    if (stock.str('state') != 'ok') {
      return UnknownPanel(l.stockQtyUnknown, stock.s('reason'));
    }
    final out = x.str('state') == 'out';
    if (!x.has('cover')) {
      return UnknownPanel(
        out
            ? l.stockOutNow
            : x.str('state') == 'idle'
            ? l.stockNoSales
            : l.stockWhenUnknown,
        x.s('why') ??
            (x.o('sales').str('state') == 'ok'
                ? null
                : x.o('sales').s('reason')),
      );
    }
    final cover = x.i('cover');
    final comes = _arrivesIn(x), lead = x.has('lead') ? x.i('lead') : null;
    final gap = comes == null ? 0 : comes - cover;
    // العلامة ما تقوله الأسطر تحتها: توريد يصل بعد النفاد، وإلا المهلة.
    final supply = gap > 0 ? comes : lead ?? comes;
    final max = [cover, supply ?? 0, 7].reduce((a, b) => a > b ? a : b) * 1.05;
    return Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            out
                ? l.stockOutNow
                : l.stockRunsOut(dayText(context, x.str('runs_out'))),
            style: context.text.titleLarge,
          ),
          if (!out)
            Text(
              '${l.daysN(cover)} ${l.stockLasts}',
              style: context.text.bodyMedium,
            ),
          const SizedBox(height: Gap.m),
          ScaleBar(
            value: cover.toDouble(),
            max: max,
            mark: supply?.toDouble(),
            color: _stateColor(c, x.str('state')),
          ),
          const SizedBox(height: Gap.s),
          for (final t in [
            if (x.n('incoming') > 0 && x.b('late'))
              l.stockComingLate(_qty(x, 'incoming'))
            else if (x.has('arrives'))
              l.stockArrivesOn(dayText(context, x.str('arrives'))),
            lead == null
                ? '${l.stockLead}: ${l.stockUnknown}'
                : l.stockIfOrdered(l.daysN(lead)),
          ])
            Text(t, style: context.text.titleSmall),
          if (gap > 0)
            Text(
              l.stockGap(l.daysN(gap)),
              style: context.text.bodyMedium!.copyWith(color: c.fg(Tone.bad)),
            ),
        ],
      ),
    );
  }
}

class _Suggest extends StatelessWidget {
  const _Suggest(this.x);

  final J x;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = x.o('policy');
    if (x.has('suggest')) {
      return Padding(
        padding: const EdgeInsets.only(top: Gap.m),
        child: Panel(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.stockOrder(_qty(x, 'suggest')),
                style: context.text.titleLarge,
              ),
              const SizedBox(height: Gap.xs),
              Text(
                l.stockSuggestWhy(
                  l.daysN(x.i('lead')),
                  l.daysN(p.i('safety')),
                  l.daysN(p.i('order')),
                ),
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
      );
    }
    // السبب نفسه مقول فوقه حين لا يُعرف متى ينفد.
    if (!x.has('suggest_why') || x.s('suggest_why') == x.s('why')) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: Text(
        l.stockNoSuggest(serverText(context, x.str('suggest_why'))),
        style: context.text.bodyMedium,
      ),
    );
  }
}

/// الحساب سطراً سطراً كما يُقرأ على ورقة.
class _Working extends StatelessWidget {
  const _Working(this.x);

  final J x;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    String v(String k) => x.has(k) ? money(x.str(k)) : l.stockUnknown;
    final sold = x.o('sold_in');
    final sales = x.o('sales'), orders = x.o('purchases');
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FigureRow(l.stockOnHand, v('on_hand'), note: x.s('unit')),
          FigureRow(l.stockReserved, v('reserved')),
          FigureRow(l.stockAvailable, v('free'), strong: true),
          const Divider(),
          if (x.str('state') == 'idle')
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(l.stockNoSales, style: context.text.bodyMedium),
            )
          else ...[
            FigureRow(
              l.stockSold(
                l.daysN(x.has('rate_days') ? x.i('rate_days') : _window),
              ),
              v('sold'),
              note: sales.str('state') == 'ok'
                  ? x.i('rate_days') != _window
                        ? null
                        : l.salesFromTo(
                            ltr(sold.str('from')),
                            ltr(sold.str('to')),
                          )
                  : sales.s('reason'),
            ),
            FigureRow(l.stockDaily, v('rate'), strong: true),
          ],
          const Divider(),
          FigureRow(
            l.stockIncoming,
            v('incoming'),
            note: orders.str('state') == 'ok'
                ? x.has('dead')
                      ? l.stockDead(money(x.str('dead')))
                      : x.has('incoming')
                      ? null
                      : x.s('why')
                : orders.s('reason'),
          ),
          FigureRow(
            l.stockLead,
            x.has('lead') ? l.daysN(x.i('lead')) : l.stockUnknown,
            note: switch (x.str('lead_from')) {
              'item' => l.stockLeadItem(x.i('lead_orders')),
              'vendor' => l.stockLeadVendor(x.i('lead_orders')),
              'setting' => l.stockLeadSetting,
              _ => null,
            },
          ),
          // الفئة لا تُرسل إلا لمن يرى المبيعات، فبابها له وحده.
          if (x.has('class') && x.has('sold_in') && x.n('sold') > 0)
            Padding(
              padding: const EdgeInsets.only(top: Gap.s),
              child: OutlinedButton(
                onPressed: () => context.push(
                  pathOf('/ops/sales/evidence', {
                    'company': x.str('company'),
                    'metric': 'sales.confirmed',
                    'from': sold.str('from'),
                    'to': sold.str('to'),
                    'by': 'product',
                    'group': x.str('key'),
                  }),
                ),
                child: Text(l.stockSalesDocs),
              ),
            ),
        ],
      ),
    );
  }
}

class _Purchases extends StatelessWidget {
  const _Purchases(this.x);

  final J x;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final orders = x.o('purchases');
    if (orders.str('state') != 'ok') {
      return Panel(
        child: Text(
          serverText(context, orders.str('reason')),
          style: context.text.bodyMedium,
        ),
      );
    }
    final list = x.o('records').l('purchases');
    if (list.isEmpty) {
      return Panel(
        child: Text(l.stockPurchasesNone, style: context.text.bodyMedium),
      );
    }
    final today = x.o('stock').str('as_of');
    return Panel.rows([
      for (final p in list)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      p.s('vendor') ?? ltr(p.str('name')),
                      style: context.text.titleSmall,
                    ),
                  ),
                  const SizedBox(width: Gap.m),
                  Flexible(
                    child: Text(
                      l.stockReceived(
                        money(p.str('received')),
                        _qty(p, 'quantity'),
                      ),
                      style: context.text.titleSmall,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: ColoredBox(
                  color: c.up,
                  child: SizedBox(
                    height: 6,
                    child: p.n('received') > 0 && p.n('quantity') > 0
                        ? PartBar(
                            p.n('received') / p.n('quantity'),
                            c.ok,
                            height: 6,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                listed(context, [
                  if (p.has('vendor')) ltr(p.str('name')),
                  p.has('planned')
                      ? l.stockPlanned(dayText(context, p.str('planned')))
                      : l.stockNoPlan,
                ]),
                style: context.text.bodySmall!.copyWith(
                  color:
                      p.has('planned') && p.str('planned').compareTo(today) < 0
                      ? c.fg(Tone.bad)
                      : null,
                ),
              ),
            ],
          ),
        ),
    ]);
  }
}

class _Places extends StatelessWidget {
  const _Places(this.x);

  final J x;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final stock = x.o('stock');
    final list = x.o('records').l('levels');
    if (stock.str('state') != 'ok' || list.isEmpty) {
      return Panel(
        child: Text(
          stock.str('state') != 'ok'
              ? serverText(context, stock.str('reason'))
              : l.stockWhereNone,
          style: context.text.bodyMedium,
        ),
      );
    }
    return Panel(
      child: Column(
        children: [
          for (final p in list)
            FigureRow(
              p.s('location') ?? l.stockNoPlace,
              money(p.str('quantity')),
              note: p.n('reserved') > 0
                  ? l.stockHeld(money(p.str('reserved')))
                  : null,
            ),
        ],
      ),
    );
  }
}
