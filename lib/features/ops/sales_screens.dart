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
import '../modules/record_view.dart' show groupNum;

/// رقم أو تاريخ يبقى من اليسار وسط نص عربي.
String ltr(String s) => '\u2066$s\u2069';

String _money(String raw, {bool sign = false}) =>
    ltr('${sign && !raw.startsWith('-') ? '+' : ''}${groupNum(raw)}');

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key, this.initial = const {}});

  /// مفاتيح الرابط: company · metric · period · from · to · compare · by.
  final Map<String, String> initial;

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final Map<String, String> _q = {...widget.initial};

  Future<void> _set(Map<String, String> change) async {
    setState(() => _q.addAll(change));
    await _view.currentState?.reload();
  }

  Future<void> _pick(String key, String title, List<J> options) async {
    final v = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * .7,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
            children: [
              Text(title, style: ctx.text.titleLarge),
              const SizedBox(height: Gap.m),
              for (final o in options)
                LynRow(
                  title: o.str('label'),
                  onTap: () => Navigator.pop(ctx, o.str('key')),
                ),
            ],
          ),
        ),
      ),
    );
    if (v == null || !mounted) return;
    if (key != 'period' || v != 'custom') return _set({key: v});
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (r != null) {
      await _set({
        'period': v,
        'from': _iso(r.start),
        'to': _iso(r.end),
        'span': '',
      });
    }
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
      appBar: AppBar(title: Text(l.salesTitle)),
      body: LoadView<J>(
        key: _view,
        load: () => context.hub.ops.sales(_q),
        builder: (context, d, reload) {
          final f = d.o('filters'), a = d.o('answer');
          String label(String list, String key) =>
              d
                  .l(list)
                  .where((o) => o.str('key') == f.str(key))
                  .map((o) => o.str('label'))
                  .firstOrNull ??
              '';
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
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                children: [
                  if (d.l('companies').length > 1)
                    LinkChip(
                      label('companies', 'company'),
                      icon: LynIcons.building2,
                      onTap: () =>
                          _pick('company', l.salesCompany, d.l('companies')),
                    ),
                  LinkChip(
                    f.str('period') == 'custom'
                        ? l.salesFromTo(ltr(f.str('from')), ltr(f.str('to')))
                        : label('periods', 'period'),
                    icon: LynIcons.calendarDays,
                    onTap: () => _pick('period', l.salesPeriod, d.l('periods')),
                  ),
                  LinkChip(
                    label('comparisons', 'compare'),
                    icon: LynIcons.arrowUpDown,
                    onTap: () =>
                        _pick('compare', l.salesCompare, d.l('comparisons')),
                  ),
                  LinkChip(
                    label('metrics', 'metric'),
                    icon: LynIcons.receiptText,
                    onTap: () => _pick('metric', l.salesMetric, d.l('metrics')),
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
              _FollowUp(
                d.o('followup'),
                company: f.str('company'),
                reload: reload,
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

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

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
            '$title، ${l.salesFromTo(ltr(period.str('from')), ltr(period.str('to')))}',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 6),
          _Bar(max == 0 ? 0 : a.n(key).abs() / max, color),
          const SizedBox(height: 6),
          Text(
            '${_money(a.str(key))} $currency',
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
                '${_money(a.str('delta'), sign: true)} $currency',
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

class _Bar extends StatelessWidget {
  const _Bar(this.part, this.color);

  final double part;
  final Color color;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: FractionallySizedBox(
      widthFactor: part.clamp(.005, 1),
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadiusDirectional.horizontal(
            end: Radius.circular(4),
          ),
        ),
      ),
    ),
  );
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
                          _money(g.str('delta'), sign: true),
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
                        _money(g.str('previous')),
                        _money(g.str('current')),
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

/// المتابعة: مهمة قائمة، أو اقتراح يعتمده إنسان أو يرفضه، أو مهمة يفتحها بنفسه.
class _FollowUp extends StatelessWidget {
  const _FollowUp(this.f, {required this.company, required this.reload});

  final J f;
  final String company;
  final Future<void> Function() reload;

  Future<void> _create(BuildContext context) async {
    final input = await showModalBottomSheet<Map<String, String?>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _TaskSheet(f),
    );
    if (input == null || !context.mounted) return;
    final d = f.o('draft');
    J? r;
    final ok = await lynRun(context, () async {
      r = await context.hub.ops.salesFollowUp({
        'company': company,
        'metric': d.str('metric'),
        'from': d.str('from'),
        'to': d.str('to'),
        'compare': d.str('comparison'),
        'span': d.str('span'),
        ...input,
      });
    });
    if (!context.mounted) return;
    if (ok) {
      lynToast(
        context,
        r!.b('created')
            ? context.l.salesTaskCreated
            : context.l.salesTaskExists,
      );
    }
    await reload();
  }

  Future<void> _reject(BuildContext context) async {
    final l = context.l;
    final why = await lynPrompt(
      context,
      title: l.salesReject,
      label: l.salesRejectWhy,
      action: l.salesReject,
      maxLines: 3,
    );
    if (why == null || !context.mounted) return;
    await lynRun(
      context,
      () => context.hub.ops.rejectSalesFollowUp(company, why),
      done: l.salesRejected,
    );
    await reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = f.o('task'), d = f.o('draft');
    final proposed = f.b('proposed');
    final Widget body;
    final String title;
    if (t.b('open')) {
      title = l.salesTaskOpen;
      body = LynRow(
        title: t.str('title'),
        trailing: StatusPill(t.str('status')),
        onTap: () => context.push('/r/tasks/${t.str('id')}'),
      );
    } else if (f.b('taken')) {
      title = l.salesTaskOpen;
      body = Text(l.salesTaskTaken, style: context.text.bodyMedium);
    } else if (f.has('draft')) {
      title = proposed ? l.salesProposed : l.salesOwnTask;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(d.str('title'), style: context.text.titleMedium),
          if (proposed) ...[
            const SizedBox(height: Gap.s),
            Text(
              l.salesProposedNote(ltr(d.str('from')), ltr(d.str('to'))),
              style: context.text.bodySmall,
            ),
          ],
          const SizedBox(height: Gap.l),
          FilledButton(
            onPressed: () => _create(context),
            child: Text(proposed ? l.salesReview : l.salesCreateTask),
          ),
          if (proposed)
            TextButton(
              onPressed: () => _reject(context),
              child: Text(l.salesReject),
            ),
        ],
      );
    } else {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(title),
        Panel(child: body),
      ],
    );
  }
}

