/// الملف القانوني: ما يقترب من مواعيد، والكيانات، وملف كل كيان بحقائقه ومالكيه
/// وما لا نعرفه عنه، ومن يفتحه، وسجله.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/writing.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../ops/company_parts.dart';
import 'law_parts.dart';
import 'law_rules.dart';

/// ما الكيان وأين: الشكل والمكان والدولة.
String _what(BuildContext context, J e) => listed(context, [
  for (final k in ['form', 'place', 'country']) serverText(context, e.str(k)),
]);

Tone _statusTone(J e) => switch (e.str('status')) {
  'active' => Tone.ok,
  'draft' => Tone.warn,
  _ => Tone.neutral,
};

class LawScreen extends StatefulWidget {
  const LawScreen({super.key});

  @override
  State<LawScreen> createState() => _LawScreenState();
}

class _LawScreenState extends State<LawScreen> {
  final _view = GlobalKey<LoadViewState<J>>();

  Future<void> _open(String path) async {
    final saved = await context.push(path);
    await _view.currentState?.reload(acted: saved != null);
  }

  Future<void> _start([String? company]) async {
    final id = await context.push<String>(
      pathOf('/ops/law/new', {'company': company}),
    );
    if (!mounted) return;
    id == null || id.isEmpty
        ? await _view.currentState?.reload()
        : await _open(entityPath(id));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.lawTitle)),
      body: LoadView<J>(
        key: _view,
        load: () => context.hub.law.overview(),
        builder: (context, d, reload) {
          final near = d.l('near'), entities = d.l('entities');
          return LynList(
            children: [
              if (d.i('waiting') > 0)
                NoticeBar(l.lawWaiting(d.i('waiting')), tone: Tone.warn),
              SectionHead(l.lawNear, count: near.length),
              if (near.isEmpty)
                Panel(child: Text(l.lawNearNone))
              else
                Panel.rows([
                  for (final x in near) LawDateRow(x, onBack: reload),
                ]),
              LawChangesDoor(of: d.m),
              if (!d.b('reads'))
                Said(l.lawDatesOnly, small: true)
              else ...[
                SectionHead(l.lawEntities, count: entities.length),
                if (entities.isEmpty)
                  Panel(child: Text(l.lawEntitiesNone))
                else
                  Panel.rows([
                    for (final e in entities)
                      LynRow(
                        icon: LynIcons.building2,
                        title: serverText(context, e.str('name')),
                        titleLines: 3,
                        subtitle: [
                          _what(context, e),
                          for (final c in e.l('companies'))
                            l.lawCompanyState(
                              c.s('name') ?? l.lawCompanyHidden,
                              c.str('state_label'),
                            ),
                        ].where((s) => s.isNotEmpty).join('\n'),
                        subtitleLines: 6,
                        trailing: StatusPill(
                          e.str('status_label'),
                          tone: _statusTone(e),
                        ),
                        onTap: () => _open(entityPath(e.str('id'))),
                      ),
                  ]),
                if (d.b('may_create')) ...[
                  const SizedBox(height: Gap.m),
                  OutlinedButton.icon(
                    onPressed: _start,
                    icon: const Icon(LynIcons.plus, size: 18),
                    label: Text(l.lawStart),
                  ),
                ],
                if (d.l('without').isNotEmpty) ...[
                  SectionHead(l.lawWithout),
                  Panel.rows([
                    for (final c in d.l('without'))
                      LynRow(
                        title: serverText(context, c.str('name')),
                        titleLines: 2,
                        subtitle: c.b('may_start') ? l.lawStart : null,
                        onTap: c.b('may_start')
                            ? () => _start(c.str('id'))
                            : null,
                      ),
                  ]),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

/// اليوم الذي يُقرأ فيه الملف: اليوم، أو يوم مضى.
class _DayChip extends StatelessWidget {
  const _DayChip(this.d, {required this.onPick});

  final J d;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinkChip(
          d.b('past') ? l.lawAsWas(dayText(context, d.str('day'))) : l.lawAsNow,
          icon: LynIcons.history,
          onTap: () async {
            final day = await pickDay(context, d.str('day'));
            if (day != null) onPick(day);
          },
        ),
        if (d.b('past')) ...[
          Said(l.lawPastNote, small: true),
          TextButton(onPressed: () => onPick(''), child: Text(l.lawToNow)),
        ],
      ],
    );
  }
}

/// حقائق الملف بأقسامها، وما يبدأ بعد اليوم.
List<Widget> _facts(
  BuildContext context,
  J d, {
  required void Function(J fact)? onFact,
}) {
  final sections = <String, List<J>>{};
  for (final f in d.l('facts')) {
    (sections[f.str('section_label')] ??= []).add(f);
  }
  return [
    for (final s in sections.entries) ...[
      SectionHead(s.key),
      for (final group in s.value)
        Padding(
          padding: const EdgeInsets.only(bottom: Gap.m),
          child: Panel(
            padding: const EdgeInsets.symmetric(vertical: Gap.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.l),
                  child: Text(
                    serverText(context, group.str('label')),
                    style: context.text.bodySmall,
                  ),
                ),
                for (final f in group.l('items'))
                  FactTile(f, onTap: onFact == null ? null : () => onFact(f)),
              ],
            ),
          ),
        ),
    ],
    if (d.l('later').isNotEmpty) ...[
      SectionHead(context.l.lawLater),
      Panel.rows([
        for (final f in d.l('later'))
          FactTile(
            f,
            title: '${f.str('label')}: ${f.str('text')}',
            onTap: onFact == null ? null : () => onFact(f),
          ),
      ]),
    ],
  ];
}

