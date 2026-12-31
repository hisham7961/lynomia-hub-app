/// رسوم المال كما يصفها الخادم (`charts` في `ops/reports/run/{key}`): النهر
/// والسقوط والجسر والجانبان. تُعرض في مركز التقارير وتحت القائمة نفسها.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/money_charts.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'company_parts.dart';

/// رسوم قائمة من قوائم الدفاتر، من تقريرها نفسه. [d] رد القائمة المعروضة.
///
/// تُقرأ مع كل رد جديد من أولها (مفتاحها الرد)، فلا رسم لفترة غير التي فوقه. ومن
/// لا يُفتح له التقرير، أو خادم لا يعرفه، لا يُقال له شيء.
class StatementCharts extends StatefulWidget {
  StatementCharts(this.d, this.query) : super(key: ObjectKey(d.m));

  final J d;
  final Map<String, String> query;

  static const kinds = {'profit', 'balance', 'cashflow'};

  @override
  State<StatementCharts> createState() => _StatementChartsState();
}

class _StatementChartsState extends State<StatementCharts> {
  J? _r;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = widget.d.o('statement');
    try {
      final got = await context.hub.ops.runReport(s.str('kind'), widget.query);
      if (!mounted) return;
      final r = got.o('report');
      setState(() => _r = _same(s, r) ? r : null);
    } on ApiException catch (e) {
      if (mounted && !isWithdrawn(e)) setState(() => _error = e);
    } on NetworkException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// الشركة والأيام نفسها: تقرير لم يفهم السؤال يجيب عن شهر غيره.
  bool _same(J s, J r) {
    final p = s.o('period');
    final of = r.has('as_of')
        ? r.str('as_of') == p.str('to')
        : r.o('period').str('from') == p.str('from') &&
              r.o('period').str('to') == p.str('to');
    return of && r.o('company').str('id') == widget.query['company'];
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final e?) {
      return Padding(
        padding: const EdgeInsets.only(top: Gap.m),
        child: NoticeBar(
          context.l.booksChartsFailed(describeError(context, e)),
          action: context.l.actionRetry,
          onAction: () {
            setState(() => _error = null);
            _load();
          },
        ),
      );
    }
    final r = _r;
    if (r == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in r.l('charts'))
          ServerChart(
            c,
            company: r.o('company').str('id'),
            currency: r.str('currency_label'),
          ),
      ],
    );
  }
}

/// رسم بسؤاله، وحكم الخادم بالمطابقة تحته بنصه. وما لا يُعرف نوعه لا يُرسم.
class ServerChart extends StatelessWidget {
  const ServerChart(
    this.c, {
    super.key,
    required this.company,
    required this.currency,
  });

  final J c;
  final String company, currency;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final kind = c.str('type');
    if (kind != 'river' && kind != 'walk') return const SizedBox.shrink();
    final v = c.o('verdict');
    final ok = v.b('agrees');
    final tone = ok ? Tone.ok : Tone.bad;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(c.str('question')),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              kind == 'river'
                  ? _river(context)
                  : _Walk(c.l('steps'), open: (s) => _lines(context, s)),
              const SizedBox(height: Gap.m),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    ok ? LynIcons.circleCheck : LynIcons.circleAlert,
                    size: 18,
                    color: context.lyn.fg(tone),
                  ),
                  const SizedBox(width: Gap.s),
                  Expanded(
                    child: Text(
                      [
                        serverText(context, v.str('text')),
                        c.has('total')
                            ? l.repTotal('${money(c.str('total'))} $currency')
                            : l.repIn(currency),
                      ].join(' '),
                      style: context.text.bodySmall!.copyWith(
                        color: context.lyn.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// السطور خلف جزء، بوسائطها من الخادم.
  VoidCallback? _lines(BuildContext context, J part) => part.has('open')
      ? () => context.push(
          pathOf('/ops/books/lines', {
            'company': company,
            ...paramsOf(part, 'open'),
          }),
        )
      : null;

  Widget _river(BuildContext context) {
    final l = context.l;
    String amount(J x) => x.has('value') ? money(x.str('value')) : l.repUnknown;
    List<RiverPart> parts(String k) => [
      for (final x in c.l(k))
        RiverPart(
          x.str('label'),
          amount(x),
          x.str('kind'),
          x.has('value') ? x.n('value') : null,
        ),
    ];
    Widget side(String title, String k) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.text.titleSmall),
        for (final x in c.l(k))
          _Openable(
            onTap: _lines(context, x),
            child: FigureRow(x.str('label'), amount(x)),
          ),
        const SizedBox(height: Gap.s),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MoneyRiver(parts('sources'), parts('branches'), say: c.str('question')),
        const SizedBox(height: Gap.s),
        Fold(
          label: l.repParts,
          header: Text(l.repParts, style: context.text.titleSmall),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              side(l.repCameFrom, 'sources'),
              side(l.repWentTo, 'branches'),
            ],
          ),
        ),
      ],
    );
  }
}

class _Openable extends StatelessWidget {
  const _Openable({required this.onTap, required this.child, this.below});

  final VoidCallback? onTap;
  final Widget child;

  /// العمود بعرض الصف كله: السهم لا يضيّقه، فالمقياس واحد.
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: child),
            if (onTap != null) ...[
              const SizedBox(width: Gap.xs),
              Icon(LynIcons.chevronLeft, size: 16, color: context.lyn.inkSoft),
            ],
          ],
        ),
        ?below,
      ],
    );
    return onTap == null ? body : InkWell(onTap: onTap, child: body);
  }
}

/// خطوات من رقم إلى رقم: الاسم والمبلغ، والعمود تحتهما بمقياس واحد.
class _Walk extends StatelessWidget {
  const _Walk(this.steps, {required this.open});

  final List<J> steps;
  final VoidCallback? Function(J step) open;

  @override
  Widget build(BuildContext context) {
    final at = [
      for (final s in steps)
        for (final k in ['from', 'to'])
          if (s.has(k)) s.n(k),
    ];
    final min = at.fold(0.0, (a, b) => a < b ? a : b);
    final max = at.fold(0.0, (a, b) => a > b ? a : b);
    double? end;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in steps)
          () {
            final was = end;
            if (s.has('to')) end = s.n('to');
            final total = s.str('kind') == 'total';
            return _Openable(
              onTap: open(s),
              below: WalkBar(
                kind: s.str('kind'),
                from: s.has('from') ? s.n('from') : null,
                to: s.has('to') ? s.n('to') : null,
                min: min,
                max: max,
                tie: total ? null : was,
              ),
              child: FigureRow(
                s.str('label'),
                s.has('value')
                    ? money(s.str('value'), sign: !total)
                    : context.l.repUnknown,
                note: s.has('note') ? serverText(context, s.str('note')) : null,
                strong: total,
              ),
            );
          }(),
      ],
    );
  }
}
