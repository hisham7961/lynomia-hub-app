/// مبيعات الشركة: كم تغيّر الرقم، وما الذي صنع الفرق، والمستندات خلفه، والقرار
/// بمتابعته. كل رقم نص خادمي بدقته، والأشرطة وحدها هندسة.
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

export 'company_parts.dart' show ltr;

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company · metric · period · from · to · compare · by.
  final Map<String, String> initial;

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks(widget.initial);

  Future<void> _set(Map<String, String> change) async {
    _picks.set(change);
    await _view.currentState?.reload();
  }

  void _docs(J filters, [J? group]) => context.push(
    Uri(
      path: '/ops/sales/evidence',
      queryParameters: {
        for (final k in ['company', 'metric', 'from', 'to']) k: filters.str(k),
        if (group != null) ...{
          'by': filters.str('by'),
          'group': group.str('key'),
        },
      },
    ).toString(),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.salesTitle)),
      body: LoadView<J>(
        keepRefused: true,
        key: _view,
        load: () => _picks.load(context.hub.ops.sales),
        builder: (context, d, reload) {
          final f = d.o('filters'), a = d.o('answer');
          final metric = d
              .l('metrics')
              .firstWhere(
                (m) => m.str('key') == f.str('metric'),
                orElse: () => const J({}),
              );
          final by = metric.strings('by');
          return LynList(
            children: [
              if (d.has('filter_error')) NoticeBar(d.str('filter_error')),
              PeriodChips(
                d,
                onSet: _set,
                more: [
                  LinkChip(
                    labelOf(d.l('metrics'), f.str('metric')),
                    icon: LynIcons.receiptText,
                    onTap: () async {
                      final v = await pickOption(
                        context,
                        l.salesMetric,
                        d.l('metrics'),
                      );
                      if (v != null) await _set({'metric': v});
                    },
                  ),
                ],
              ),
              const SizedBox(height: Gap.m),
              _Change(a, d.str('currency_label'), onDocs: () => _docs(f)),
              if (a.str('state') == 'ok') ...[
                SectionHead(l.salesWhy),
                if (by.length > 1) ...[
                  Segmented<String>(
                    items: [
                      for (final o in d.l('dimensions'))
                        if (by.contains(o.str('key')))
                          (o.str('key'), o.str('label')),
                    ],
                    value: f.str('by'),
                    onChanged: (v) => _set({'by': v}),
                  ),
                  const SizedBox(height: Gap.m),
                ],
                _Groups(a, onDocs: (g) => _docs(f, g)),
              ],
              FollowUp(
                d.o('followup'),
                about: f.str('company'),
                create: (input) {
                  final q = d.o('followup').o('draft');
                  return context.hub.ops.salesFollowUp({
                    'company': f.str('company'),
                    'metric': q.str('metric'),
                    'from': q.str('from'),
                    'to': q.str('to'),
                    'compare': q.str('comparison'),
                    'span': q.str('span'),
                    ...input,
                  });
                },
                reject: (why) =>
                    context.hub.ops.rejectSalesFollowUp(f.str('company'), why),
                reload: reload,
                ownTitle: l.salesOwnTask,
                proposedNote: l.salesProposedNote(
                  ltr(d.o('followup').o('draft').str('from')),
                  ltr(d.o('followup').o('draft').str('to')),
                ),
                rejected: l.salesRejected,
                exists: l.salesTaskExists,
              ),
              SectionHead(l.salesSource),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.str('definition'), style: context.text.bodyMedium),
                    if (a.at('complete_through') case final at?) ...[
                      const SizedBox(height: Gap.s),
                      Text(
                        l.salesThrough(
                          '${context.date(at)} ${context.clock(at)}',
                        ),
                        style: context.text.bodySmall,
                      ),
                    ],
                    for (final n in a.strings('notes')) ...[
                      const SizedBox(height: Gap.s),
                      Text(n, style: context.text.bodySmall),
                    ],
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

/// الفرق أولاً، ثم الفترتان على مقياس واحد.
class _Change extends StatelessWidget {
  const _Change(this.a, this.currency, {required this.onDocs});

  final J a;
  final String currency;
  final VoidCallback onDocs;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final name = a.str('label');
    final max = [
      a.n('current').abs(),
      a.n('previous').abs(),
    ].reduce((x, y) => x > y ? x : y);
    Widget side(String title, J period, String key, Color color) => Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            listed(context, [
              title,
              l.salesFromTo(ltr(period.str('from')), ltr(period.str('to'))),
            ]),
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 6),
          PartBar(max == 0 ? 0 : a.n(key).abs() / max, color),
          const SizedBox(height: 6),
          Text(
            '${money(a.str(key))} $currency',
            style: context.text.titleSmall,
          ),
        ],
      ),
    );
    return Panel(
      onTap: onDocs,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(switch (a.str('direction')) {
            'up' => l.salesUp(name),
            'down' => l.salesDown(name),
            'flat' => l.salesFlat(name),
            _ => l.salesUnknown(name),
          }, style: context.text.titleMedium),
          if (a.has('delta')) ...[
            const SizedBox(height: Gap.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${money(a.str('delta'), sign: true)} $currency',
                style: context.text.displaySmall,
              ),
            ),
            Text(
              a.has('pct')
                  ? ltr('${a.str('pct')}%')
                  : a.o('pct_reason').str('text'),
              style: context.text.titleMedium!.copyWith(color: c.inkSoft),
            ),
          ] else if (a.has('reason'))
            Padding(
              padding: const EdgeInsets.only(top: Gap.s),
              child: Text(a.str('reason'), style: context.text.bodyMedium),
            ),
          if (a.has('current'))
            side(l.salesNow, a.o('period'), 'current', c.brand),
          if (a.has('previous'))
            side(l.salesBefore, a.o('comparison'), 'previous', c.ink3),
        ],
      ),
    );
  }
}

