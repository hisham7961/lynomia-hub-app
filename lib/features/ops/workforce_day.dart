part of 'workforce_screens.dart';

/// اليوم ونهايته: ما بيدهم وما ينتظر وما انتهى إليه يوم، والبحث فيهم. الأعداد
/// والقوائم من الخادم كما هي، وما لا يعرفه هذا الحساب يُقال سببه ولا يُكتب صفراً.
class WorkforceDayScreen extends StatefulWidget {
  const WorkforceDayScreen({super.key, this.day = ''});

  final String day;

  @override
  State<WorkforceDayScreen> createState() => _WorkforceDayScreenState();
}

class _WorkforceDayScreenState extends State<WorkforceDayScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks({if (widget.day.isNotEmpty) 'day': widget.day});
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _set(Map<String, String> change) {
    _picks.set(change);
    _view.currentState?.reload();
  }

  Future<void> _open(String path) async {
    await context.push(path);
    await _view.currentState?.reload();
  }

  Widget _rows(List<J> rows) => Panel.rows([
    for (final r in rows)
      LynRow(
        glyph: kRobot,
        tone: _runTone(r.str('state')),
        title: serverText(context, r.s('title') ?? context.l.wfHiddenTask),
        titleLines: 3,
        subtitle: [
          r.str('name'),
          r.str('state_label'),
          ?r.s('why'),
          if (r.at('at') case final at?) context.ago(at),
        ].where((s) => s.isNotEmpty).join(' · '),
        subtitleLines: 4,
        onTap: () => _open(
          r.has('task_id')
              ? '/ops/workforce/tasks/${r.str('task_id')}'
              : '/ops/workforce/${r.str('deployment_id')}',
        ),
      ),
  ]);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.wfDay)),
      body: LoadView<J>(
        key: _view,
        stands: _picks.stands,
        load: () => _picks.load(context.hub.ops.workforceDay),
        builder: (context, d, _) {
          final now = d.b('today');
          final of = d.o('lists');
          final lists = [
            // ما ينتظر إنساناً أولاً، ثم ترتيب الخادم.
            for (final k in {'waits', ...of.m.keys})
              if (of.has(k)) of.o(k),
          ];
          final found = d.o('found');
          return LynList(
            children: [
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                children: [
                  LinkChip(
                    now
                        ? l.wfDayNow
                        : l.wfDayOf(dayText(context, d.str('day'))),
                    icon: LynIcons.calendarDays,
                    onTap: () async {
                      final day = await pickDay(context, d.str('day'));
                      if (day != null && mounted) _set({'day': day});
                    },
                  ),
                  if (!now)
                    LinkChip(l.wfDayBack, onTap: () => _set({'day': ''})),
                ],
              ),
              const SizedBox(height: Gap.m),
              TextField(
                controller: _q,
                textInputAction: TextInputAction.search,
                inputFormatters: const [ServerLimit(80)],
                onSubmitted: (v) {
                  final q = v.trim();
                  if (q.isEmpty || q.runes.length > 1) _set({'q': q});
                },
                decoration: InputDecoration(
                  labelText: l.wfFind,
                  prefixIcon: const Icon(LynIcons.search),
                  suffixIcon: d.has('found')
                      ? IconButton(
                          tooltip: l.fieldClear,
                          icon: const Icon(LynIcons.close, size: 18),
                          onPressed: () {
                            _q.clear();
                            _set({'q': ''});
                          },
                        )
                      : null,
                ),
              ),
              if (d.has('found')) ...[
                SectionHead(l.wfFound(found.str('q'))),
                if (found.l('people').isEmpty && found.l('work').isEmpty)
                  Panel(child: Text(l.wfFoundNone)),
                if (found.l('people').isNotEmpty)
                  Panel.rows([
                    for (final p in found.l('people'))
                      LynRow(
                        glyph: kRobot,
                        title: p.str('name'),
                        titleLines: 2,
                        subtitle:
                            '${p.str('role_label')} · ${p.str('company')}',
                        onTap: () => _open('/ops/workforce/${p.str('id')}'),
                      ),
                  ]),
                if (found.l('work').isNotEmpty) ...[
                  const SizedBox(height: Gap.s),
                  _rows(found.l('work')),
                ],
                if (found.b('older')) Said(l.wfFoundOlder, small: true),
              ],
              for (final x in lists)
                if (x.l('rows').isNotEmpty) ...[
                  SectionHead(
                    x.str('label'),
                    count: x.has('count') ? x.i('count') : null,
                  ),
                  _rows(x.l('rows')),
                ],
              const SizedBox(height: Gap.m),
              for (final x in lists)
                if (x.has('why'))
                  Said(l.wfDayHidden(x.str('label'), x.str('why'))),
              if (lists.any(_none))
                Said(
                  l.wfDayNone(
                    listed(context, [
                      for (final x in lists)
                        if (_none(x)) x.str('label'),
                    ]),
                  ),
                ),
              if (!now) Said(l.wfDayPast, small: true),
            ],
          );
        },
      ),
    );
  }

  /// فارغة حقاً: عددها صفر قاله الخادم.
  static bool _none(J x) => x.has('count') && x.l('rows').isEmpty;
}

