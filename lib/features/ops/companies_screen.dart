/// الشركات جنباً إلى جنب: رقم كل شركة مقابل نظيره، وأسابيعها بمقياس واحد لكل
/// عملة. لا تُجمع شركة على أخرى، ولا تُقارن عملتان على مقياس.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/small_charts.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'company_parts.dart';

class CompaniesScreen extends StatelessWidget {
  const CompaniesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.cosTitle)),
      body: LoadView<J>(
        load: context.hub.ops.companies,
        emptyWhen: (d) => d.l('items').isEmpty && d.strings('silent').isEmpty,
        emptyMessage: l.cosEmpty,
        builder: (context, d, _) => LynList(
          children: [
            Text(
              l.cosPeriod(
                serverText(context, d.str('period')),
                serverText(context, d.str('before')),
              ),
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: Gap.m),
            AutoGrid(
              min: 300,
              children: [for (final x in d.l('items')) _Company(x)],
            ),
            if (d.i('more') > 0)
              Text(l.cosMore(d.i('more')), style: context.text.bodySmall),
            for (final s in d.l('sets'))
              _Weeks(s, d.l('weeks'), key: ObjectKey(s.m)),
            if (d.strings('silent') case final quiet when quiet.isNotEmpty) ...[
              SectionHead(l.cosSilent, count: quiet.length),
              Panel(
                child: Text(
                  listed(context, quiet),
                  style: context.text.bodyMedium,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Company extends StatelessWidget {
  const _Company(this.x);

  final J x;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          serverText(context, x.str('name')),
          style: context.text.titleMedium,
        ),
        for (final f in x.l('figures')) _Figure(x.str('id'), f),
      ],
    ),
  );
}

class _Figure extends StatelessWidget {
  const _Figure(this.company, this.f);

  final String company;
  final J f;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final cur = f.str('currency_label');
    final places = f.has('decimals') ? f.i('decimals') : null;
    final known = f.str('state') == 'ok' && f.has('current');
    final (icon, tone) = switch (f.str('direction')) {
      'up' => (LynIcons.trendingUp, Tone.ok),
      'down' => (LynIcons.trendingDown, Tone.bad),
      _ => (null, Tone.neutral),
    };
    final p = f.o('period');
    return Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            serverText(context, f.str('label')),
            style: context.text.bodySmall,
          ),
          if (!known)
            Text(
              f.has('reason')
                  ? serverText(context, f.str('reason'))
                  : l.stockUnknown,
              style: context.text.bodyMedium,
            )
          else ...[
            MoneyFigure(
              f.str('current'),
              cur,
              decimals: places,
              style: context.text.headlineSmall,
            ),
            if (f.has('delta'))
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: c.fg(tone)),
                    const SizedBox(width: Gap.xs),
                  ],
                  Expanded(
                    child: Text(
                      listed(context, [
                        '${money(f.str('delta'), sign: true)} $cur',
                        if (f.has('pct'))
                          ltr('${money(f.str('pct'), sign: true)}%'),
                      ]),
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            Text(
              f.has('previous')
                  ? l.cosWas('${money(f.str('previous'))} $cur')
                  : l.cosNoBefore,
              style: context.text.bodySmall,
            ),
          ],
          if (known && f.str('metric').startsWith('sales.'))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => context.push(
                  pathOf('/ops/sales', {
                    'company': company,
                    'metric': f.str('metric'),
                    'period': 'custom',
                    'from': p.str('from'),
                    'to': p.str('to'),
                    'compare': f.o('comparison').str('mode'),
                  }),
                ),
                child: Text(l.cosWhy),
              ),
            ),
        ],
      ),
    );
  }
}

/// شركات عملة واحدة: رسم لكل شركة بالمقياس نفسه، والأسبوع المختار واحد فيها.
class _Weeks extends StatefulWidget {
  const _Weeks(this.set, this.weeks, {super.key});

  final J set;
  final List<J> weeks;

  @override
  State<_Weeks> createState() => _WeeksState();
}

class _WeeksState extends State<_Weeks> {
  late int _at = widget.weeks.length - 1;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cur = widget.set.str('currency_label');
    final n = widget.weeks.length;
    // نص الخادم لكل أسبوع، وnull ما لا يُعرف. وصف لا يطابق الأسابيع لا يُرسم.
    final rows = [
      for (final x in widget.set.l('items'))
        if (x.m['values'] case final List v when v.length == n)
          (x.str('name'), [for (final e in v) e?.toString()]),
    ];
    if (n == 0 || rows.isEmpty) return const SizedBox.shrink();
    double of(String? v) => double.tryParse(v ?? '') ?? 0;
    String top = '0', low = '0';
    for (final (_, v) in rows) {
      for (final s in v.nonNulls) {
        if (of(s) > of(top)) top = s;
        if (of(s) < of(low)) low = s;
      }
    }
    String week(int i) => l.salesFromTo(
      dayText(context, widget.weeks[i].str('from')),
      dayText(context, widget.weeks[i].str('to')),
    );
    String amount(String? v) =>
        v == null ? l.stockUnknown : '${money(v)} $cur'.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.cosWeeks(n, cur)),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(week(_at), style: context.text.titleSmall),
              Text(
                l.cosScale(
                  '${shortMoney(l, low, of: cur)} $cur'.trim(),
                  '${shortMoney(l, top, of: cur)} $cur'.trim(),
                ),
                style: context.text.bodySmall,
              ),
              for (final (name, v) in rows)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.l),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ExcludeSemantics(
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: Gap.m,
                          children: [
                            Text(
                              serverText(context, name),
                              style: context.text.titleSmall,
                            ),
                            Text(
                              amount(v[_at]),
                              style: context.text.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Gap.xs),
                      SharedBars(
                        values: [for (final s in v) s == null ? null : of(s)],
                        low: of(low),
                        high: of(top),
                        at: _at,
                        onPick: (i) => setState(() => _at = i),
                        label: name,
                        say: (i) => '${week(i)}: ${amount(v[i])}',
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: Gap.s),
              Fold(
                label: l.cosWeeksTable,
                header: Text(l.cosWeeksTable, style: context.text.titleSmall),
                child: FigureTable(
                  [l.cosWeek, for (final (name, _) in rows) name],
                  [
                    for (var i = n - 1; i >= 0; i--)
                      [
                        week(i),
                        for (final (_, v) in rows)
                          v[i] == null ? l.stockUnknown : money(v[i]!),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