/// مساهمة كل بند في الفرق: ما نقص إلى جهة وما زاد إلى الأخرى، بمقياس واحد.
class _Groups extends StatelessWidget {
  const _Groups(this.a, {required this.onDocs});

  final J a;
  final ValueChanged<J> onDocs;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final groups = a.l('groups');
    if (groups.isEmpty) {
      return Panel(
        child: Text(
          a.o('groups_reason').s('text') ?? context.l.salesNoGroups,
          style: context.text.bodyMedium,
        ),
      );
    }
    final max = groups
        .map((g) => g.n('delta').abs())
        .reduce((x, y) => x > y ? x : y);
    return Panel(
      child: Column(
        children: [
          for (final (i, g) in groups.indexed) ...[
            if (i > 0) Divider(height: 1, color: c.line),
            InkWell(
              onTap: g.str('kind') == 'group' ? () => onDocs(g) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Gap.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            g.str('label'),
                            style: context.text.titleSmall,
                          ),
                        ),
                        const SizedBox(width: Gap.m),
                        Text(
                          money(g.str('delta'), sign: true),
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: Gap.s),
                    Row(
                      children: [
                        for (final down in [true, false])
                          Expanded(
                            child: Align(
                              alignment: down
                                  ? AlignmentDirectional.centerEnd
                                  : AlignmentDirectional.centerStart,
                              child: FractionallySizedBox(
                                widthFactor:
                                    max == 0 || (g.n('delta') < 0) != down
                                    ? 0
                                    : (g.n('delta').abs() / max).clamp(.01, 1),
                                child: Container(
                                  height: 10,
                                  color: down ? c.bad : c.brand,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: Gap.s),
                    Text(
                      context.l.salesFromTo(
                        money(g.str('previous')),
                        money(g.str('current')),
                      ),
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// المستندات خلف رقم — كل مبلغ بعملة مستنده، واسم العميل لمن يحق له وحده.
class SalesEvidenceScreen extends StatefulWidget {
  const SalesEvidenceScreen({super.key, required this.query});

  final Map<String, String> query;

  @override
  State<SalesEvidenceScreen> createState() => _SalesEvidenceScreenState();
}

class _SalesEvidenceScreenState extends State<SalesEvidenceScreen>
    with PagedItems {
  @override
  Map<String, String> get firstPicks => widget.query;

  @override
  Future<J> fetchPage(Map<String, String> q) =>
      context.hub.ops.salesEvidence(q);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.salesDocs)),
      body: LoadView<J>(
        load: loadFirst,
        emptyWhen: (d) => d.l('items').isEmpty,
        emptyMessage: l.salesDocsEmpty,
        builder: (context, d, _) => LynList(
          children: [
            Panel(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (d.has('label'))
                    Text(d.str('label'), style: context.text.titleMedium),
                  Text(
                    d.has('total')
                        ? '${ltr(d.str('total'))} ${d.str('currency_label')}'
                        : l.salesDocsNoRate,
                    style: context.text.headlineMedium,
                  ),
                  Text(l.salesDocsTotal, style: context.text.bodySmall),
                ],
              ),
            ),
            SectionHead(l.salesDocs, count: d.i('count')),
            for (final x in itemsOf(d))
              LynRow(
                title: x.str('name'),
                subtitle: listed(context, [
                  ltr(x.str('day')),
                  if (x.b('refund')) l.salesRefund,
                  x.str('customer'),
                  x.str('channel'),
                  x.str('source'),
                ]),
                trailing: Text(
                  '${ltr(x.str('amount'))} ${x.str('currency')}',
                  style: context.text.titleSmall,
                ),
              ),
            moreButton(d),
          ],
        ),
      ),
    );
  }
}
