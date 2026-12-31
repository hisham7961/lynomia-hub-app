/// عملاؤنا ومن نخسره: من انقطع عن إيقاعه أولاً، ثم أين تأتي المبيعات، ثم
/// اشتراكات أودو. الأسماء لمن يراها على الخادم، ولغيره الأعداد وحدها.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'company_parts.dart';

/// أوامر العميل نفسه في نافذة القائمة.
void _orders(BuildContext context, String company, J window, J x) =>
    context.push(
      pathOf('/ops/sales/evidence', {
        'company': company,
        'metric': 'sales.confirmed',
        'from': window.str('from'),
        'to': window.str('to'),
        'by': 'customer',
        'group': x.str('key'),
      }),
    );

/// أيام الصمت على مقياس واحد، والعلامة فجوة العميل المعتادة.
class _Silent extends StatelessWidget {
  const _Silent(this.x, this.currency, {required this.max, this.onTap});

  final J x;
  final String currency;
  final double max;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(x.str('name'), style: context.text.titleSmall),
                      if (x.b('important'))
                        Text(
                          l.customersBig,
                          style: context.text.bodySmall!.copyWith(
                            color: c.fg(Tone.bad),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: Gap.m),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l.daysN(x.i('silent')),
                      style: context.text.titleSmall!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(l.customersSilentShort, style: context.text.bodySmall),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Gap.xs),
            ScaleBar(
              value: x.n('silent'),
              max: max,
              mark: x.n('every'),
              color: x.b('important') ? c.bad : c.warn,
            ),
            const SizedBox(height: Gap.xs),
            Text(
              listed(context, [
                l.customersEvery(l.daysN(x.i('every'))),
                l.customersLast(dayText(context, x.str('last'))),
                l.customersBought('${money(x.str('amount'))} $currency'),
              ]),
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

double _longest(Iterable<J> rows) =>
    rows.fold(1, (m, x) => x.n('silent') > m ? x.n('silent') : m);

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company.
  final Map<String, String> initial;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks(widget.initial);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.customersTitle)),
      body: LoadView<J>(
        key: _view,
        load: () => _picks.load(context.hub.ops.customers),
        builder: (context, d, reload) {
          final company = d.str('company');
          final names = d.b('names_visible');
          void list(String key) => context.push(
            pathOf('/ops/customers/list', {'company': company, 'list': key}),
          );
          return LynList(
            children: [
              CompanyChip(
                d,
                onPick: (v) {
                  _picks.set({'company': v});
                  _view.currentState?.reload();
                },
              ),
              const SizedBox(height: Gap.s),
              ..._lapsed(context, d.o('lapsed'), company, names, list),
              FollowUp(
                d.o('followup'),
                about: company,
                create: (input) => context.hub.ops.customersFollowUp({
                  'company': company,
                  ...input,
                }),
                reject: (why) =>
                    context.hub.ops.rejectCustomersFollowUp(company, why),
                reload: reload,
                ownTitle: l.customersOwnTask,
                proposedNote: l.customersProposedNote,
                rejected: l.customersRejected,
              ),
              const SizedBox(height: Gap.xl),
              _Segments(d.o('segments'), onOpen: names ? list : null),
              if (d.o('segments').str('state') == 'ok')
                for (final t in d.strings('basis'))
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.s),
                    child: Text(
                      serverText(context, t),
                      style: context.text.bodySmall,
                    ),
                  ),
              const SizedBox(height: Gap.xl),
              _Subs(
                d.o('subscriptions'),
                labels: d.l('lists'),
                onOpen: names ? list : null,
              ),
              const SizedBox(height: Gap.m),
              OutlinedButton(
                onPressed: () => context.push(
                  pathOf('/ops/sales', {
                    'company': company,
                    if (names) 'by': 'customer',
                  }),
                ),
                child: Text(names ? l.customersSales : l.salesTitle),
              ),
              SectionHead(l.figuresSource),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Gap.s,
                  children: [
                    for (final t in [
                      l.customersSourceNote,
                      if (d.o('lapsed').str('state') == 'ok') l.customersRule,
                      ...d.strings('notes'),
                      d.has('as_of')
                          ? l.figuresAsOf(dayText(context, d.str('as_of')))
                          : l.figuresNotThrough,
                    ])
                      Text(
                        serverText(context, t),
                        style: context.text.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _lapsed(
    BuildContext context,
    J a,
    String company,
    bool names,
    ValueChanged<String> list,
  ) {
    final l = context.l;
    if (a.str('state') != 'ok') {
      return [UnknownPanel(l.customersLapsedUnknown, a.s('reason'))];
    }
    final rows = a.l('rows');
    final max = _longest(rows);
    return [
      Text(l.customersLapsed(a.i('count')), style: context.text.headlineSmall),
      if (a.i('important') > 0)
        Text(
          l.customersImportant(a.i('important')),
          style: context.text.titleSmall!.copyWith(
            color: context.lyn.fg(Tone.bad),
          ),
        ),
      const SizedBox(height: Gap.m),
      if (rows.isNotEmpty) ...[
        Panel.rows([
          for (final x in rows)
            _Silent(
              x,
              a.str('currency_label'),
              max: max,
              onTap: () => _orders(context, company, a.o('window'), x),
            ),
        ]),
        const SizedBox(height: Gap.s),
        Text(l.customersBars, style: context.text.bodySmall),
        if (a.i('count') > rows.length)
          Padding(
            padding: const EdgeInsets.only(top: Gap.s),
            child: OutlinedButton(
              onPressed: () => list('lapsed'),
              child: Text(l.customersAllLapsed(a.i('count'))),
            ),
          ),
      ] else if (!names)
        Padding(
          padding: const EdgeInsets.only(bottom: Gap.s),
          child: Text(l.customersHidden, style: context.text.bodyMedium),
        ),
      const SizedBox(height: Gap.s),
      Text(
        [
          l.customersBase(a.i('regular'), a.i('irregular')),
          if (a.i('subscribed') > 0) l.customersSubscribed(a.i('subscribed')),
        ].join(' '),
        style: context.text.bodySmall,
      ),
    ];
  }
}

/// الشرائح بحصتها من المبيعات. الخالية تُسمى في سطر واحد بدل صفوف من الأصفار.
class _Segments extends StatelessWidget {
  const _Segments(this.a, {required this.onOpen});

  final J a;
  final ValueChanged<String>? onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    if (a.str('state') != 'ok') {
      return UnknownPanel(l.customersSegUnknown, a.s('reason'));
    }
    if (a.i('customers') == 0) {
      return Panel(
        child: Text(l.customersSegNone, style: context.text.bodyMedium),
      );
    }
    final cur = a.str('currency_label');
    final live = [
      for (final s in a.l('segments'))
        if (s.i('customers') > 0) s,
    ];
    final idle = [
      for (final s in a.l('segments'))
        if (s.i('customers') == 0) s.str('label'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l.customersYear(a.i('customers')),
            style: context.text.titleLarge,
          ),
        ),
        const SizedBox(height: Gap.xs),
        Text(
          [
            l.customersSegNote(
              ltr(a.o('window').str('from')),
              ltr(a.o('window').str('to')),
              '${money(a.str('total'))} $cur',
            ),
            if (a.has('unnamed'))
              l.customersUnnamed('${money(a.str('unnamed'))} $cur'),
          ].join(' '),
          style: context.text.bodySmall,
        ),
        const SizedBox(height: Gap.m),
        Panel.rows([
          for (final s in live)
            InkWell(
              onTap: onOpen == null ? null : () => onOpen!(s.str('key')),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: Gap.m,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            s.str('label'),
                            style: context.text.titleSmall,
                          ),
                        ),
                        const SizedBox(width: Gap.m),
                        Text(
                          l.customersCount(s.i('customers')),
                          style: context.text.titleSmall,
                        ),
                        if (onOpen != null) ...[
                          const SizedBox(width: Gap.xs),
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Icon(
                              LynIcons.chevronRight,
                              size: 16,
                              color: c.ink3,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      serverText(context, s.str('says')),
                      style: context.text.bodySmall,
                    ),
                    if (s.has('share')) ...[
                      const SizedBox(height: Gap.s),
                      PartBar(s.n('share') / 100, c.brand, height: 8),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      listed(context, [
                        '${money(s.str('amount'))} $cur',
                        if (s.has('share')) ltr('${s.str('share')}%'),
                      ]),
                      style: context.text.bodyMedium,
                    ),
                    Text(
                      serverText(context, s.str('condition')),
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
        ]),
        if (idle.isNotEmpty) ...[
          const SizedBox(height: Gap.s),
          Text(
            l.customersSegEmpty(serverText(context, idle.join('، '))),
            style: context.text.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// ما يقوله أودو عن اشتراكاته: المبلغ الشهري، وكم في كل حال.
class _Subs extends StatelessWidget {
  const _Subs(this.a, {required this.labels, required this.onOpen});

  final J a;
  final List<J> labels;
  final ValueChanged<String>? onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (a.str('state') != 'ok') {
      return UnknownPanel(a.str('name'), a.s('reason'));
    }
    final counts = a.o('counts');
    return Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(a.str('name'), style: context.text.titleMedium),
          const SizedBox(height: Gap.xs),
          if (a.has('monthly'))
            BigFigure(
              '${money(a.str('monthly'))} ${a.str('currency_label')}',
              style: context.text.headlineSmall,
            )
          else
            Text(
              serverText(context, a.str('monthly_reason')),
              style: context.text.bodyMedium,
            ),
          Text(l.customersSubsNote, style: context.text.bodySmall),
          const SizedBox(height: Gap.s),
          for (final k in counts.m.keys)
            if (_label(k) case final label when label.isNotEmpty)
              InkWell(
                onTap: onOpen == null || counts.i(k) == 0
                    ? null
                    : () => onOpen!('subs_$k'),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(label, style: context.text.bodyMedium),
                      ),
                      Text('${counts.i(k)}', style: context.text.titleSmall),
                      const SizedBox(width: Gap.xs),
                      SizedBox(
                        width: 16,
                        child: onOpen == null || counts.i(k) == 0
                            ? null
                            : Icon(
                                LynIcons.chevronRight,
                                size: 16,
                                color: context.lyn.ink3,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
          if (a.i('unpriced') > 0)
            Text(
              l.customersUnpriced(a.i('unpriced')),
              style: context.text.bodySmall,
            ),
          if (a.i('closed_undated') > 0)
            Text(
              l.customersUndated(a.i('closed_undated')),
              style: context.text.bodySmall,
            ),
        ],
      ),
    );
  }

  /// تسمية القائمة كما يسميها الخادم، بلا سابقة «اشتراكات أودو:» المكررة هنا.
  String _label(String key) => labelOf(labels, 'subs_$key').split(': ').last;
}

/// القائمة خلف عدد: عملاء شريحة، أو من توقف، أو اشتراكات في حال.
class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key, required this.query});

  /// company · list.
  final Map<String, String> query;

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen>
    with PagedItems {
  String? _title;

  @override
  Map<String, String> get firstPicks => widget.query;

  @override
  Future<J> fetchPage(Map<String, String> q) => context.hub.ops.customerList(q);

  Future<J> _load() async {
    final d = await loadFirst();
    if (mounted) setState(() => _title = d.s('title'));
    return d;
  }

  /// مصدر لم يكتمل: القائمة مجهولة بسببه لا فارغة.
  static bool _known(J d) => (d.s('state') ?? 'ok') == 'ok';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(_title ?? l.customersTitle)),
      body: LoadView<J>(
        load: _load,
        emptyWhen: (d) => _known(d) && d.l('items').isEmpty,
        emptyMessage: l.customersListEmpty,
        builder: (context, d, _) {
          if (!_known(d)) {
            return LynList(
              children: [UnknownPanel(l.customersListUnknown, d.s('reason'))],
            );
          }
          final items = itemsOf(d);
          final kind = d.str('kind');
          final window = d.o('window');
          final cur = d.str('currency_label');
          final max = _longest(items);
          return LynList(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      window.has('from')
                          ? l.salesFromTo(
                              ltr(window.str('from')),
                              ltr(window.str('to')),
                            )
                          : '',
                      style: context.text.bodySmall,
                    ),
                  ),
                  Text('${d.i('count')}', style: context.text.bodySmall),
                ],
              ),
              const SizedBox(height: Gap.s),
              Panel.rows([
                for (final x in items)
                  switch (kind) {
                    'lapsed' => _Silent(
                      x,
                      cur,
                      max: max,
                      onTap: () =>
                          _orders(context, d.str('company'), window, x),
                    ),
                    'subscriptions' => _sub(context, x),
                    _ => LynRow(
                      title: x.str('name'),
                      titleLines: 2,
                      subtitleLines: 5,
                      subtitle: listed(context, [
                        l.customersOrders(x.i('orders')),
                        l.customersLast(dayText(context, x.str('last'))),
                      ]),
                      trailing: Text(
                        '${money(x.str('amount'))} $cur',
                        style: context.text.titleSmall,
                      ),
                      onTap: () =>
                          _orders(context, d.str('company'), window, x),
                    ),
                  },
              ]),
              if (kind == 'lapsed') ...[
                const SizedBox(height: Gap.s),
                Text(l.customersBars, style: context.text.bodySmall),
              ],
              moreButton(d),
            ],
          );
        },
      ),
    );
  }

  Widget _sub(BuildContext context, J x) {
    final l = context.l;
    return LynRow(
      title: x.s('customer') ?? ltr(x.str('name')),
      titleLines: 2,
      subtitleLines: 5,
      subtitle: listed(context, [
        if (x.has('customer')) ltr(x.str('name')),
        if (widget.query['list'] == 'subs_started' && x.has('starts'))
          l.subsStarts(dayText(context, x.str('starts'))),
        x.has('ends')
            ? l.subsEnds(dayText(context, x.str('ends')))
            : l.subsNoEnd,
        if (x.has('next_invoice'))
          l.subsNext(dayText(context, x.str('next_invoice'))),
      ]),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            x.has('monthly')
                ? '${money(x.str('monthly'))} ${x.str('currency')}'
                : l.stockUnknown,
            style: context.text.titleSmall,
          ),
          Text(l.subsMonthly, style: context.text.bodySmall),
        ],
      ),
    );
  }
}
