/// دفاتر الشركة: هل ربحنا، وما لنا وما علينا، وكم النقد — ثم الدليل خلف كل رقم
/// حتى القيد نفسه. للقراءة وحدها.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/viz.dart';
import '../../design/widgets.dart';
import 'company_parts.dart';

/// الفترة نفسها حيث يُنتقل: المسماة باسمها، والمخصصة بيوميها.
Map<String, String> _period(J f) => {
  'company': f.str('company'),
  'period': f.str('period'),
  'compare': f.str('compare'),
  if (f.str('period') == 'custom') ...{
    'from': f.str('from'),
    'to': f.str('to'),
    'span': f.str('span'),
  },
};

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company · period · from · to · span · compare.
  final Map<String, String> initial;

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks(widget.initial);

  Future<void> _set(Map<String, String> change) async {
    _picks.set(change);
    await _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.booksTitle)),
      body: LoadView<J>(
        key: _view,
        load: () => _picks.load(context.hub.ops.books),
        builder: (context, d, _) {
          final f = d.o('filters');
          final cur = d.str('currency_label');
          void open(String path, [Map<String, String?> more = const {}]) =>
              context.push(
                pathOf('/ops/books/$path', {..._period(f), ...more}),
              );
          void lines(J o) => _pushLines(context, f, o);
          final parts = [
            for (final k in [
              'profit',
              'receivable',
              'payable',
              'cash',
              'receipts',
            ])
              if (d.o(k).str('state') != 'cash_hidden') d.o(k),
          ];
          return LynList(
            children: [
              if (d.has('filter_error')) NoticeBar(d.str('filter_error')),
              PeriodChips(d, onSet: _set),
              const SizedBox(height: Gap.m),
              _Profit(
                d.o('profit'),
                cur,
                onOpen: () => open('statement/profit'),
                onGap: lines,
              ),
              const SizedBox(height: Gap.m),
              AutoGrid(
                min: 300,
                gap: Gap.m,
                children: [
                  for (final side in ['receivable', 'payable'])
                    _Debt(
                      side,
                      d.o(side),
                      cur,
                      onOpen: ([more = const {}]) => open('aging', {
                        'side': side,
                        'day': d.o(side).str('as_of'),
                        ...more,
                      }),
                    ),
                ],
              ),
              const SizedBox(height: Gap.m),
              _Cash(d.o('cash'), cur, onOpen: lines),
              const SizedBox(height: Gap.m),
              _Collected(d.o('receipts'), cur, onTap: () => open('receipts')),
              SectionHead(l.booksStatements),
              Panel.rows([
                for (final s in d.l('statements'))
                  LynRow(
                    title: s.str('label'),
                    subtitle: s.str('about'),
                    titleLines: 2,
                    onTap: () => open('statement/${s.str('key')}'),
                  ),
              ]),
              SourcePanel([
                l.booksSourceNote,
                for (final p in parts) ...[
                  if (p.has('definition'))
                    '${p.str('label')}: ${p.str('definition')}',
                ],
                for (final n in {for (final p in parts) ...p.strings('notes')})
                  n,
              ], through: d.o('profit').at('complete_through')),
            ],
          );
        },
      ),
    );
  }
}

/// `open` من الخادم (حساب أو قسم بفترته) يفتح سطوره.
void _pushLines(BuildContext context, J filters, J o) => context.push(
  pathOf('/ops/books/lines', {
    'company': filters.str('company'),
    for (final k in ['account', 'section', 'from', 'to', 'cash']) k: o.s(k),
  }),
);

/// ما ينقص الرقم، كما قاله الخادم، وبابه إن كان له باب.
class _Gaps extends StatelessWidget {
  const _Gaps(this.gaps, {this.onOpen});

