part of 'workforce_screens.dart';

/// طلب عمل كامل: الشركة حين تتعدد، والمطلوب. تُغلق بمعرّف الخطة، ولا يبدأ شيء
/// قبل أن تُرى خطواتها.
class _PlanSheet extends StatefulWidget {
  const _PlanSheet(this.companies, this.sent);

  final List<J> companies;
  final _Sent sent;

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  final _what = TextEditingController();
  late String _company = widget.companies.first.str('id');
  bool _busy = false;
  String? _refused;

  @override
  void dispose() {
    _what.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _refused = null;
    });
    try {
      final d = await widget.sent(
        context.hub.ops.askWorkforcePlan(_company, _what.text.trim()),
      );
      if (mounted) Navigator.pop(context, d.o('plan').str('id'));
    } on ApiException catch (e) {
      if (mounted) setState(() => _refused = _refusal(context, e));
    } on NetworkException catch (e) {
      if (mounted) setState(() => _refused = describeError(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return _Sheet(
      title: l.wfPlanAsk,
      children: [
        Said(l.wfPlanAskNote, small: true),
        const SizedBox(height: Gap.m),
        if (widget.companies.length > 1) ...[
          DropdownButtonFormField<String>(
            initialValue: _company,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.salesCompany),
            items: [
              for (final c in widget.companies)
                DropdownMenuItem(
                  value: c.str('id'),
                  child: Text(c.str('name')),
                ),
            ],
            onChanged: (v) => setState(() => _company = v ?? _company),
          ),
          const SizedBox(height: Gap.m),
        ],
        TextField(
          controller: _what,
          minLines: 3,
          maxLines: 8,
          inputFormatters: const [ServerLimit(2000)],
          buildCounter: limitCounter(_what, 2000),
          decoration: InputDecoration(
            labelText: l.wfPlanWhat,
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: Gap.m),
        if (_refused case final why?) NoticeBar(why, tone: Tone.bad),
        ListenableBuilder(
          listenable: _what,
          builder: (_, _) => FilledButton(
            onPressed: _busy || _what.text.trim().runes.length < 4
                ? null
                : _send,
            child: Text(l.wfPlanAskDo),
          ),
        ),
      ],
    );
  }
}

/// رفض الخادم بكلامه: رسائل الحقول، وإلا رسالته.
String _refusal(BuildContext context, ApiException e) {
  final said = [for (final f in e.fieldErrors.values) ...f];
  return said.isEmpty
      ? describeError(context, e)
      : serverText(context, said.join('\n'));
}

/// ورقة إدخال: عنوانها ومحتواها فوق لوحة المفاتيح.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      Gap.l,
      0,
      Gap.l,
      MediaQuery.viewInsetsOf(context).bottom + Gap.xl,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.text.titleLarge),
        ...children,
      ],
    ),
  );
}

/// خطة: الطلب، وكتيّبه، وخطواته ومن يأخذ كلاً منها، وأين وصلت وكلفتها.
class WorkforcePlanScreen extends StatefulWidget {
  const WorkforcePlanScreen({super.key, required this.id});

  final String id;

  @override
  State<WorkforcePlanScreen> createState() => _WorkforcePlanScreenState();
}

