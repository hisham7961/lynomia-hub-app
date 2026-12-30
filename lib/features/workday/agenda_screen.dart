/// المواعيد — شهر بكثافته ثم يومه المختار جدولاً؛ و«ينتهي قريباً» على خط
/// ثلاث محطات: متأخر، خلال أسبوع، خلال شهر.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/faces.g.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key, this.alerts = false});

  final bool alerts;

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  late bool _alerts = widget.alerts;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.agendaTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.s),
            child: Segmented<bool>(
              items: [(false, l.agendaCalendar), (true, l.agendaAlerts)],
              value: _alerts,
              onChanged: (v) => setState(() => _alerts = v),
            ),
          ),
          Expanded(child: _alerts ? const _Alerts() : const _Month()),
        ],
      ),
    );
  }
}

class _Month extends StatefulWidget {
  const _Month();

  @override
  State<_Month> createState() => _MonthState();
}

class _MonthState extends State<_Month> {
  final _view = GlobalKey<LoadViewState<J>>();
  late DateTime _day = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_day.year, _day.month);

  void _go(int by) {
    setState(() {
      _month = DateTime(_month.year, _month.month + by);
      final now = DateUtils.dateOnly(DateTime.now());
      _day = DateUtils.isSameMonth(now, _month) ? now : _month;
    });
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return LoadView<J>(
      key: _view,
      load: () => context.hub.work.calendar(
        _month,
        DateTime(_month.year, _month.month + 1, 0),
      ),
      builder: (context, d, _) {
        final by = {for (final x in d.l('days')) x.str('date'): x.l('items')};
        String key(DateTime d) => d.toIso8601String().substring(0, 10);
        final items = by[key(_day)] ?? const <J>[];
        return LynList(
          children: [
            Panel(
              padding: const EdgeInsets.all(Gap.m),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: l.agendaPrevMonth,
                        icon: const Icon(LynIcons.chevronLeft),
                        onPressed: () => _go(-1),
                      ),
                      Expanded(
                        child: Text(
                          context.month(_month),
                          textAlign: TextAlign.center,
                          style: context.text.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: l.agendaNextMonth,
                        icon: const Icon(LynIcons.chevronRight),
                        onPressed: () => _go(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.s),
                  MonthGrid(
                    month: _month,
                    day: _day,
                    count: (d) => by[key(d)]?.length ?? 0,
                    onPick: (d) => setState(() => _day = d),
                  ),
                ],
              ),
            ),
            if (d.b('overflow'))
              Padding(
                padding: const EdgeInsets.only(top: Gap.m),
                child: NoticeBar(l.agendaOverflow),
              ),
            SectionHead(context.day(_day), count: items.length),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Gap.xl),
                child: Text(
                  l.agendaDayEmpty,
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall,
                ),
              )
            else
              Panel.rows([for (final e in items) _Entry(e)]),
          ],
        );
      },
    );
  }
}

/// شهر: كل يوم خانة، وكثافته أعمدة صغيرة تحت رقمه (حتى أربعة).
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.day,
    required this.count,
    required this.onPick,
  });

  final DateTime month, day;
  final int Function(DateTime) count;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final lead = (month.weekday % 7 - first + 7) % 7;
    final n = DateUtils.getDaysInMonth(month.year, month.month);
    final today = DateTime.now();
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  // ٢٠٢٣-٠١-٠١ أحد: يوم معلوم لاشتقاق أسماء الأسبوع من اللغة.
                  context.weekday(DateTime(2023, 1, 1 + first + i)),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: context.text.labelSmall,
                ),
              ),
          ],
        ),
        for (var r = 0; r < ((lead + n) / 7).ceil(); r++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _cell(context, c, r * 7 + i - lead + 1, n, today),
                ),
            ],
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, LynColors c, int d, int n, DateTime now) {
    if (d < 1 || d > n) return const SizedBox(height: 50);
    final date = DateTime(month.year, month.month, d);
    final on = DateUtils.isSameDay(date, day);
    final isNow = DateUtils.isSameDay(date, now);
    final k = count(date);
    return Semantics(
      button: true,
      selected: on,
      label: '${context.day(date)}، ${context.l.agendaCount(k)}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.m),
        onTap: () => onPick(date),
        child: Container(
          height: 50,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: isNow ? c.hot : (on ? c.brand : null),
            borderRadius: BorderRadius.circular(14),
            border: on && isNow ? Border.all(color: c.ink, width: 2.5) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$d',
                style: context.text.labelLarge!.copyWith(
                  color: isNow ? c.onHot : (on ? c.onBrand : c.ink),
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < math.min(k, 4); i++)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: isNow
                              ? c.onHot
                              : (on ? c.onBrand : c.hue(Hue.azure).mark),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry(this.e, {this.trailing});

  final J e;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final hue = kModuleHues[e.str('module')] ?? Hue.graphite;
    final self = e.b('self');
    return InkWell(
      onTap: self
          ? () => context.push('/custody')
          : () => context.push('/r/${e.str('module')}/${e.str('id')}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 5,
              height: 38,
              decoration: BoxDecoration(
                color: context.lyn.hue(hue).mark,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.str('name'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    [
                      e.str('field_label'),
                      e.str('module_label'),
                    ].where((s) => s.isNotEmpty).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _Alerts extends StatelessWidget {
  const _Alerts();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return LoadView<J>(
      load: context.hub.work.alerts,
      emptyWhen: (d) => d.i('total') == 0,
      emptyMessage: l.agendaAlertsEmpty,
      emptyArt: ArtKind.clear,
      builder: (context, d, _) => LynList(
        children: [
          for (final (k, title, tone) in [
            ('late', l.agendaLate, Tone.bad),
            ('week', l.agendaWeek, Tone.warn),
            ('month', l.agendaMonth, Tone.neutral),
          ])
            if (d.l(k).isNotEmpty) ...[
              SectionHead(title, count: d.l(k).length),
              Panel.rows([
                for (final e in d.l(k))
                  _Entry(
                    e,
                    trailing: StatusPill(context.days(e.i('days')), tone: tone),
                  ),
              ]),
            ],
        ],
      ),
    );
  }
}