  final Iterable<J> gaps;
  final ValueChanged<J>? onOpen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final g in gaps)
        InkWell(
          onTap: onOpen != null && g.has('open')
              ? () => onOpen!(g.o('open'))
              : null,
          child: Padding(
            padding: const EdgeInsets.only(top: Gap.m),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(
                    LynIcons.triangleAlert,
                    size: 16,
                    color: context.lyn.fg(Tone.warn),
                  ),
                ),
                const SizedBox(width: Gap.s),
                Expanded(
                  child: Text(
                    serverText(context, g.str('text')),
                    style: context.text.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

/// قيد الإقفال يجعل ربح الفترة صفراً، فيُقال بجانب الرقم لا تحت اللوح.
bool _closes(J gap) => gap.str('code') == 'closing_entry';

/// رقم لا يُعرض: محجوب عن هذا الحساب، أو غير متاح، بسببه من الخادم.
class _NoFigure extends StatelessWidget {
  const _NoFigure(this.name, this.a);

  final String name;
  final J a;

  @override
  Widget build(BuildContext context) => UnknownPanel(
    a.str('state') == 'cash_hidden'
        ? context.l.booksHidden(name)
        : context.l.booksUnavailable(name),
    a.s('reason'),
  );
}

/// تغيّر رقم عن نظيره، أو سبب غياب المقارنة.
class _Delta extends StatelessWidget {
  const _Delta(this.a, this.currency, {required this.reason});

  final J a;
  final String currency;
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (!a.has('delta')) {
      final why = reason ?? a.s('pct_reason');
      return why == null
          ? const SizedBox.shrink()
          : Text(
              l.booksNoCompare(serverText(context, why)),
              style: context.text.bodySmall,
            );
    }
    return Wrap(
      spacing: Gap.s,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(
          switch (a.str('direction')) {
            'up' => LynIcons.trendingUp,
            'down' => LynIcons.trendingDown,
            _ => LynIcons.minus,
          },
          size: 18,
          color: context.lyn.inkSoft,
        ),
        Text(
          '${money(a.str('delta'), sign: true)} $currency',
          style: context.text.titleSmall,
        ),
        if (a.has('pct'))
          Text(
            ltr('${a.n('pct') > 0 ? '+' : ''}${a.str('pct')}%'),
            style: context.text.titleSmall!.copyWith(
              color: context.lyn.inkSoft,
            ),
          )
        else if (a.has('pct_reason'))
          Text(
            serverText(context, a.str('pct_reason')),
            style: context.text.bodySmall,
          ),
      ],
    );
  }
}

/// الربح أولاً، ثم كيف وصلنا إليه: الإيراد ينقصه ما ينقصه حتى يبقى الربح.
class _Profit extends StatelessWidget {
  const _Profit(
    this.p,
    this.currency, {
    required this.onOpen,
    required this.onGap,
  });

  final J p;
  final String currency;
  final VoidCallback onOpen;
  final ValueChanged<J> onGap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    if (!p.has('figures')) {
      return _NoFigure(l.booksProfit, p);
    }
    final a = p.o('figures'), was = a.o('previous');
    final loss = a.n('net') < 0;
    final income = a.n('income');
    final afterCost = income - a.n('cost_of_sales');
    final steps = [
      (l.booksIncome, 'income', 0.0, income, c.brand),
      if (a.has('cost_of_sales'))
        (
          l.booksCost,
          'cost_of_sales',
          afterCost,
          income,
          c.hue(Hue.graphite).mark,
        ),
      (
        l.booksExpenses,
        'expenses',
        a.n('net'),
        afterCost,
        c.hue(Hue.graphite).mark,
      ),
      (
        loss ? l.booksNetLoss : l.booksNet,
        'net',
        0.0,
        a.n('net'),
        loss ? c.bad : c.ok,
      ),
    ];
    final ends = [
      0.0,
      for (final s in steps) ...[s.$3, s.$4],
    ];
    final min = ends.reduce((x, y) => x < y ? x : y);
    final max = ends.reduce((x, y) => x > y ? x : y);
    final cmp = p.o('comparison');
    return Panel(
      onTap: onOpen,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loss ? l.booksLoss : l.booksProfit,
            style: context.text.titleMedium,
          ),
          const SizedBox(height: Gap.xs),
          BigFigure('${money(a.str('net'))} $currency'),
          _Gaps(p.l('gaps').where(_closes)),
          const SizedBox(height: Gap.xs),
          _Delta(a, currency, reason: p.s('comparison_reason')),
          if (a.has('delta') && cmp.has('from'))
            Text(
              l.booksAgainst(ltr(cmp.str('from')), ltr(cmp.str('to'))),
              style: context.text.bodySmall,
            ),
          const SizedBox(height: Gap.s),
          for (final (label, key, from, to, color) in steps)
            Padding(
              padding: const EdgeInsets.only(top: Gap.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(label, style: context.text.bodyMedium),
                      ),
                      const SizedBox(width: Gap.m),
                      Text(
                        money(a.str(key)),
                        style: context.text.titleSmall!.copyWith(
                          fontWeight: key == 'net' ? FontWeight.w700 : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _Step(from: from, to: to, min: min, max: max, color: color),
                  if (was.has(key))
                    Padding(
                      padding: const EdgeInsets.only(top: Gap.xs),
                      child: Text(
                        l.booksWas(money(was.str(key))),
                        style: context.text.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          if (!a.has('cost_of_sales'))
            Padding(
              padding: const EdgeInsets.only(top: Gap.m),
              child: Text(l.booksNoGross, style: context.text.bodySmall),
            ),
          _Gaps(p.l('gaps').where((g) => !_closes(g)), onOpen: onGap),
        ],
      ),
    );
  }
}

/// قطعة من الشلال: من نقطة إلى نقطة على محور واحد، والصفر عليه.
class _Step extends StatelessWidget {
  const _Step({
    required this.from,
    required this.to,
    required this.min,
    required this.max,
    required this.color,
  });

  final double from, to, min, max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final span = max - min;
    double at(double v) => span == 0 ? 0 : (v - min) / span;
    final a = at(from < to ? from : to), b = at(from < to ? to : from);
    return ExcludeSemantics(
      child: SizedBox(
        height: 12,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              if (from != to)
                PositionedDirectional(
                  start: box.maxWidth * a,
                  width: (box.maxWidth * (b - a)).clamp(2, box.maxWidth),
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              if (min < 0)
                PositionedDirectional(
                  start: (box.maxWidth - 1) * at(0),
                  width: 1,
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: context.lyn.ink3),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// لون عمر الدين: ما لم يستحق هادئ، والمتأخر يشتد كلما طال.
Color _age(LynColors c, String key) => switch (key) {
  'current' => c.hue(Hue.petrol).mark,
  'd30' => c.warn,
  'd60' => Color.lerp(c.warn, c.bad, .45)!,
  'd90' => Color.lerp(c.warn, c.bad, .75)!,
  _ => c.bad,
};

/// أعمار الدين في شريط واحد — الموجب وحده، فالدفعة غير المطابقة ليست ديناً.
class _AgeBar extends StatelessWidget {
  const _AgeBar(this.parts, {this.height = 14});

  final List<(String, double)> parts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final live = parts.where((p) => p.$2 > 0).toList();
    if (live.isEmpty) return const SizedBox.shrink();
    final sum = live.fold(0.0, (s, p) => s + p.$2);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: Row(
            spacing: 2,
            children: [
              for (final (key, v) in live)
                Expanded(
                  flex: (v / sum * 1000).round().clamp(12, 1000),
                  child: ColoredBox(
                    color: _age(context.lyn, key),
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

List<(String, double)> _ages(J summary) => [
  for (final b in summary.l('buckets')) (b.str('key'), b.n('amount')),
];

/// حال الطرف كما يقولها الخادم، وحال المستند من أيامه.
String _lateText(BuildContext context, J x) => x.has('standing')
    ? serverText(context, x.str('standing'))
    : x.i('days_late') > 0
    ? context.l.booksLate(context.l.daysN(x.i('days_late')))
    : x.n('residual') < 0
    ? context.l.booksCredit
    : context.l.booksNotDue;

/// المتأخر من الموجب وحده: دفعة طرف لم تُطابق لا تُنقص تأخر غيره.
class _Overdue extends StatelessWidget {
  const _Overdue(this.a);

  final J a;

  @override
  Widget build(BuildContext context) {
    final v = money(a.str('overdue'));
    return Text(
      a.n('unapplied') == 0
          ? context.l.booksOverdue(v)
          : context.l.booksOverdueGross(v),
      style: context.text.titleSmall!.copyWith(color: context.lyn.fg(Tone.bad)),
    );
  }
}

/// ما لنا أو ما علينا في نهاية يوم: كم، ومنذ متى، وعند من.
class _Debt extends StatelessWidget {
  const _Debt(this.side, this.a, this.currency, {required this.onOpen});

  final String side;
  final J a;
  final String currency;
  final void Function([Map<String, String?> more]) onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final title = side == 'receivable' ? l.booksReceivable : l.booksPayable;
    if (!a.has('total')) {
      return _NoFigure(title, a);
    }
    final names = a.has('top');
    return Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.text.titleMedium),
          Text(
            l.booksDayEnd(dayText(context, a.str('as_of'))),
            style: context.text.bodySmall,
          ),
          const SizedBox(height: Gap.s),
          if (a.i('documents') == 0)
            Text(
              side == 'receivable' ? l.booksNothingUs : l.booksNothingThem,
              style: context.text.bodyMedium,
            )
          else ...[
            BigFigure(
              '${money(a.str('total'))} $currency',
              style: context.text.headlineSmall,
            ),
            if (a.n('overdue') > 0) _Overdue(a),
            const SizedBox(height: Gap.m),
            _AgeBar(_ages(a)),
            const SizedBox(height: Gap.s),
            for (final b in a.l('buckets'))
              if (b.i('documents') > 0)
                InkWell(
                  onTap: () => onOpen({'bucket': b.str('key')}),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: _age(c, b.str('key')),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: Gap.s),
                        Expanded(
                          child: Text(
                            serverText(context, b.str('label')),
                            style: context.text.bodyMedium,
                          ),
                        ),
                        Text(
                          money(b.str('amount')),
                          style: context.text.titleSmall,
                        ),
                        const SizedBox(width: Gap.xs),
                        Icon(LynIcons.chevronRight, size: 16, color: c.ink3),
                      ],
                    ),
                  ),
                ),
            if (a.n('unapplied') != 0)
              Text(
                l.booksUnapplied(money(a.str('unapplied'))),
                style: context.text.bodySmall,
              ),
            if (names && a.l('top').isNotEmpty) ...[
              const SizedBox(height: Gap.s),
              const Divider(),
              for (final t in a.l('top').take(3))
                InkWell(
                  onTap: () => onOpen({'party': t.str('key')}),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Gap.s),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.str('name'),
                                style: context.text.titleSmall,
                              ),
                              Text(
                                _lateText(context, t),
                                style: context.text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: Gap.m),
                        Text(
                          money(t.str('total')),
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ] else if (!names)
              Padding(
                padding: const EdgeInsets.only(top: Gap.s),
                child: Text(l.booksNamesHidden, style: context.text.bodySmall),
              ),
            _Gaps(a.l('gaps')),
            const SizedBox(height: Gap.s),
            OutlinedButton(
              onPressed: onOpen,
              child: Text(
                names
                    ? l.booksAllParties(a.i('parties'))
                    : l.booksOpenDocs(a.i('documents')),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Cash extends StatelessWidget {
  const _Cash(this.a, this.currency, {required this.onOpen});

  final J a;
  final String currency;
  final ValueChanged<J> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (!a.has('total')) {
      return _NoFigure(l.booksCash, a);
    }
    final weeks = a.l('weeks');
    return Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.booksCash, style: context.text.titleMedium),
          Text(
            l.booksDayEnd(dayText(context, a.str('as_of'))),
            style: context.text.bodySmall,
          ),
          const SizedBox(height: Gap.s),
          BigFigure(
            '${money(a.str('total'))} $currency',
            style: context.text.headlineSmall,
          ),
          if (weeks.length > 1) ...[
            const SizedBox(height: Gap.m),
            SparkLine([for (final w in weeks) w.n('amount')], height: 64),
            const SizedBox(height: Gap.xs),
            // محور الرسم من اليسار في كل لغة، فيومه الأول تحته يساراً.
            Row(
              textDirection: TextDirection.ltr,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    dayText(context, weeks.first.str('day')),
                    style: context.text.bodySmall,
                  ),
                ),
                Text(
                  dayText(context, weeks.last.str('day')),
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ],
          const SizedBox(height: Gap.s),
          for (final x in a.l('accounts'))
            InkWell(
              onTap: x.has('open') ? () => onOpen(x.o('open')) : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        x.str('name'),
                        style: context.text.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: Gap.m),
                    Text(
                      money(x.str('amount')),
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(width: Gap.xs),
                    Icon(
                      LynIcons.chevronRight,
                      size: 16,
                      color: context.lyn.ink3,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// ما قُبض من العملاء في الفترة، مقابل نظيرتها أو سبب غيابها.
class _Collected extends StatelessWidget {
  const _Collected(this.a, this.currency, {this.onTap});

  final J a;
  final String currency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (!a.has('current')) {
      return _NoFigure(l.booksReceipts, a);
    }
    final p = a.o('period');
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.booksReceipts, style: context.text.titleMedium),
          Text(
            listed(context, [
              l.salesFromTo(ltr(p.str('from')), ltr(p.str('to'))),
              l.booksPayments(a.i('count')),
            ]),
            style: context.text.bodySmall,
          ),
          const SizedBox(height: Gap.s),
          BigFigure(
            '${money(a.str('current'))} $currency',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: Gap.xs),
          _Delta(a, currency, reason: a.s('comparison_reason')),
        ],
      ),
    );
  }
}

/// قائمة مالية كصفحة دفتر: القسم، ثم حساباته، ثم مجموعه. وكل سطر له قيود يفتحها.
class BooksStatementScreen extends StatefulWidget {
  const BooksStatementScreen({
    super.key,
    required this.kind,
    this.initial = const {},
  });

  final String kind;
  final Map<String, String> initial;

  @override
  State<BooksStatementScreen> createState() => _BooksStatementScreenState();
}

class _BooksStatementScreenState extends State<BooksStatementScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks({...widget.initial, 'kind': widget.kind});

  /// القائمة المعروضة، لا ما طُلب للتو.
  String get _kind => _picks.shown['kind']!;

  /// اسمها كما أرسله الخادم: قائمة أضافها بعد هذا الإصدار تُفتح باسمها.
  String? _label;

  Future<void> _reload() async => _view.currentState?.reload();

  /// ميزانية يوم: يُنقل آخر الفترة، ويبقى أولها ما لم يتجاوزه.
  Future<void> _pickPeriod(J f) async {
    Map<String, String>? v;
    if (_kind == 'balance') {
      final day = await pickDay(context, f.str('to'));
      if (day != null) {
        final from = f.str('from');
        v = {
          'period': 'custom',
          'from': from.compareTo(day) > 0 ? day : from,
          'to': day,
          'span': '',
        };
      }
    } else {
      v = await pickRange(context, from: f.str('from'), to: f.str('to'));
    }
    if (v == null || !mounted) return;
    _picks.set(v);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // النقد المحجوب يُستخرج من الثلاث الأخرى، فلا يفتحها الخادم معه.
    final kinds = [
      ('profit', l.booksStProfit),
      ('balance', l.booksStBalance),
      ('trial', l.booksStTrial),
      ('cashflow', l.booksStCash),
    ];
    return Scaffold(
      appBar: AppBar(
        title: BarTitle(
          kinds.where((k) => k.$1 == _kind).firstOrNull?.$2 ??
              _label ??
              l.booksStatements,
        ),
      ),
      body: LoadView<J>(
        key: _view,
        load: () => _picks.load(
          (q) => context.hub.ops.booksStatement(
            q['kind']!,
            {...q}..remove('kind'),
          ),
        ),
        onShown: (d) => setState(() => _label = d.o('statement').s('label')),
        builder: (context, d, _) {
          final s = d.o('statement'), f = d.o('filters');
          final kind = s.str('kind'); // ما وصل، لا ما طُلب للتو
          final lines = s.l('lines');
          final empty = kind == 'trial' && lines.length < 2;
          final width = _Line.widthOf(context, lines);
          return LynList(
            children: [
              FilterChips<String>(
                items: [
                  ...d.m['cash_visible'] == false ? kinds.take(1) : kinds,
                  if (!kinds.any((k) => k.$1 == kind)) (kind, s.str('label')),
                ],
                value: _kind,
                onChanged: (v) {
                  _picks.set({'kind': v});
                  _reload();
                },
              ),
              const SizedBox(height: Gap.s),
              if (d.has('filter_error')) NoticeBar(d.str('filter_error')),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: LinkChip(
                  kind == 'balance'
                      ? l.booksDayEnd(dayText(context, f.str('to')))
                      : l.salesFromTo(ltr(f.str('from')), ltr(f.str('to'))),
                  icon: LynIcons.calendarDays,
                  onTap: () => _pickPeriod(f),
                ),
              ),
              const SizedBox(height: Gap.m),
              if (s.str('state') != 'ok')
                _NoFigure(
                  kinds.where((k) => k.$1 == kind).firstOrNull?.$2 ??
                      s.str('label'),
                  s,
                )
              else if (empty)
                Panel(
                  child: Text(
                    l.booksTrialEmpty,
                    style: context.text.bodyMedium,
                  ),
                )
              else ...[
                Text(
                  [
                    l.booksIn(d.str('currency_label')),
                    if (s.o('columns').has('previous') &&
                        s.has('comparison_reason'))
                      l.booksNoCompare(
                        serverText(context, s.str('comparison_reason')),
                      )
                    else if (s.o('columns').has('previous') &&
                        s.o('comparison').has('from'))
                      l.booksAgainst(
                        ltr(s.o('comparison').str('from')),
                        ltr(s.o('comparison').str('to')),
                      ),
                  ].join('. '),
                  style: context.text.bodySmall,
                ),
                _Gaps(s.l('gaps').where(_closes)),
                const SizedBox(height: Gap.s),
                Panel(
                  padding: const EdgeInsets.symmetric(vertical: Gap.s),
                  child: Column(
                    children: [
                      for (final x in lines)
                        _Line(
                          x,
                          s.o('columns'),
                          width: width,
                          onTap: x.has('open')
                              ? () => _pushLines(context, f, x.o('open'))
                              : null,
                        ),
                    ],
                  ),
                ),
              ],
              _Gaps(
                s.l('gaps').where((g) => !_closes(g)),
                onOpen: (o) => _pushLines(context, f, o),
              ),
              SourcePanel([
                l.booksSourceNote,
                s.str('definition'),
                ...s.strings('notes'),
              ], through: s.at('complete_through')),
            ],
          );
        },
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.x, this.columns, {required this.width, this.onTap});

  final J x;

  /// عناوين الأعمدة كما أرسلها الخادم بترتيبها.
  final J columns;

  /// عرض أطول مبلغ في القائمة، فتقف الفواصل العشرية على خط واحد.
  final double width;
  final VoidCallback? onTap;

  static TextStyle _amount(BuildContext context, bool total) =>
      context.text.titleSmall!.copyWith(
        fontWeight: total ? FontWeight.w700 : FontWeight.w500,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static double widthOf(BuildContext context, List<J> lines) {
    var w = 0.0;
    for (final x in lines) {
      final a = x.o('amounts');
      final v = a.s('amount') ?? a.s('closing');
      if (v == null) continue;
      final one = lineWidth(context, money(v), _amount(context, true));
      if (one > w) w = one;
    }
    return w.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final t = context.text;
    if (x.str('level') == 'heading') {
      return Padding(
        padding: const EdgeInsets.fromLTRB(Gap.l, Gap.l, Gap.l, Gap.xs),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Semantics(
            header: true,
            child: Text(
              x.str('label'),
              style: t.labelLarge!.copyWith(color: c.inkSoft),
            ),
          ),
        ),
      );
    }
    final total = x.str('level') == 'total';
    final amounts = x.o('amounts');
    final main = columns.has('amount') ? 'amount' : 'closing';
    final rest = [
      for (final k in columns.m.keys)
        if (k != main && amounts.has(k))
          '${columns.str(k)}\u00A0${money(amounts.str(k))}',
    ];
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        margin: total ? const EdgeInsets.only(bottom: Gap.xs) : null,
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.s),
        decoration: total ? BoxDecoration(color: c.up) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    x.str('label'),
                    style: total ? t.titleSmall : t.bodyMedium,
                  ),
                ),
                const SizedBox(width: Gap.m),
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: width),
                  child: Text(
                    amounts.has(main)
                        ? money(amounts.str(main))
                        : context.l.stockUnknown,
                    textAlign: TextAlign.right,
                    style: _amount(context, total),
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: Gap.xs),
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Icon(LynIcons.chevronRight, size: 16, color: c.ink3),
                  ),
                ] else
                  const SizedBox(width: 20),
              ],
            ),
            if (x.has('note'))
              Text(serverText(context, x.str('note')), style: t.bodySmall),
            if (rest.isNotEmpty)
              Wrap(
                spacing: Gap.m,
                children: [for (final r in rest) Text(r, style: t.bodySmall)],
              ),
          ],
        ),
      ),
    );
  }
}