class _WorkforcePlanScreenState extends State<WorkforcePlanScreen>
    with ActsOnce {
  final _view = GlobalKey<LoadViewState<J>>();
  String? _project;

  @override
  Future<void> reread() => shown(_view.currentState);

  Future<J> _do(String what, [Map<String, String?> body = const {}]) =>
      context.hub.ops.onWorkforcePlan(widget.id, what, body);

  Future<void> _book(String key) => act(
    () => _do('playbook', {'playbook': key}),
    done: context.l.wfPlanBookSet,
  );

  Future<void> _sure(
    String what, {
    required String title,
    required String body,
    required String action,
    required String done,
    Map<String, String?> send = const {},
    bool danger = false,
  }) => once(() async {
    if (!await lynConfirm(
          context,
          title: title,
          body: body,
          action: action,
          cancel: context.l.actionCancel,
          danger: danger,
        ) ||
        !mounted) {
      return false;
    }
    await tell(() => _do(what, send), done: done);
    return true;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.wfPlan)),
      body: LoadView<J>(
        key: _view,
        load: () => context.hub.ops.workforcePlan(widget.id),
        builder: (context, d, _) => LynList(children: _body(context, d)),
      ),
    );
  }

  List<Widget> _body(BuildContext context, J d) {
    final l = context.l;
    final p = d.o('plan'), book = p.o('playbook'), can = p.o('can');
    final steps = p.l('steps'), projects = d.l('projects');
    final change = can.b('change'), needs = d.b('needs_project');
    final project = projects.any((x) => x.str('id') == _project)
        ? _project
        : null;
    final state = p.str('state');
    return [
      NameWithState(
        p.has('playbook') ? book.str('title') : l.wfPlan,
        p.str('state_label'),
        tone: switch (state) {
          'proposed' => Tone.warn,
          'given' => Tone.ok,
          _ => Tone.neutral,
        },
      ),
      Said(
        listed(context, [
          p.o('company').str('name'),
          if (p.s('asked_by') case final by?) l.wfPlanBy(by),
          context.ago(p.at('at')),
        ]),
        small: true,
      ),
      const SizedBox(height: Gap.m),
      Panel(
        child: Text(
          p.has('request')
              ? serverText(context, p.str('request'))
              : l.wfPlanHidden,
          style: context.text.bodyLarge,
        ),
      ),
      if (p.strings('never').isNotEmpty) ...[
        const SizedBox(height: Gap.m),
        NoticeBar(
          l.wfPlanNever(listed(context, p.strings('never'))),
          tone: Tone.warn,
        ),
      ],
      if (p.has('playbook') || change) ...[
        SectionHead(l.wfPlanBook),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (p.has('playbook')) ...[
                Text(
                  serverText(context, book.str('title')),
                  style: context.text.titleSmall,
                ),
                Said(book.str('for')),
                Said(book.str('chosen_by'), small: true),
              ] else
                Text(
                  p.l('among').isEmpty ? l.wfPlanBookNone : l.wfPlanBookAmong,
                  style: context.text.bodyMedium,
                ),
              if (change) ...[
                const SizedBox(height: Gap.m),
                Wrap(
                  spacing: Gap.s,
                  runSpacing: Gap.s,
                  children: [
                    for (final a in p.l('among'))
                      FilledButton.tonal(
                        onPressed: busy ? null : () => _book(a.str('key')),
                        child: Text(serverText(context, a.str('title'))),
                      ),
                    if (d.l('playbooks').isNotEmpty)
                      OutlinedButton(
                        onPressed: busy
                            ? null
                            : () async {
                                final key = await pickOption(
                                  context,
                                  l.wfPlanBookAll,
                                  [
                                    for (final b in d.l('playbooks'))
                                      J({
                                        'key': b.str('key'),
                                        'label': b.str('title'),
                                      }),
                                  ],
                                );
                                if (key != null && mounted) await _book(key);
                              },
                        child: Text(
                          p.has('playbook')
                              ? l.wfPlanBookOther
                              : l.wfPlanBookAll,
                        ),
                      ),
                    if (can.b('ask_model'))
                      OutlinedButton(
                        onPressed: busy
                            ? null
                            : () => _sure(
                                'model',
                                title: l.wfPlanModelAsk,
                                body: l.wfPlanModelBody,
                                action: l.wfPlanModelDo,
                                done: l.wfPlanModelDone,
                              ),
                        child: Text(l.wfPlanModel),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
      if (steps.isNotEmpty) ...[
        SectionHead(l.wfPlanSteps, count: steps.length),
        if (state == 'given')
          Said(l.wfPlanAccepted(p.i('accepted'), p.i('taken')), small: true),
        for (final (i, s) in steps.indexed)
          Padding(
            padding: const EdgeInsets.only(top: Gap.s),
            child: _Step(
              s,
              number: i + 1,
              given: state == 'given',
              onTap: s.has('task_id')
                  ? () => visit('/ops/workforce/tasks/${s.str('task_id')}')
                  : null,
            ),
          ),
      ],
      if (change && p.has('playbook') && p.has('why_not')) ...[
        const SizedBox(height: Gap.m),
        NoticeBar(
          l.wfPlanWhyNot(serverText(context, p.str('why_not'))),
          tone: Tone.warn,
        ),
      ],
      // بلا بصمة ما عُرض لا يُسند.
      if (can.b('give') && p.has('seal')) ...[
        const SizedBox(height: Gap.m),
        if (projects.isNotEmpty || needs) ...[
          DropdownButtonFormField<String>(
            initialValue: project,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: needs ? l.wfGiveProject : l.wfGiveProjectMaybe,
              helperText: projects.isEmpty ? l.wfGiveNoProjects : null,
              helperMaxLines: 3,
            ),
            items: [
              for (final x in projects)
                DropdownMenuItem(
                  value: x.str('id'),
                  child: Text(x.str('name')),
                ),
            ],
            onChanged: (v) => setState(() => _project = v),
          ),
          const SizedBox(height: Gap.m),
        ],
        FilledButton(
          onPressed: busy || (needs && project == null)
              ? null
              : () => _sure(
                  'give',
                  title: l.wfPlanGiveAsk,
                  body: l.wfPlanGiveBody,
                  action: l.wfPlanGive,
                  done: l.wfPlanGiven,
                  send: {'seal': p.str('seal'), 'project': project},
                ),
          child: Text(l.wfPlanGive),
        ),
      ],
      if (change) ...[
        const SizedBox(height: Gap.s),
        TextButton(
          onPressed: busy
              ? null
              : () => _sure(
                  'drop',
                  title: l.wfPlanDropAsk,
                  body: l.wfPlanDropBody,
                  action: l.wfPlanDrop,
                  done: l.wfPlanDropped,
                  danger: true,
                ),
          child: Text(l.wfPlanDrop),
        ),
      ],
    ];
  }
}

/// خطوة: من يأخذها أو لماذا لا أحد، وأين وصلت، وكلفتها. والمحجوب يُقال محجوباً.
class _Step extends StatelessWidget {
  const _Step(
    this.s, {
    required this.number,
    required this.given,
    required this.onTap,
  });

  final J s;
  final int number;
  final bool given;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final r = s.o('round'), cost = r.o('cost');
    final taken = s.has('name') || s.b('name_hidden');
    return Panel(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$number. ${serverText(context, s.str('title'))}',
            style: context.text.titleSmall,
          ),
          const SizedBox(height: Gap.xs),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (s.has('name'))
                Text('$kRobot ${s.str('name')}', style: context.text.bodyMedium)
              else if (s.b('name_hidden'))
                Text(l.wfPlanWhoHidden, style: context.text.bodyMedium)
              else
                StatusPill(l.wfPlanNobody, tone: Tone.warn),
              if (s.has('round'))
                StatusPill(
                  r.str('state_label'),
                  tone: _runTone(r.str('state')),
                ),
            ],
          ),
          Said(s.str('skill'), small: true),
          Said(s.str('why')),
          if (!taken && s.b('optional')) Said(l.wfPlanSkips, small: true),
          Said(r.str('why')),
          if (s.has('round'))
            Said(
              r.has('cost')
                  ? listed(context, [
                      l.wfRoundCost(
                        _cost(context, cost.str('spent'), cost.str('currency')),
                      ),
                      if (cost.i('unknown') > 0)
                        l.wfUnknownCalls(cost.i('unknown')),
                    ])
                  : l.wfPlanCostHidden,
              small: true,
            )
          else if (given && taken)
            Said(l.wfPlanWorkHidden, small: true),
        ],
      ),
    );
  }
}
