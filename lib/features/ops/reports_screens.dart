/// مركز التقارير: الدليل بسؤال كل تقرير، والمحفوظ ومواعيده، والتشغيل برقمه
/// ورسومه وتفصيله. الأرقام أرقام الويب نفسها، والحفظ والجدولة والتنزيل هناك.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/money_charts.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'company_parts.dart';

String _runPath(String key, [Map<String, String?> q = const {}]) =>
    pathOf('/ops/reports/run/$key', q);

/// وسائط محفوظة نصوصاً. والفارغة تصل من الخادم قائمة.
Map<String, String> _params(J of, String key) => {
  for (final e in of.o(key).m.entries)
    if (e.value != null) e.key: '${e.value}',
};

Future<void> _web(BuildContext context, String url) => launchUrl(
  context.hub.env.apiRoot.resolve(url),
  mode: LaunchMode.externalApplication,
);

class ReportsCenterScreen extends StatefulWidget {
  const ReportsCenterScreen({super.key});

  @override
  State<ReportsCenterScreen> createState() => _ReportsCenterScreenState();
}

class _ReportsCenterScreenState extends State<ReportsCenterScreen> {
  final _view = GlobalKey<LoadViewState<(J, J?, String)>>();
  final _ask = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _ask.dispose();
    super.dispose();
  }

  void _search(String v) {
    setState(() => _q = v.trim());
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.repTitle)),
      body: LoadView<(J, J?, String)>(
        key: _view,
        load: () async {
          final asked = _q;
          final list = context.hub.ops.reportList(q: asked);
          final mine = context.hub.ops.savedReports();
          // فشل المحفوظ لا يحجب الدليل، ولا يُقرأ «لا محفوظ».
          final saved = await mine.then<J?>((d) => d, onError: (_) => null);
          return (await list, saved, asked);
        },
        builder: (context, both, _) {
          // القائمة تُسمى بالسؤال الذي أجابته، لا بما كُتب بعده ولم يصل رده.
          final (d, mine, q) = both;
          final all = d.l('reports');
          final saved = mine?.l('saved') ?? [];
          final received = mine?.l('received') ?? [];
          return LynList(
            children: [
              TextField(
                controller: _ask,
                textInputAction: TextInputAction.search,
                onSubmitted: _search,
                decoration: InputDecoration(
                  hintText: l.repAsk,
                  prefixIcon: const Icon(LynIcons.search),
                  suffixIcon: _q.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l.repClear,
                          icon: const Icon(LynIcons.close),
                          onPressed: () {
                            _ask.clear();
                            _search('');
                          },
                        ),
                ),
              ),
              if (q.isEmpty && mine == null) ...[
                const SizedBox(height: Gap.m),
                NoticeBar(l.repSavedFailed),
              ],
              if (q.isEmpty && saved.isNotEmpty) ...[
                SectionHead(l.repSaved, count: saved.length),
                Panel.rows([for (final s in saved) _Saved(s)]),
              ],
              if (q.isEmpty && received.isNotEmpty) ...[
                SectionHead(l.repReceived, count: received.length),
                Panel.rows([
                  for (final r in received)
                    LynRow(
                      icon: LynIcons.bell,
                      title: serverText(context, r.str('name')),
                      subtitle: listed(context, [
                        l.repFrom(r.str('from')),
                        r.str('words'),
                      ]),
                    ),
                ]),
              ],
              if (all.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.l),
                  child: Panel(
                    child: Text(
                      q.isEmpty ? l.repNone : l.repNoMatch,
                      style: context.text.bodyMedium,
                    ),
                  ),
                )
              else if (q.isNotEmpty) ...[
                SectionHead(l.repClosest, count: all.length),
                Panel.rows([for (final r in all) _Report(r)]),
              ] else ...[
                for (final g in d.l('groups'))
                  if ([
                        for (final r in all)
                          if (r.str('group') == g.str('key')) r,
                      ]
                      case final of when of.isNotEmpty) ...[
                    SectionHead(g.str('label'), count: of.length),
                    Panel.rows([for (final r in of) _Report(r)]),
                  ],
                // مجموعة لا اسم لها في الدليل لا تُسقط تقاريرها.
                if ([
                      for (final r in all)
                        if (labelOf(d.l('groups'), r.str('group')).isEmpty) r,
                    ]
                    case final of when of.isNotEmpty) ...[
                  SectionHead(l.repOther, count: of.length),
                  Panel.rows([for (final r in of) _Report(r)]),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

/// تقرير بسؤاله. وما ليس له أرقام هنا يُفتح على الويب ويقول ذلك.
class _Report extends StatelessWidget {
  const _Report(this.r);

  final J r;

  @override
  Widget build(BuildContext context) {
    final here = r.b('runs');
    return LynRow(
      title: r.str('title'),
      titleLines: 2,
      subtitle: [
        serverText(context, r.str('question')),
        if (!here) context.l.repOnWeb,
      ].join('\n'),
      subtitleLines: 4,
      trailing: here ? null : const Icon(LynIcons.externalLink, size: 18),
      onTap: here
          ? () => context.push(_runPath(r.str('key')))
          : r.has('url')
          ? () => _web(context, r.str('url'))
          : null,
    );
  }
}

class _Saved extends StatelessWidget {
  const _Saved(this.s);

  final J s;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final open = s.b('open') && s.has('report');
    final at = s.o('schedule');
    return LynRow(
      icon: LynIcons.bookmark,
      title: serverText(context, s.str('name')),
      titleLines: 2,
      subtitle: [
        if (!open)
          l.repShut
        else ...[
          s.str('title'),
          serverText(context, s.str('about')),
          if (s.has('schedule')) ...[
            at.b('active')
                ? l.repSends(serverText(context, at.str('words')))
                : l.repPaused,
            ?switch (at.s('status')) {
              null || 'sent' => null,
              'failed' => l.repLastFailed,
              'waiting' => l.repWaiting,
              'owner_lost' => l.repOwnerLost,
              final other => other,
            },
          ],
        ],
      ].where((t) => t.isNotEmpty).join('\n'),
      subtitleLines: 8,
      onTap: open
          ? () => context.push(_runPath(s.str('report'), _params(s, 'params')))
          : null,
    );
  }
}

class ReportRunScreen extends StatefulWidget {
  const ReportRunScreen({
    super.key,
    required this.report,
    this.initial = const {},
  });

  final String report;

  /// مفاتيح الرابط: company · period · from · to · compare · by · state.
  final Map<String, String> initial;

  @override
  State<ReportRunScreen> createState() => _ReportRunScreenState();
}

class _ReportRunScreenState extends State<ReportRunScreen> with PagedItems {
  final _view = GlobalKey<LoadViewState<J>>();
  late Map<String, String> _q = {...widget.initial};

  /// ما بُني عليه المعروض. واختيار رُدّ لا يعلق بما يُختار بعده.
  late Map<String, String> _shown = {...widget.initial};
  bool _failed = false;

  @override
  Future<J> fetchPage(int page) async {
    final asked = _q;
    try {
      final d = await context.hub.ops.runReport(widget.report, {
        ...asked,
        'page': '$page',
      });
      if (identical(asked, _q)) {
        _shown = asked;
        _failed = false;
      }
      return d;
    } on Object {
      if (page == 1 && identical(asked, _q)) _failed = true;
      rethrow;
    }
  }

  void _set(Map<String, String> change) {
    setState(() => _q = {..._failed ? _shown : _q, ...change});
    _failed = false;
    _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.repOne)),
      body: LoadView<J>(
        key: _view,
        load: loadFirst,
        builder: (context, d, _) {
          final r = d.o('report');
          final company = r.o('company').str('id');
          final items = itemsOf(d);
          final known = r.str('state') == 'ok' && r.has('headline');
          return LynList(
            children: [
              Text(r.str('title'), style: context.text.headlineSmall),
              const SizedBox(height: Gap.xs),
              Text(
                serverText(context, r.str('question')),
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: Gap.m),
              _Filters(d, onSet: _set),
              if (d.has('filter_error')) ...[
                const SizedBox(height: Gap.m),
                NoticeBar(l.repBadPeriod(d.str('filter_error'))),
              ],
              const SizedBox(height: Gap.m),
              known
                  ? _Figure(r, d.str('when'))
                  : UnknownPanel(r.str('title'), r.s('reason')),
              for (final c in r.l('charts'))
                _Chart(c, company: company, currency: r.str('currency_label')),
              if (known) ...[
                SectionHead(l.repDetail, count: d.i('count')),
                if (items.isEmpty)
                  Panel(child: Text(l.repEmpty, style: context.text.bodyMedium))
                else
                  _Rows(r.l('columns'), items),
                moreButton(d),
              ],
              SourcePanel([
                r.str('definition'),
                if (r.has('source')) l.repSource(r.str('source')),
                l.repSaveOnWeb,
              ], through: r.at('complete_through')),
              if (r.has('source_url')) ...[
                const SizedBox(height: Gap.m),
                _Source(r.str('source_url')),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// شاشة المصدر: التي لها نظير هنا تُفتح هنا، وغيرها على الويب.
class _Source extends StatelessWidget {
  const _Source(this.url);

  final String url;

  static String? _here(String url) {
    final u = Uri.tryParse(url);
    if (u == null) return null;
    final base = switch (u.path) {
      '/company-sales' => '/ops/sales',
      '/company-stock' => '/ops/stock',
      '/company-customers' => '/ops/customers',
      '/company-books' => '/ops/books',
      '/company-books/aging' ||
      '/company-books/receipts' ||
      '/company-books/statement/profit' ||
      '/company-books/statement/balance' ||
      '/company-books/statement/trial' ||
      '/company-books/statement/cashflow' => u.path.replaceFirst(
        '/company-books',
        '/ops/books',
      ),
      _ => null,
    };
    return base == null ? null : pathOf(base, u.queryParameters);
  }

  @override
  Widget build(BuildContext context) {
    final here = _here(url);
    return OutlinedButton.icon(
      onPressed: () => here == null ? _web(context, url) : context.push(here),
      icon: Icon(
        here == null ? LynIcons.externalLink : LynIcons.chevronLeft,
        size: 18,
      ),
      label: Text(here == null ? context.l.repOpenWeb : context.l.repOpen),
    );
  }
}

/// ما يقبله هذا التقرير وحده — مفاتيحه من رد الخادم.
class _Filters extends StatelessWidget {
  const _Filters(this.d, {required this.onSet});

  final J d;
  final ValueChanged<Map<String, String>> onSet;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final f = d.o('filters');
    final r = d.o('report');
    List<J> of(List<(String, String)> x) => [
      for (final (k, v) in x) J({'key': k, 'label': v}),
    ];
    final periods = of([
      ('month', l.repMonth),
      ('last_month', l.repLastMonth),
      ('days30', l.repDays30),
      ('quarter', l.repQuarter),
      ('year', l.repYear),
      ('custom', l.repCustom),
    ]);
    final compares = of([
      ('previous', l.repPrevious),
      ('last_year', l.repLastYear),
    ]);
    final dims = of([
      ('product', l.repByProduct),
      ('channel', l.repByChannel),
      ('customer', l.repByCustomer),
    ]);
    final states = of([
      ('needs', l.repNeeds),
      ('out', l.repOut),
      ('short', l.repShort),
      ('reorder', l.repReorder),
      ('ok', l.repEnough),
      ('idle', l.repIdle),
      ('unknown', l.repStateUnknown),
      ('all', l.repAll),
    ]);
    // ما لا يعرفه هذا الإصدار يُعرض كما وصل.
    String name(List<J> x, String key) => switch (labelOf(x, key)) {
      '' => key,
      final s => s,
    };
    Future<void> pick(String key, String title, List<J> x) async {
      final v = await pickOption(context, title, x);
      if (v == null || !context.mounted) return;
      if (key != 'period' || v != 'custom') return onSet({key: v});
      final range = await pickRange(
        context,
        from: r.o('period').str('from'),
        to: r.o('period').str('to'),
      );
      if (range != null) onSet(range);
    }

    final companies = context.hub.account.bootstrap?.companies.items ?? [];
    return Wrap(
      spacing: Gap.s,
      runSpacing: Gap.s,
      children: [
        LinkChip(
          r.o('company').str('name'),
          icon: LynIcons.building2,
          onTap: companies.length < 2
              ? null
              : () => pick('company', l.salesCompany, [
                  for (final c in companies) J({'key': c.id, 'label': c.name}),
                ]),
        ),
        if (f.has('period'))
          LinkChip(
            name(periods, f.str('period')),
            icon: LynIcons.calendarDays,
            onTap: () => pick('period', l.salesPeriod, periods),
          ),
        if (f.has('compare'))
          LinkChip(
            name(compares, f.str('compare')),
            icon: LynIcons.arrowUpDown,
            onTap: () => pick('compare', l.salesCompare, compares),
          ),
        if (f.has('by'))
          LinkChip(
            name(dims, f.str('by')),
            icon: LynIcons.layoutGrid,
            onTap: () => pick('by', l.repBy, dims),
          ),
        if (f.has('state'))
          LinkChip(
            name(states, f.str('state')),
            icon: LynIcons.boxes,
            onTap: () => pick('state', l.repState, states),
          ),
      ],
    );
  }
}

/// خانة بنوعها كما سماه الخادم. والمجهول شرطة أو كلمة، لا صفر.
String _cell(
  BuildContext context,
  String? v,
  String type, {
  bool sign = false,
}) => v == null
    ? '—'
    : switch (type) {
        'money' || 'number' => money(v, sign: sign),
        'percent' => ltr('${money(v, sign: sign)}%'),
        'count' => money(v),
        'day' => dayText(context, v),
        _ => serverText(context, v),
      };

class _Figure extends StatelessWidget {
  const _Figure(this.r, this.when);

  final J r;
  final String when;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final h = r.o('headline');
    final cur = r.str('currency_label');
    final kind = h.str('type');
    final change = !h.has('previous')
        ? (r.has('comparison_reason')
              ? l.repNoCompare(serverText(context, r.str('comparison_reason')))
              : null)
        : listed(context, [
            switch (h.str('direction')) {
              'up' => l.repUp,
              'down' => l.repDown,
              'flat' => l.repFlat,
              _ => '',
            },
            if (h.has('delta')) _cell(context, h.s('delta'), kind, sign: true),
            if (h.has('pct'))
              ltr('${money(h.str('pct'), sign: true)}%')
            else
              serverText(context, h.str('pct_reason')),
            l.repWas(_cell(context, h.s('previous'), kind)),
          ]);
    return Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(h.str('label'), style: context.text.titleMedium),
          Text(serverText(context, when), style: context.text.bodySmall),
          const SizedBox(height: Gap.xs),
          BigFigure(
            !h.has('value')
                ? l.repUnknown
                : [
                    _cell(context, h.s('value'), kind),
                    if (kind == 'money') cur,
                  ].join(' '),
          ),
          if (change != null) Text(change, style: context.text.bodyMedium),
          if (!r.b('complete')) ...[
            const SizedBox(height: Gap.m),
            NoticeBar(l.repIncomplete),
          ],
          for (final g in r.strings('gaps')) ...[
            const SizedBox(height: Gap.s),
            NoticeBar(serverText(context, g)),
          ],
          if (r.l('measures').isNotEmpty) const SizedBox(height: Gap.s),
          for (final m in r.l('measures'))
            FigureRow(
              m.str('label'),
              m.has('value')
                  ? _cell(context, m.s('value'), m.str('type'))
                  : l.repUnknown,
              note: m.has('previous')
                  ? l.repWas(_cell(context, m.s('previous'), m.str('type')))
                  : null,
            ),
          for (final n in r.strings('notes'))
            Padding(
              padding: const EdgeInsets.only(top: Gap.s),
              child: Text(
                serverText(context, n),
                style: context.text.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

/// رسم بسؤاله، وحكم الخادم بالمطابقة تحته بنصه. وما لا يُعرف نوعه لا يُرسم.
class _Chart extends StatelessWidget {
  const _Chart(this.c, {required this.company, required this.currency});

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
            ..._params(part, 'open'),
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

/// التفصيل: اسم السطر ومبلغه الأول، وبقية أعمدته بأسمائها تحته. وتحت كل سطر
/// عمود بقدره، بمقياس واحد لما عُرض.
class _Rows extends StatelessWidget {
  const _Rows(this.columns, this.items);

  final List<J> columns, items;

  static const _numeric = {'money', 'number', 'count', 'percent'};
  static const _main = ['residual', 'closing', 'amount', 'current'];

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    if (columns.isEmpty) return const SizedBox.shrink();
    final name = columns.first.str('key');
    final numbers = [
      for (final x in columns)
        if (_numeric.contains(x.str('type'))) x,
    ];
    final main = [
      for (final k in _main) ...numbers.where((x) => x.str('key') == k),
      ...numbers,
    ].firstOrNull;
    final key = main?.str('key') ?? '';
    final rest = [
      for (final x in columns.skip(1))
        if (x.str('key') != key) x,
    ];
    final plain = items.where((r) => r.str('level') == 'row');
    final max = plain
        .map((r) => r.o('cells').n(key).abs())
        .fold(0.0, (a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (main != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.s),
            child: Text(
              l.repMain(main.str('label')),
              style: context.text.bodySmall,
            ),
          ),
        Panel.rows([
          for (final r in items)
            if (r.o('cells') case final x)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: Gap.xs,
                ),
                child: r.str('level') == 'heading'
                    ? Container(
                        alignment: AlignmentDirectional.centerStart,
                        padding: const EdgeInsets.symmetric(vertical: Gap.s),
                        child: Semantics(
                          header: true,
                          child: Text(
                            x.str(name),
                            style: context.text.titleMedium,
                          ),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FigureRow(
                            serverText(context, x.str(name)),
                            main == null || !x.m.containsKey(key)
                                ? ''
                                : _cell(context, x.s(key), main.str('type')),
                            strong: r.str('level') == 'total',
                            note: [
                              for (final o in rest)
                                if (x.has(o.str('key')))
                                  '${o.str('label')}: ${_cell(context, x.s(o.str('key')), o.str('type'))}',
                            ].join(' · ').nullIfEmpty,
                          ),
                          if (max > 0 &&
                              r.str('level') == 'row' &&
                              x.n(key) != 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: ExcludeSemantics(
                                child: PartBar(
                                  x.n(key).abs() / max,
                                  c
                                      .hue(x.n(key) < 0 ? Hue.coral : Hue.azure)
                                      .mark,
                                  height: 6,
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
        ]),
      ],
    );
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