/// الذمم وأعمارها: من عليه، وكم، ومنذ متى — ثم المستندات نفسها.
class BooksAgingScreen extends StatefulWidget {
  const BooksAgingScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company · side · day · by · party · bucket.
  final Map<String, String> initial;

  @override
  State<BooksAgingScreen> createState() => _BooksAgingScreenState();
}

class _BooksAgingScreenState extends State<BooksAgingScreen> with PagedItems {
  final _view = GlobalKey<LoadViewState<J>>();

  @override
  Map<String, String> get firstPicks => widget.initial;

  @override
  Future<J> fetchPage(Map<String, String> q) => context.hub.ops.booksAging(q);

  void _set(Map<String, String> change) {
    picks.set(change);
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final side = picks.shown['side'] == 'payable' ? 'payable' : 'receivable';
    return Scaffold(
      appBar: AppBar(
        title: BarTitle(side == 'payable' ? l.booksPayable : l.booksReceivable),
      ),
      body: LoadView<J>(
        key: _view,
        load: loadFirst,
        // العنوان والجانب خارج القائمة، ويتبعان المعروض.
        onShown: (_) => setState(() {}),
        builder: (context, d, _) {
          final a = d.o('summary');
          final cur = d.str('currency_label');
          final bucket = picks.shown['bucket'] ?? '',
              party = picks.shown['party'] ?? '';
          final items = itemsOf(d);
          final docs = d.str('by') == 'documents';
          final top = items.fold(
            0.0,
            (m, x) => x.n('total') > m ? x.n('total') : m,
          );
          final live = [
            for (final b in a.l('buckets'))
              if (b.has('key') &&
                  (b.i('documents') > 0 || b.str('key') == bucket))
                b,
          ];
          return LynList(
            children: [
              Segmented<String>(
                items: [('receivable', l.booksUs), ('payable', l.booksThem)],
                value: side,
                onChanged: (v) =>
                    _set({'side': v, 'bucket': '', 'party': '', 'by': ''}),
              ),
              const SizedBox(height: Gap.s),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: LinkChip(
                  l.booksDayEnd(dayText(context, a.str('as_of'))),
                  icon: LynIcons.calendarDays,
                  onTap: () async {
                    final day = await pickDay(context, a.str('as_of'));
                    if (day != null) _set({'day': day});
                  },
                ),
              ),
              const SizedBox(height: Gap.m),
              if (!a.has('total'))
                _NoFigure(
                  side == 'payable' ? l.booksPayable : l.booksReceivable,
                  a,
                )
              else if (a.i('documents') == 0)
                Panel(
                  child: Text(
                    side == 'payable' ? l.booksNothingThem : l.booksNothingUs,
                    style: context.text.bodyMedium,
                  ),
                )
              else ...[
                // مجموع الشركة لا يعلو مستندات طرف واحد فيُقرأ له.
                if (party.isEmpty)
                  Panel(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BigFigure(
                          '${money(a.str('total'))} $cur',
                          style: context.text.headlineMedium,
                        ),
                        if (a.n('overdue') > 0) _Overdue(a),
                        const SizedBox(height: Gap.m),
                        _AgeBar(_ages(a), height: 16),
                        if (a.n('unapplied') != 0) ...[
                          const SizedBox(height: Gap.s),
                          Text(
                            l.booksUnapplied(money(a.str('unapplied'))),
                            style: context.text.bodySmall,
                          ),
                        ],
                        _Gaps(a.l('gaps')),
                      ],
                    ),
                  ),
                const SizedBox(height: Gap.m),
                if (party.isNotEmpty)
                  NoticeBar(
                    l.booksShown(
                      items.firstOrNull?.s('party') ?? l.booksDocuments,
                    ),
                    tone: Tone.neutral,
                    icon: LynIcons.users,
                    action: l.booksShowAll,
                    onAction: () => _set({'party': '', 'by': ''}),
                  ),
                FilterChips<String>(
                  items: [
                    ('', l.booksAll),
                    for (final b in live)
                      (
                        b.str('key'),
                        party.isEmpty
                            ? '${serverText(context, b.str('label'))} '
                                  '${money(b.str('amount'))}'
                            : serverText(context, b.str('label')),
                      ),
                  ],
                  value: bucket,
                  onChanged: (v) => _set({'bucket': v}),
                ),
                if (d.b('names_visible') &&
                    bucket.isEmpty &&
                    party.isEmpty) ...[
                  const SizedBox(height: Gap.s),
                  Segmented<String>(
                    items: [
                      ('parties', l.booksParties),
                      ('documents', l.booksDocuments),
                    ],
                    value: docs ? 'documents' : 'parties',
                    onChanged: (v) => _set({'by': v}),
                  ),
                ],
                if (!d.b('names_visible'))
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.s),
                    child: Text(
                      l.booksNamesHidden,
                      style: context.text.bodySmall,
                    ),
                  ),
                const SizedBox(height: Gap.m),
                if (items.isEmpty)
                  Panel(
                    child: Text(
                      l.booksNothingHere,
                      style: context.text.bodyMedium,
                    ),
                  )
                else
                  Panel.rows([
                    for (final x in items)
                      docs ? _doc(context, x) : _party(x, top),
                  ]),
                if (items.any((x) => x.n(docs ? 'residual' : 'total') < 0)) ...[
                  const SizedBox(height: Gap.s),
                  Text(l.booksNegative, style: context.text.bodySmall),
                ],
                moreButton(d),
              ],
              SourcePanel([
                l.booksSourceNote,
                a.str('definition'),
                ...a.strings('notes'),
              ], through: a.at('complete_through')),
            ],
          );
        },
      ),
    );
  }

  /// الشريط بطول دين الطرف قياساً إلى أكبرهم، وبلون عمره.
  Widget _party(J x, double top) => InkWell(
    onTap: () => context.push(
      pathOf('/ops/books/aging', {
        ...picks.shown,
        'by': '',
        'party': x.str('key'),
      }),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(x.str('name'), style: context.text.titleSmall),
              ),
              const SizedBox(width: Gap.m),
              Text(money(x.str('total')), style: context.text.titleSmall),
            ],
          ),
          Text(
            listed(context, [
              _lateText(context, x),
              if (x.has('documents')) context.l.booksDocsN(x.i('documents')),
            ]),
            style: context.text.bodySmall,
          ),
          if (x.n('total') > 0) ...[
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: (x.n('total') / top).clamp(.02, 1),
                child: _AgeBar([
                  for (final k in x.o('buckets').m.keys)
                    (k, x.o('buckets').n(k)),
                ], height: 8),
              ),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _doc(BuildContext context, J x) {
    final l = context.l;
    return LynRow(
      title: ltr(x.str('name')),
      subtitleLines: 5,
      subtitle: listed(context, [
        x.str('party'),
        _lateText(context, x),
        if (x.has('due_day')) l.booksDue(dayText(context, x.str('due_day'))),
      ]),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(money(x.str('residual')), style: context.text.titleSmall),
          if (x.str('amount') != x.str('residual'))
            Text(
              l.booksOf(money(x.str('amount'))),
              style: context.text.bodySmall,
            ),
        ],
      ),
    );
  }
}

