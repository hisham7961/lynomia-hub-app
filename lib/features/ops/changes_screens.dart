/// ما تغيّر في الشركة ويستحق نظرة: كل ملاحظة بقاعدتها وأرقامها، وما خلفها، ومهمة
/// واحدة لكل مجموعة بقرار إنسان.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_envelope.dart';
import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'company_parts.dart';

Tone severityTone(String s) => switch (s) {
  'high' => Tone.bad,
  'medium' => Tone.warn,
  _ => Tone.neutral,
};

String _span(BuildContext context, J p) => context.l.salesFromTo(
  dayText(context, p.str('from')),
  dayText(context, p.str('to')),
);

class ChangesScreen extends StatefulWidget {
  const ChangesScreen({super.key, this.initial = const {}});

  final Map<String, String> initial;

  @override
  State<ChangesScreen> createState() => _ChangesScreenState();
}

class _ChangesScreenState extends State<ChangesScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks(widget.initial);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.chgTitle)),
      body: LoadView<J>(
        stands: _picks.stands,
        key: _view,
        load: () =>
            _picks.load((q) => context.hub.ops.changes(q['company'] ?? '')),
        builder: (context, d, reload) {
          final company = d.str('company');
          final limit = d.o('payment_limit');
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
              Text(
                serverText(context, d.str('says')),
                style: context.text.titleLarge,
              ),
              for (final g in d.l('groups')) ...[
                SectionHead(g.str('label')),
                for (final x in g.l('items'))
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.m),
                    child: _Look(
                      x,
                      onOpen: (c) => context.push(
                        pathOf('/ops/changes/one', {
                          'company': company,
                          'what': c.str('what'),
                          'of': c.str('of'),
                        }),
                      ),
                    ),
                  ),
                FollowUp(
                  g.o('followup'),
                  about: '$company/${g.str('key')}',
                  create: (input) => context.hub.ops.changesFollowUp({
                    'company': company,
                    'what': g.str('key'),
                    ...input,
                  }),
                  reject: (why) => context.hub.ops.rejectChangesFollowUp(
                    company,
                    g.str('key'),
                    why,
                  ),
                  reload: reload,
                  ownTitle: l.chgOwnTask,
                  proposedNote: l.chgProposed,
                  rejected: l.chgRejected,
                ),
              ],
              if (d.l('plan').isNotEmpty) ...[
                SectionHead(l.chgPlan),
                for (final p in d.l('plan'))
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.m),
                    child: ChangePanel(p),
                  ),
              ],
              if (limit.has('amount'))
                Said(
                  l.chgLimit(
                    '${money(limit.str('amount'))} '
                    '${limit.str('currency')}',
                  ),
                  small: true,
                ),
              if (d.strings('hidden').isNotEmpty)
                Said(
                  l.chgHidden(listed(context, d.strings('hidden'))),
                  small: true,
                ),
            ],
          );
        },
      ),
    );
  }
}

/// ما نُظر فيه: ملاحظاته، أو لماذا لا ملاحظة.
class _Look extends StatelessWidget {
  const _Look(this.x, {required this.onOpen});

  final J x;
  final ValueChanged<J> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final found = x.l('changes');
    if (found.isEmpty) {
      return Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              serverText(context, x.str('title')),
              style: context.text.titleSmall,
            ),
            Said(
              x.s('reason') ??
                  // «لا شيء» لما حُكم فيه وحده.
                  (x.str('state') == 'ok' && x.b('judged')
                      ? l.chgNothing
                      : l.chgNotJudged),
            ),
            Said(x.str('rule'), small: true),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in found.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : Gap.m),
            child: Panel(
              onTap: () => onOpen(c),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    serverText(context, x.str('title')),
                    style: context.text.bodySmall!.copyWith(
                      color: context.lyn.fg(severityTone(c.str('severity'))),
                    ),
                  ),
                  Text(
                    serverText(context, c.str('title')),
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: Gap.xs),
                  for (final f in c.l('facts').take(3))
                    FigureRow(
                      serverText(context, f.str('label')),
                      factText(context, f),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// ملاحظة كاملة: ما هي، وأرقامها، ومصدرها، وبابها إن كان له شاشة هنا.
class ChangePanel extends StatelessWidget {
  const ChangePanel(this.c, {super.key});

  final J c;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final open = screenPath(c.m['open']);
    final alert = c.o('alert');
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            serverText(context, c.str('title')),
            style: context.text.titleLarge,
          ),
          Said(c.str('body')),
          const SizedBox(height: Gap.s),
          for (final f in c.l('facts'))
            FigureRow(
              serverText(context, f.str('label')),
              factText(context, f),
            ),
          Said(
            [
              if (c.has('period')) _span(context, c.o('period')),
              if (c.has('against'))
                l.chgAgainst(_span(context, c.o('against'))),
            ].join('\n'),
            small: true,
          ),
          Said(c.str('source'), small: true),
          if (alert.has('since'))
            Said(
              listed(context, [
                l.chgSince(dayText(context, alert.str('since'))),
                if (alert.has('by'))
                  l.chgSeenBy(
                    alert.str('by'),
                    dayText(context, alert.str('on')),
                  ),
              ]),
              small: true,
            ),
          if (open != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => context.push(open),
                child: Text(c.s('open_label') ?? l.chgOpen),
              ),
            ),
        ],
      ),
    );
  }
}

/// ملاحظة واحدة كما تُحسب الآن، وما خلفها من بنود.
class ChangeScreen extends StatefulWidget {
  const ChangeScreen({super.key, required this.query});

  final Map<String, String> query;

  @override
  State<ChangeScreen> createState() => _ChangeScreenState();
}

class _ChangeScreenState extends State<ChangeScreen> with PagedItems {
  @override
  Map<String, String> get firstPicks => widget.query;

  /// البنود تأتي داخل `behind`، وترقيمها معها.
  @override
  Future<J> fetchPage(Map<String, String> q) async {
    final d = await context.hub.ops.change(q);
    final behind = d.o('behind');
    return J({
      ...d.m,
      'items': behind.m['items'],
      'pages': behind.m['pages'],
      'count': behind.m['count'],
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.chgOne)),
      body: LoadView<J>(
        load: loadFirst,
        builder: (context, d, _) {
          final item = d.o('item'), rows = itemsOf(d);
          return LynList(
            children: [
              if (d.has('change'))
                ChangePanel(d.o('change'))
              else
                UnknownPanel(
                  item.str('title'),
                  item.s('reason') ??
                      (item.str('state') == 'ok' ? l.chgGone : l.chgNotJudged),
                ),
              SectionHead(l.chgRule),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(serverText(context, item.str('rule'))),
                    for (final n in item.strings('notes')) Said(n, small: true),
                  ],
                ),
              ),
              if (d.has('behind')) ...[
                SectionHead(l.chgBehind, count: d.i('count')),
                Panel.rows([for (final r in rows) _Behind(r)]),
                moreButton(d),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Behind extends StatelessWidget {
  const _Behind(this.r);

  final J r;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.s),
      child: FigureRow(
        serverText(context, r.str('item')),
        '${money(r.str('amount'))} ${r.str('currency')}',
        note: listed(context, [
          ltr(r.str('order')),
          dayText(context, r.str('day')),
          '${money(r.str('quantity'))} ${r.str('unit')}'.trim(),
          r.has('price')
              ? l.chgPrice(money(r.str('price')))
              : l.chgPrice(l.stockUnknown),
        ]),
      ),
    );
  }
}