class LawEntityScreen extends StatefulWidget {
  const LawEntityScreen({super.key, required this.id, this.on});

  final String id;
  final String? on;

  @override
  State<LawEntityScreen> createState() => _LawEntityScreenState();
}

class _LawEntityScreenState extends State<LawEntityScreen> with ActsOnce {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks({'on': ?widget.on});
  bool _gone = false;

  /// ما لم يعد يصله هذا الحساب لا يُقرأ ثانية: تُغلق صفحته.
  @override
  Future<void> reread() async =>
      _gone ? closePage(context) : await shown(_view.currentState);

  Future<J> _send(String what, Map<String, dynamic> body) async {
    final r = await context.hub.law.onEntity(widget.id, what, body);
    _gone = r.b('gone');
    return r;
  }

  Future<void> _open(String path) async {
    final saved = await context.push(path);
    await _view.currentState?.reload(acted: saved != null);
  }

  void _fact(Map<String, String?> q) =>
      _open(pathOf('/ops/law/entities/${widget.id}/fact', q));

  Future<void> _add(J d) async {
    final k = await pickOption(context, context.l.lawAdd, d.l('adds'));
    if (k != null && mounted) _fact({'key': k});
  }

  Future<void> _link(J d) async {
    final l = context.l;
    final id = await pickOption(context, l.lawLink, [
      for (final c in d.l('linkable'))
        J({'key': c.str('id'), 'label': c.str('name')}),
    ]);
    if (id == null || !mounted) return;
    await actWhy(
      'link$id',
      (basis) => _send('propose', {
        'company': id,
        'basis': basis.isEmpty ? null : basis,
      }),
      title: l.lawLink,
      label: l.lawLinkBasis,
      action: l.lawLinkAsk,
      required: false,
    );
  }

  Future<void> _unlink(String link, String title) => actWhy(
    link,
    (why) => _send('unlink', {'link': link, 'reason': why}),
    title: title,
    label: context.l.approvalReason,
    action: title,
  );