/// السطور خلف رقم: مدين ناقص دائن يساويه، ثم القيود الأحدث أولاً.
class BooksLinesScreen extends StatefulWidget {
  const BooksLinesScreen({super.key, required this.query});

  final Map<String, String> query;

  @override
  State<BooksLinesScreen> createState() => _BooksLinesScreenState();
}

class _BooksLinesScreenState extends State<BooksLinesScreen> with PagedItems {
  @override
  Map<String, String> get firstPicks => widget.query;

  @override
  Future<J> fetchPage(Map<String, String> q) => context.hub.ops.booksLines(q);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final from = widget.query['from'] ?? '', to = widget.query['to'] ?? '';
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.booksLines)),
      body: LoadView<J>(
        load: loadFirst,
        builder: (context, d, _) {
          final items = itemsOf(d);
          final cur = d.str('currency_label');
          if (d.str('state') != 'ok') {
            return LynList(children: [_NoFigure(d.str('label'), d)]);
          }
          return LynList(
            children: [
              Panel(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(d.str('label'), style: context.text.titleMedium),
                    Text(
                      listed(context, [
                        from.isEmpty
                            ? l.booksFromStart(ltr(to))
                            : l.salesFromTo(ltr(from), ltr(to)),
                        if (widget.query['cash'] == '1') l.booksCashSides,
                      ]),
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: Gap.s),
                    BigFigure(
                      '${money(d.str('total'))} $cur',
                      style: context.text.headlineMedium,
                    ),
                    Text(l.booksDebitLessCredit, style: context.text.bodySmall),
                    const SizedBox(height: Gap.m),
                    FigureRow(l.booksDebit, money(d.str('debit'))),
                    FigureRow(l.booksCredit2, money(d.str('credit'))),
                  ],
                ),
              ),
              for (final n in d.strings('notes'))
                Padding(
                  padding: const EdgeInsets.only(top: Gap.s),
                  child: Text(
                    serverText(context, n),
                    style: context.text.bodySmall,
                  ),
                ),
              SectionHead(l.booksLines, count: d.i('count')),
              if (items.isEmpty)
                Panel(
                  child: Text(
                    l.booksLinesEmpty,
                    style: context.text.bodyMedium,
                  ),
                )
              else
                Panel.rows([
                  for (final x in items)
                    LynRow(
                      title: ltr(x.str('name')),
                      subtitleLines: 5,
                      subtitle: listed(context, [
                        dayText(context, x.str('day')),
                        x.str('account'),
                        x.str('party'),
                      ]),
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            money(
                              x.str(x.n('debit') != 0 ? 'debit' : 'credit'),
                            ),
                            style: context.text.titleSmall,
                          ),
                          Text(
                            x.n('debit') != 0 ? l.booksDebit : l.booksCredit2,
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                ]),
              if (!d.b('names_visible'))
                Padding(
                  padding: const EdgeInsets.only(top: Gap.s),
                  child: Text(
                    l.booksNamesHidden,
                    style: context.text.bodySmall,
                  ),
                ),
              moreButton(d),
            ],
          );
        },
      ),
    );
  }
}