class _TaskSheet extends StatefulWidget {
  const _TaskSheet(this.f);

  final J f;

  @override
  State<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<_TaskSheet> {
  late final J _d = widget.f.o('draft');
  late final _title = TextEditingController(text: _d.str('title'));
  late DateTime _due = DateTime.tryParse(_d.str('due')) ?? DateTime.now();
  String _who = '';

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Gap.l,
        0,
        Gap.l,
        MediaQuery.viewInsetsOf(context).bottom + Gap.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            maxLength: 200,
            maxLines: null,
            decoration: InputDecoration(labelText: l.salesTaskTitle),
          ),
          const SizedBox(height: Gap.s),
          DropdownButtonFormField<String>(
            initialValue: _who,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.salesTaskWho),
            items: [
              DropdownMenuItem(value: '', child: Text(l.salesTaskNobody)),
              for (final u in widget.f.l('assignees'))
                DropdownMenuItem(
                  value: u.str('id'),
                  child: Text(u.str('name')),
                ),
            ],
            onChanged: (v) => _who = v ?? '',
          ),
          const SizedBox(height: Gap.m),
          OutlinedButton.icon(
            onPressed: () async {
              final now = DateTime.now();
              final d = await showDatePicker(
                context: context,
                initialDate: _due.isBefore(now) ? now : _due,
                firstDate: now,
                lastDate: DateTime(now.year + 2),
              );
              if (d != null) setState(() => _due = d);
            },
            icon: const Icon(LynIcons.calendarDays, size: 18),
            label: Text(l.salesTaskDue(context.date(_due))),
          ),
          const SizedBox(height: Gap.m),
          Text(_d.str('body'), style: context.text.bodySmall),
          const SizedBox(height: Gap.l),
          ListenableBuilder(
            listenable: _title,
            builder: (_, _) => FilledButton(
              onPressed: _title.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(context, {
                      'title': _title.text.trim(),
                      'assignee_id': _who.isEmpty ? null : _who,
                      'due': _iso(_due),
                    }),
              child: Text(l.salesCreateTask),
            ),
          ),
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

class _SalesEvidenceScreenState extends State<SalesEvidenceScreen> {
  final List<J> _more = [];
  int _page = 1;

  Future<J> _load() async {
    final d = await context.hub.ops.salesEvidence(widget.query);
    _more.clear();
    _page = 1;
    return d;
  }

  Future<void> _next() => lynRun(context, () async {
    final d = await context.hub.ops.salesEvidence({
      ...widget.query,
      'page': '${_page + 1}',
    });
    if (!mounted) return;
    setState(() {
      _page++;
      _more.addAll(d.l('items'));
    });
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.salesDocs)),
      body: LoadView<J>(
        load: _load,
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
            for (final x in [...d.l('items'), ..._more])
              LynRow(
                title: x.str('name'),
                subtitle: [
                  ltr(x.str('day')),
                  if (x.b('refund')) l.salesRefund,
                  x.str('customer'),
                  x.str('channel'),
                  x.str('source'),
                ].where((s) => s.isNotEmpty).join('، '),
                trailing: Text(
                  '${ltr(x.str('amount'))} ${x.str('currency')}',
                  style: context.text.titleSmall,
                ),
              ),
            if (_page < d.i('pages'))
              TextButton(onPressed: _next, child: Text(l.loadMore)),
          ],
        ),
      ),
    );
  }
}