/// مهاراتهم في شركة ومن يعمل بها، وما اعتُمد لهم من معرفة وإلى متى. قراءة.
class WorkforceLearningScreen extends StatefulWidget {
  const WorkforceLearningScreen({super.key});

  @override
  State<WorkforceLearningScreen> createState() =>
      _WorkforceLearningScreenState();
}

class _WorkforceLearningScreenState extends State<WorkforceLearningScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  final _picks = Picks(const {});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.wfLearning)),
      body: LoadView<J>(
        key: _view,
        stands: _picks.stands,
        load: () => _picks.load(context.hub.ops.workforceLearning),
        emptyWhen: (d) => !d.has('company'),
        emptyMessage: l.wfLearningNone,
        emptyHint: l.wfEmptyHint,
        builder: (context, d, _) {
          final skills = d.l('skills'), known = d.l('knowledge');
          // موقوفة أو يعمل بها أحد: هذه تهم. والباقي مطوي.
          bool live(J s) => s.has('stopped') || s.l('used_by').isNotEmpty;
          final idle = [
            for (final s in skills)
              if (!live(s)) s,
          ];
          return LynList(
            children: [
              CompanyChip(
                J({
                  'company': d.str('company'),
                  'companies': [
                    for (final c in d.l('companies'))
                      {'key': c.str('id'), 'label': c.str('name')},
                  ],
                }),
                onPick: (v) {
                  _picks.set({'company': v});
                  _view.currentState?.reload();
                },
              ),
              Said(l.wfLearningWeb, small: true),
              SectionHead(l.wfSkills, count: skills.length),
              for (final s in skills.where(live))
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.s),
                  child: Panel(child: _Skill(s)),
                ),
              if (idle.isNotEmpty)
                Panel(
                  child: Fold(
                    label: l.wfSkillsIdle(idle.length),
                    header: Text(
                      l.wfSkillsIdle(idle.length),
                      style: context.text.titleSmall,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final s in idle)
                          Padding(
                            padding: const EdgeInsets.only(top: Gap.m),
                            child: _Skill(s),
                          ),
                      ],
                    ),
                  ),
                ),
              SectionHead(l.wfKnowledge, count: known.length),
              if (known.isEmpty)
                Panel(child: Text(l.wfKnowledgeNone))
              else
                for (final k in known)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.s),
                    child: Panel(
                      onTap: () => context.push('/r/kb/${k.str('article_id')}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          NameWithState(
                            k.str('title'),
                            k.str('state') == 'on'
                                ? l.wfKnowledgeOn
                                : l.wfKnowledgeOff,
                            tone: k.str('state') == 'on' ? Tone.ok : Tone.warn,
                          ),
                          Said(k.str('why')),
                          Said(
                            listed(context, [
                              l.wfKnowledgeUntil(
                                dayText(context, k.str('until')),
                              ),
                              if (k.s('by') case final by?) l.wfKnowledgeBy(by),
                              if (k.s('office') case final o?)
                                l.wfKnowledgeOffice(o),
                            ]),
                            small: true,
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _Skill extends StatelessWidget {
  const _Skill(this.s);

  final J s;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final stop = s.o('stopped');
    final at = stop.at('at');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.has('stopped'))
          NameWithState(s.str('label'), l.wfSkillStopped, tone: Tone.warn)
        else
          Text(
            serverText(context, s.str('label')),
            style: context.text.titleSmall,
          ),
        if (s.has('stopped')) ...[
          Said(stop.str('why')),
          if (stop.has('by') && at != null)
            Said(
              l.wfSkillStoppedBy(stop.str('by'), context.date(at)),
              small: true,
            ),
        ],
        if (s.strings('reads').isNotEmpty)
          Said(l.wfSkillReads(listed(context, s.strings('reads')))),
        // ما ينقص القارئ ليراها هو: يُقال حين ينقصه.
        if (!s.b('yours')) Said(s.str('lacks')),
        Said(
          s.l('used_by').isEmpty
              ? l.wfSkillByNone
              : l.wfSkillBy(
                  listed(context, [
                    for (final e in s.l('used_by')) e.str('name'),
                  ]),
                ),
          small: true,
        ),
        if (s.i('used') > 0)
          Said(
            listed(context, [
              l.wfSkillUsed(s.str('used')),
              if (s.i('empty') > 0) l.wfSkillEmpty(s.str('empty')),
              if (s.s('last') case final day?)
                l.wfSkillLast(dayText(context, day)),
            ]),
            small: true,
          ),
      ],
    );
  }
}
