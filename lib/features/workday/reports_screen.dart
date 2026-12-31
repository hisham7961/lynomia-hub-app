/// تقارير الفريق — يوم واحد في كل مرة: شريط أيام، حصيلة، ثم أوراق التقارير
/// بأصحابها. من لم يرسل يظهر باسمه لا برقم فقط (لمن يملك رؤيته خادمياً).
library;

import 'package:flutter/material.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'work_repository.dart';
import 'workday_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  DateTime _day = DateTime.now();
  String _scope = 'team';

  void _set(VoidCallback change) {
    setState(change);
    _view.currentState?.reload();
  }

  Future<void> _review(J e, String action) async {
    final l = context.l;
    String? feedback;
    if (action == 'needs_revision') {
      feedback = await lynPrompt(
        context,
        title: l.reportsRevise,
        label: l.reportsFeedback,
        action: l.reportsRevise,
        maxLines: 4,
        maxLength: 2000,
      );
      if (feedback == null) return;
    }
    if (!mounted) return;
    if (await lynRun(
      context,
      () => context.hub.work.review(e.str('id'), action, feedback),
      done: l.reportsReviewed,
    )) {
      await _view.currentState?.reload(acted: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.reportsTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.s),
            child: Column(
              children: [
                Segmented<String>(
                  items: [('team', l.reportsTeam), ('mine', l.reportsMine)],
                  value: _scope,
                  onChanged: (v) => _set(() => _scope = v),
                ),
                const SizedBox(height: Gap.s),
                DayStrip(day: _day, onPick: (d) => _set(() => _day = d)),
              ],
            ),
          ),
          Expanded(
            child: LoadView<J>(
              keepRefused: true,
              key: _view,
              load: () => context.hub.work.reports(
                date: WorkRepository.ymd(_day),
                scope: _scope,
              ),
              builder: (context, d, _) => _list(context, d),
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, J d) {
    final l = context.l;
    final s = d.o('summary');
    final missing = [
      for (final m in d.l('compliance'))
        if (m.o('compliance').b('report_required') &&
            !m.o('compliance').b('report_submitted') &&
            m.s('name') != null)
          m,
    ];
    return LynList(
      children: [
        Panel(
          child: Facts([
            Fact('${s.i('total')}', l.reportsTotal, big: true),
            Fact('${s.i('pending')}', l.reportsPendingState, big: true),
            Fact('${s.i('accepted')}', l.reportsAcceptedState, big: true),
          ]),
        ),
        if (missing.isNotEmpty) ...[
          SectionHead(l.reportsMissing(missing.length)),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            children: [
              for (final m in missing)
                LinkChip(m.str('name'), icon: LynIcons.clock, hue: Hue.amber),
            ],
          ),
        ],
        const SizedBox(height: Gap.l),
        if (d.l('entries').isEmpty) EmptyView(message: l.reportsEmpty),
        for (final e in d.l('entries'))
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.m),
            child: ReportSheet(
              e,
              author: Row(
                children: [
                  LynAvatar(e.o('author').str('name')),
                  const SizedBox(width: Gap.m),
                  Expanded(
                    child: Text(
                      e.o('author').str('name'),
                      style: context.text.titleSmall,
                    ),
                  ),
                  // الطية في زاوية الورقة — الوقت يبتعد عنها.
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 22),
                    child: Text(
                      context.ago(e.at('submitted_at')),
                      style: context.text.labelSmall,
                    ),
                  ),
                ],
              ),
              actions: [
                if (e.b('can_review'))
                  if (e.str('review_status') == 'pending_review' ||
                      e.str('review_status') == 'pending') ...[
                    FilledButton(
                      onPressed: () => _review(e, 'accept'),
                      child: Text(l.reportsAccept),
                    ),
                    OutlinedButton(
                      onPressed: () => _review(e, 'needs_revision'),
                      child: Text(l.reportsRevise),
                    ),
                  ] else
                    OutlinedButton(
                      onPressed: () => _review(e, 'reopen'),
                      child: Text(l.reportsReopen),
                    ),
              ],
            ),
          ),
      ],
    );
  }
}

/// شريط سبعة أيام ينتهي باليوم — اليوم المختار بالعظم.
class DayStrip extends StatelessWidget {
  const DayStrip({super.key, required this.day, required this.onPick});

  final DateTime day;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Row(
      children: [
        for (var i = 6; i >= 0; i--)
          Expanded(
            child: Builder(
              builder: (context) {
                final d = today.subtract(Duration(days: i));
                final on = DateUtils.isSameDay(d, day);
                final color = on ? c.onBrand : c.ink;
                return Semantics(
                  button: true,
                  selected: on,
                  label: context.day(d),
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Radii.m),
                    onTap: () => onPick(d),
                    child: Ink(
                      height: 58,
                      decoration: BoxDecoration(
                        color: on ? c.brand : null,
                        borderRadius: BorderRadius.circular(Radii.m),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            context.weekday(d),
                            maxLines: 1,
                            style: context.text.labelSmall!.copyWith(
                              color: on ? c.onBrand : c.ink3,
                            ),
                          ),
                          Text(
                            '${d.day}',
                            style: context.text.titleMedium!.copyWith(
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