  Future<void> _discard(J d) => once(() async {
    final l = context.l;
    if (!await lynConfirm(
          context,
          title: l.lawDiscard,
          body: l.lawDiscardBody(d.str('name')),
          action: l.actionDelete,
          cancel: l.actionCancel,
          danger: true,
        ) ||
        !mounted) {
      return false;
    }
    return tell(() => _send('discard', const {}));
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.lawEntity)),
      body: LoadView<J>(
        key: _view,
        load: () =>
            _picks.load((q) => context.hub.law.entity(widget.id, q['on'])),
        builder: (context, d, _) => LynList(children: _body(context, d)),
      ),
    );
  }

  List<Widget> _body(BuildContext context, J d) {
    final l = context.l;
    final may = d.o('may');
    final write = may.b('write');
    final now = !d.b('past');
    final gaps = [
      for (final g in d.l('gaps'))
        if (g.str('state') != 'ok') g,
    ];
    final adds = {for (final a in d.l('adds')) a.str('key')};
    return [
      NameWithState(d.str('name'), d.str('status_label'), tone: _statusTone(d)),
      Said(_what(context, d)),
      const SizedBox(height: Gap.m),
      _DayChip(
        d,
        onPick: (v) {
          _picks.set({'on': v});
          _view.currentState?.reload();
        },
      ),
      for (final w in d.l('waiting')) ..._proposal(context, w),
      LawRulesDoor(
        widget.id,
        of: d.m,
        on: d.b('past') ? d.str('day') : '',
        key: ValueKey(d.str('day')),
      ),
      if (now) ...[
        SectionHead(l.lawNear, count: d.l('near').length),
        if (d.l('near').isEmpty)
          Panel(child: Text(l.lawNearNone))
        else
          Panel.rows([
            for (final x in d.l('near'))
              LawDateRow(
                x,
                here: widget.id,
                onBack: () => _view.currentState?.reload(),
              ),
          ]),
        if (d.strings('near_without').isNotEmpty)
          Said(
            l.lawNearWithout(
              listed(context, [
                for (final k in d.strings('near_without'))
                  switch (k) {
                    'compliance' => l.lawRegistrations,
                    'cases' => l.lawCases,
                    'letters' => l.lawLetters,
                    _ => '',
                  },
              ]),
            ),
            small: true,
          ),
      ],
      SectionHead(
        l.lawIdentity,
        action: write ? l.actionEdit : null,
        onAction: write
            ? () => _open('/ops/law/entities/${widget.id}/edit')
            : null,
      ),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final x in d.l('identity'))
              Said(
                x.str('key').endsWith('_on')
                    ? dayText(context, x.str('value'))
                    : x.str('text'),
                head: serverText(context, x.str('label')),
              ),
          ],
        ),
      ),
      if (d.l('differences').isNotEmpty) ...[
        SectionHead(l.lawDifferences),
        DifferenceList(d.l('differences')),
        Said(l.lawDifferencesNote, small: true),
      ],
      ..._owners(context, d, write),
      ..._facts(
        context,
        d,
        onFact: write ? (f) => _fact({'fact': f.str('id')}) : null,
      ),
      if (write && adds.isNotEmpty) ...[
        const SizedBox(height: Gap.m),
        OutlinedButton.icon(
          onPressed: () => _add(d),
          icon: const Icon(LynIcons.plus, size: 18),
          label: Text(l.lawAdd),
        ),
      ],
      if (gaps.isNotEmpty) ...[
        SectionHead(l.lawGaps, count: gaps.length),
        Panel.rows([
          for (final g in gaps)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.l,
                vertical: Gap.m,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NameWithState(
                    g.str('label'),
                    g.str('state_label'),
                    tone: Tone.warn,
                  ),
                  Said(g.str('why'), small: true),
                  if (write)
                    Wrap(
                      spacing: Gap.s,
                      children: [
                        if (adds.contains(g.str('key')))
                          TextButton(
                            onPressed: () => _fact({'key': g.str('key')}),
                            child: Text(l.lawWriteIt),
                          ),
                        if (g.has('none'))
                          TextButton(
                            onPressed: () => _fact({
                              'key': g.str('none'),
                              'what': g.str('key'),
                            }),
                            child: Text(l.lawHasNone),
                          ),
                      ],
                    ),
                ],
              ),
            ),
        ]),
      ],
      if (now) ..._linked(context, d, write),
      if (d.has('notes')) ...[
        SectionHead(l.lawNotes),
        Panel(child: Text(serverText(context, d.str('notes')))),
      ],
      const SizedBox(height: Gap.xl),
      Panel.rows([
        if (may.b('grant'))
          LynRow(
            icon: LynIcons.eye,
            title: l.lawAccess,
            onTap: () => _open('/ops/law/entities/${widget.id}/access'),
          ),
        LynRow(
          icon: LynIcons.history,
          title: l.lawLog,
          onTap: () => context.push('/ops/law/entities/${widget.id}/log'),
        ),
        if (may.b('discard'))
          LynRow(
            icon: LynIcons.trash2,
            tone: Tone.bad,
            title: l.lawDiscard,
            onTap: busy ? null : () => _discard(d),
          ),
      ]),
    ];
  }

  /// اقتراح ربط: ما في الملف بجانب ما في صفحة الشركة، ثم حكم من لم يكتبهما.
  List<Widget> _proposal(BuildContext context, J w) {
    final l = context.l;
    final who = w.s('company') ?? l.lawCompanyHidden;
    return [
      SectionHead(l.lawProposal(who)),
      Said(
        [
          if (w.has('by')) l.lawProposedBy(w.str('by')),
          w.str('basis'),
        ].where((s) => s.isNotEmpty).join('\n'),
      ),
      if (w.l('compared').isNotEmpty) DifferenceList(w.l('compared')),
      for (final k in w.strings('unknown'))
        if (k == 'entity' || k == 'company')
          Said(
            k == 'entity' ? l.lawUnknownEntity : l.lawUnknownCompany,
            small: true,
          ),
      if (w.has('why_not')) Said(w.str('why_not')),
      const SizedBox(height: Gap.s),
      Wrap(
        spacing: Gap.s,
        runSpacing: Gap.s,
        children: [
          // بلا بصمة ما عُرض لا يُتحقق منه.
          if (!w.has('why_not') && w.has('seen'))
            FilledButton(
              onPressed: busy
                  ? null
                  : () => act(
                      () => _send('verify', {
                        'link': w.str('link'),
                        'seen': w.str('seen'),
                      }),
                    ),
              child: Text(l.lawVerifyLink),
            ),
          if (w.b('may_refuse'))
            TextButton(
              onPressed: busy
                  ? null
                  : () => _unlink(w.str('link'), l.lawRefuseLink),
              child: Text(l.lawRefuseLink),
            ),
        ],
      ),
    ];
  }

  List<Widget> _owners(BuildContext context, J d, bool write) {
    final l = context.l;
    final o = d.o('ownership');
    if (!d.has('ownership')) {
      return d.b('private') ? const [] : [Said(l.lawPrivate, small: true)];
    }
    return [
      SectionHead(l.lawOwners),
      Said(o.str('state_label')),
      for (final c in o.l('classes'))
        Padding(
          padding: const EdgeInsets.only(top: Gap.s, bottom: Gap.s),
          child: Panel(
            padding: const EdgeInsets.symmetric(vertical: Gap.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.l),
                  child: FigureRow(
                    c.s('class') ?? l.lawShares,
                    c.has('total') ? ltr('${c.str('total')}%') : l.stockUnknown,
                    note: c.has('left')
                        ? l.lawSharesLeft(ltr('${c.str('left')}%'))
                        : null,
                    strong: true,
                  ),
                ),
                for (final h in c.l('holders')) ...[
                  FactTile(
                    h.o('fact'),
                    title: h.str('name'),
                    onTap: write
                        ? () => _fact({'fact': h.o('fact').str('id')})
                        : null,
                  ),
                  if (h.has('entity') && h.o('entity').str('id') != widget.id)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () =>
                            _open(entityPath(h.o('entity').str('id'))),
                        child: Text(l.lawOpenFile),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
    ];
  }

  /// ما حوله اليوم: شركاته، وتراخيصه، وقضاياه ومراسلاته ومحاضره.
  List<Widget> _linked(BuildContext context, J d, bool write) {
    final l = context.l;
    List<Widget> rows(String title, String module, String key) {
      final x = d.o(key);
      if (!d.has(key)) return const [];
      final items = x.l('items');
      return [
        SectionHead(title, count: x.has('open') ? x.i('open') : x.i('count')),
        if (x.has('closed') && x.i('closed') > 0)
          Said(l.lawClosed(x.i('closed')), small: true),
        if (x.i('count') > items.length && items.isNotEmpty)
          Said(l.lawSomeOf(items.length, x.i('count')), small: true),
        if (items.isEmpty)
          Panel(child: Text(l.lawNone))
        else
          Panel.rows([
            for (final i in items)
              LynRow(
                title: serverText(context, i.str('title')),
                titleLines: 3,
                subtitle: listed(context, [
                  serverText(context, i.str('about')),
                  if (i.has('on')) dayText(context, i.str('on')),
                ]),
                trailing: i.has('status') ? StatusPill(i.str('status')) : null,
                onTap: () => _open('/r/$module/${i.str('id')}'),
              ),
          ]),
      ];
    }

    final companies = d.l('companies'), regs = d.l('registrations');
    return [
      SectionHead(l.lawCompanies),
      if (companies.isEmpty && d.i('companies_hidden') == 0)
        Panel(child: Text(l.lawCompaniesNone)),
      if (companies.isNotEmpty)
        Panel.rows([
          for (final c in companies)
            LynRow(
              icon: LynIcons.building2,
              title: serverText(context, c.str('name')),
              titleLines: 2,
              onTap: () => _open('/ops/law/companies/${c.str('id')}'),
              trailing: c.has('link')
                  ? TextButton(
                      onPressed: busy
                          ? null
                          : () => _unlink(c.str('link'), l.lawUnlink),
                      child: Text(l.lawUnlink),
                    )
                  : null,
            ),
        ]),
      if (d.i('companies_hidden') > 0)
        Said(l.lawCompaniesHidden(d.i('companies_hidden')), small: true),
      if (d.l('linkable').isNotEmpty)
        TextButton(
          onPressed: busy ? null : () => _link(d),
          child: Text(l.lawLink),
        ),
      if (d.has('registrations')) ...[
        SectionHead(l.lawRegistrations, count: regs.length),
        if (regs.isEmpty)
          Panel(child: Text(l.lawNone))
        else
          Panel.rows([
            for (final r in regs)
              LynRow(
                title: serverText(context, r.str('title')),
                titleLines: 3,
                subtitle: listed(context, [
                  serverText(context, r.str('kind')),
                  serverText(context, r.str('authority')),
                  if (r.has('day')) dayText(context, r.str('day')),
                ]),
                subtitleLines: 3,
                trailing: StatusPill(
                  r.str('state_label'),
                  tone: switch (r.str('state')) {
                    'late' => Tone.bad,
                    'soon' || 'none' => Tone.warn,
                    'ok' => Tone.ok,
                    _ => Tone.neutral,
                  },
                ),
                onTap: () => _open('/r/${r.str('module')}/${r.str('id')}'),
              ),
          ]),
      ],
      ...rows(l.lawCases, 'cases', 'cases'),
      ...rows(l.lawLetters, 'letters', 'letters'),
      ...rows(l.lawActs, 'acts', 'acts'),
    ];
  }
}

/// ما في ملف الشركة نفسها: كيانها، وكيف تربح وأين تبيع وحدودها.
class LawCompanyScreen extends StatefulWidget {
  const LawCompanyScreen({super.key, required this.id});

  final String id;

  @override
  State<LawCompanyScreen> createState() => _LawCompanyScreenState();
}

class _LawCompanyScreenState extends State<LawCompanyScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  final _picks = Picks(const {});

  Future<void> _open(String path) async {
    final saved = await context.push(path);
    await _view.currentState?.reload(acted: saved != null);
  }

  void _fact(Map<String, String?> q) =>
      _open(pathOf('/ops/law/companies/${widget.id}/fact', q));

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.lawCompany)),
      body: LoadView<J>(
        key: _view,
        load: () =>
            _picks.load((q) => context.hub.law.company(widget.id, q['on'])),
        builder: (context, d, _) {
          final e = d.o('entity'), may = d.o('may');
          final waiting = d.o('waiting');
          return LynList(
            children: [
              Text(
                serverText(context, d.str('name')),
                style: context.text.headlineSmall,
              ),
              SectionHead(l.lawEntity),
              if (d.has('entity')) ...[
                Panel.rows([
                  LynRow(
                    icon: LynIcons.building2,
                    title: serverText(context, e.str('name')),
                    titleLines: 3,
                    subtitle: [
                      _what(context, e),
                      if (e.i('unknown') > 0) l.lawUnknown(e.i('unknown')),
                    ].where((s) => s.isNotEmpty).join('\n'),
                    subtitleLines: 4,
                    trailing: StatusPill(
                      e.str('status_label'),
                      tone: _statusTone(e),
                    ),
                    onTap: () => _open(entityPath(e.str('id'))),
                  ),
                ]),
                if (e.l('differences').isNotEmpty) ...[
                  SectionHead(l.lawDifferences),
                  DifferenceList(e.l('differences')),
                ],
                if (e.l('near').isNotEmpty) ...[
                  SectionHead(l.lawNear, count: e.l('near').length),
                  Panel.rows([
                    for (final x in e.l('near'))
                      LawDateRow(x, onBack: () => _view.currentState?.reload()),
                  ]),
                ],
              ] else if (d.has('waiting'))
                Panel(
                  onTap: waiting.has('entity_id')
                      ? () => _open(entityPath(waiting.str('entity_id')))
                      : null,
                  child: Text(l.lawCompanyWaiting),
                )
              else
                Panel(child: Text(l.lawCompanyNone)),
              if (may.b('start'))
                TextButton(
                  onPressed: () =>
                      _open(pathOf('/ops/law/new', {'company': widget.id})),
                  child: Text(l.lawStart),
                ),
              if (d.b('reads')) ...[
                const SizedBox(height: Gap.l),
                _DayChip(
                  d,
                  onPick: (v) {
                    _picks.set({'on': v});
                    _view.currentState?.reload();
                  },
                ),
                if (d.l('facts').isEmpty) Said(l.lawFactsNone),
                ..._facts(
                  context,
                  d,
                  onFact: may.b('write')
                      ? (f) => _fact({'fact': f.str('id')})
                      : null,
                ),
                if (may.b('write') && d.l('adds').isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () async {
                      final k = await pickOption(
                        context,
                        l.lawAdd,
                        d.l('adds'),
                      );
                      if (k != null && mounted) _fact({'key': k});
                    },
                    icon: const Icon(LynIcons.plus, size: 18),
                    label: Text(l.lawAdd),
                  ),
                TextButton(
                  onPressed: () =>
                      context.push('/ops/law/companies/${widget.id}/log'),
                  child: Text(l.lawLog),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// ما كُتب في الملف وما سُحب، بمن ومتى.
class LawLogScreen extends StatelessWidget {
  const LawLogScreen({super.key, required this.of, required this.id});

  final String of, id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.lawLog)),
      body: LoadView<J>(
        load: () => context.hub.law.log(of, id),
        emptyWhen: (d) => d.l('items').isEmpty,
        emptyMessage: l.lawLogNone,
        builder: (context, d, _) => LynList(
          children: [
            Panel.rows([
              for (final x in d.l('items'))
                LynRow(
                  title: listed(context, [
                    serverText(context, x.str('what')),
                    serverText(context, x.str('text')),
                  ]),
                  titleLines: 4,
                  subtitle: [
                    listed(context, [
                      if (x.has('on')) dayText(context, x.str('on')),
                      x.str('by'),
                      x.str('state'),
                    ]),
                    if (x.has('from') && x.has('to'))
                      l.salesFromTo(
                        dayText(context, x.str('from')),
                        dayText(context, x.str('to')),
                      )
                    else if (x.has('from'))
                      l.lawFrom(dayText(context, x.str('from')))
                    else if (x.has('to'))
                      l.lawUntil(dayText(context, x.str('to'))),
                    if (x.has('verified_by'))
                      l.lawVerifiedBy(x.str('verified_by')),
                    if (x.has('closed_by')) l.lawClosedBy(x.str('closed_by')),
                    serverText(context, x.str('note')),
                  ].where((s) => s.isNotEmpty).join('\n'),
                  subtitleLines: 8,
                ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// من يفتح الملف: من مُنح، ومن يفتحه بدوره، ومنح وسحب بعد تأكيد الهوية.
class LawAccessScreen extends StatefulWidget {
  const LawAccessScreen({super.key, required this.id});

  final String id;

  @override
  State<LawAccessScreen> createState() => _LawAccessScreenState();
}

class _LawAccessScreenState extends State<LawAccessScreen> with ActsOnce {
  final _view = GlobalKey<LoadViewState<J>>();
  bool _gone = false;

  /// من سحب وصوله هو: لا قائمة تُقرأ بعدها.
  @override
  Future<void> reread() async =>
      _gone ? closePage(context) : await shown(_view.currentState);

  Future<void> _take(J g) => actWhy(
    g.str('id'),
    (why) async {
      final r = await context.hub.law.onEntity(widget.id, 'take', {
        'grant': g.str('id'),
        'reason': why,
      });
      _gone = r.b('gone');
      return r;
    },
    title: context.l.lawTakeFrom(g.str('person')),
    label: context.l.approvalReason,
    action: context.l.lawTake,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.lawAccess)),
      body: LoadView<J>(
        key: _view,
        load: () => context.hub.law.access(widget.id),
        builder: (context, d, reload) => LynList(
          children: [
            Text(
              serverText(context, d.str('name')),
              style: context.text.headlineSmall,
            ),
            if (d.l('receivers').isNotEmpty) ...[
              const SizedBox(height: Gap.m),
              FilledButton(
                onPressed: () async {
                  await context.push('/ops/law/entities/${widget.id}/give');
                  if (mounted) await reload();
                },
                child: Text(l.lawGive),
              ),
            ],
            SectionHead(l.lawGrants, count: d.l('grants').length),
            if (d.l('grants').isEmpty) Panel(child: Text(l.lawGrantsNone)),
            for (final g in d.l('grants'))
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.m),
                child: _grant(context, g),
              ),
            SectionHead(l.lawThrough, count: d.l('through').length),
            Said(l.lawThroughNote, small: true),
            const SizedBox(height: Gap.s),
            if (d.l('through').isNotEmpty)
              Panel.rows([
                for (final p in d.l('through'))
                  LynRow(title: p.str('name'), subtitle: p.s('role')),
              ]),
          ],
        ),
      ),
    );
  }

  Widget _grant(BuildContext context, J g) {
    final l = context.l;
    final state = g.str('state'), off = g.o('withdrawn');
    final open = state == 'standing' || state == 'later';
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NameWithState(g.str('person'), switch (state) {
            'standing' => l.lawGrantOn,
            'later' => l.lawGrantLater,
            'ended' => l.lawGrantEnded,
            'withdrawn' => l.lawGrantTaken,
            _ => l.stockUnknown,
          }, tone: state == 'standing' ? Tone.ok : Tone.neutral),
          Said(
            listed(context, [
              g.str('kind_label'),
              l.lawReads,
              ...g.strings('areas'),
            ]),
          ),
          Said(g.str('purpose')),
          Said(
            g.has('until')
                ? l.salesFromTo(
                    dayText(context, g.str('from')),
                    dayText(context, g.str('until')),
                  )
                : l.lawFrom(dayText(context, g.str('from'))),
            small: true,
          ),
          if (g.has('by')) Said(l.lawGivenBy(g.str('by')), small: true),
          if (g.has('withdrawn'))
            Said(
              [
                listed(context, [
                  if (off.has('by')) l.lawTakenBy(off.str('by')),
                  if (off.has('on')) dayText(context, off.str('on')),
                ]),
                off.str('why'),
              ].where((s) => s.isNotEmpty).join('\n'),
              small: true,
            ),
          if (open)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: busy ? null : () => _take(g),
                child: Text(l.lawTake),
              ),
            ),
        ],
      ),
    );
  }
}