/// الدفعات خلف رقم التحصيل، يوماً بيوم.
class BooksReceiptsScreen extends StatefulWidget {
  const BooksReceiptsScreen({super.key, required this.query});

  final Map<String, String> query;

  @override
  State<BooksReceiptsScreen> createState() => _BooksReceiptsScreenState();
}

class _BooksReceiptsScreenState extends State<BooksReceiptsScreen>
    with PagedItems {
  @override
  Map<String, String> get firstPicks => widget.query;

  @override
  Future<J> fetchPage(Map<String, String> q) =>
      context.hub.ops.booksReceipts(q);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.booksReceipts)),
      body: LoadView<J>(
        load: loadFirst,
        builder: (context, d, _) {
          final a = d.o('receipts');
          final cur = d.str('currency_label');
          final days = <String, List<J>>{};
          for (final x in itemsOf(d)) {
            (days[x.str('day')] ??= []).add(x);
          }
          return LynList(
            children: [
              if (d.has('filter_error')) NoticeBar(d.str('filter_error')),
              _Collected(a, cur),
              for (final n in a.strings('notes'))
                Padding(
                  padding: const EdgeInsets.only(top: Gap.s),
                  child: Text(
                    serverText(context, n),
                    style: context.text.bodySmall,
                  ),
                ),
              if (a.has('current') && days.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.m),
                  child: Panel(
                    child: Text(
                      l.booksReceiptsEmpty,
                      style: context.text.bodyMedium,
                    ),
                  ),
                ),
              for (final MapEntry(key: day, value: list) in days.entries) ...[
                SectionHead(dayText(context, day)),
                Panel.rows([
                  for (final x in list)
                    LynRow(
                      title: x.s('party') ?? ltr(x.str('name')),
                      titleLines: 2,
                      subtitleLines: 5,
                      subtitle: listed(context, [
                        if (x.has('party')) ltr(x.str('name')),
                        x.str('journal'),
                        if (x.b('unclassified')) l.booksUnclear,
                      ]),
                      trailing: Text(
                        '${money(x.str('amount'))} '
                        '${x.str('currency') == a.str('currency') ? cur : x.str('currency')}',
                        style: context.text.titleSmall,
                      ),
                    ),
                ]),
              ],
              if (!d.b('names_visible') && days.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.s),
                  child: Text(
                    l.booksNamesHidden,
                    style: context.text.bodySmall,
                  ),
                ),
              moreButton(d),
              SourcePanel([
                a.str('definition'),
              ], through: a.at('complete_through')),
            ],
          );
        },
      ),
    );
  }
}
