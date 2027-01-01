part of 'workforce_screens.dart';

/// في صفحة القرار أو الاجتماع: الباب إلى آرائهم. يظهر حين يقول الخادم إن فيها
/// شيئاً أو إن للقارئ أن يسأل، وإلا لا باب.
class VoicesPanel extends StatefulWidget {
  const VoicesPanel(this.module, this.id, {super.key, required this.of});

  static const modules = {'decisions', 'meetings'};

  final String module, id;

  /// ما قُرئ من السجل: قراءة جديدة له تسأل عن الباب من جديد.
  final Object of;

  @override
  State<VoicesPanel> createState() => _VoicesPanelState();
}

class _VoicesPanelState extends State<VoicesPanel> with QuietDoor {
  @override
  Object get of => widget.of;

  @override
  Future<J> ask() => context.hub.ops.workforceVoices(widget.module, widget.id);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = answer;
    if (d == null ||
        (d.l('voices').isEmpty && d.l('who').isEmpty && !d.has('why'))) {
      return const SizedBox.shrink();
    }
    final meeting = widget.module == 'meetings';
    final n = d.l('voices').length;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: Panel(
        padding: EdgeInsets.zero,
        child: LynRow(
          glyph: kRobot,
          hue: Hue.violet,
          title: meeting ? l.wfPapers : l.wfVoices,
          titleLines: 2,
          subtitle: meeting ? l.wfPapersN(n) : l.wfVoicesN(n),
          onTap: () async {
            await context.push(
              '/ops/workforce/voices/${widget.module}/${widget.id}',
            );
            if (mounted) await load();
          },
        ),
      ),
    );
  }
}

/// آراؤهم في قرار، أو أوراقهم لاجتماع. استشارية: لا يتغير بها السجل، وما يصير
/// قراراً سطر يقرّه إنسان باسمه.
class WorkforceVoicesScreen extends StatefulWidget {
  const WorkforceVoicesScreen({
    super.key,
    required this.module,
    required this.id,
  });

  final String module, id;

  @override
  State<WorkforceVoicesScreen> createState() => _WorkforceVoicesScreenState();
}

class _WorkforceVoicesScreenState extends State<WorkforceVoicesScreen>
    with ActsOnce {
  final _view = GlobalKey<LoadViewState<J>>();

  bool get _meeting => widget.module == 'meetings';

  @override
  Future<void> reread() => shown(_view.currentState);

  Future<void> _ask(J d) => once(() async {
    final sent = _Sent();
    final said = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _VoicesSheet(widget.module, widget.id, d, sent),
    );
    if (said != null && mounted) lynToast(context, said);
    // أُغلقت بلا رد: لا يُسأل ثانية قبل أن يُقرأ ما جرى للأول.
    return acted = await sent.over();
  });

  Future<void> _adopt(String voice, J line) => once(() async {
    final l = context.l;
    if (!await lynConfirm(
          context,
          title: l.wfAdoptAsk,
          body: serverText(context, line.str('text')),
          action: l.wfAdopt,
          cancel: l.actionCancel,
        ) ||
        !mounted) {
      return false;
    }
    await tell(
      () => context.hub.ops.adoptWorkforceLine(voice, line.str('key')),
      done: l.wfAdoptDone,
    );
    return true;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(_meeting ? l.wfPapers : l.wfVoices)),
      body: LoadView<J>(
        key: _view,
        load: () => context.hub.ops.workforceVoices(widget.module, widget.id),
        builder: (context, d, _) {
          final voices = d.l('voices');
          return LynList(
            children: [
              Text(
                _meeting ? l.wfPapersNote : l.wfVoicesNote,
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: Gap.m),
              if (d.l('who').isNotEmpty)
                FilledButton.tonalIcon(
                  onPressed: busy ? null : () => _ask(d),
                  icon: const Icon(LynIcons.send, size: 18),
                  label: Text(_meeting ? l.wfPapersAsk : l.wfVoicesAsk),
                )
              else if (d.s('why') case final why?)
                NoticeBar(serverText(context, why)),
              if (voices.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.m),
                  child: Panel(child: Text(l.wfVoicesNone)),
                ),
              for (final v in voices) ..._voice(context, v),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _voice(BuildContext context, J v) {
    final l = context.l;
    final r = v.o('round'), lines = v.l('lines');
    return [
      const SizedBox(height: Gap.xl),
      _RoundHead(r),
      if (v.has('case_round'))
        Said(l.wfVoiceCase(v.i('case_round')), small: true),
      if (v.s('question') case final q?) Said(l.wfVoiceAsked(q)),
      const SizedBox(height: Gap.m),
      if (v.b('changed')) NoticeBar(l.wfVoiceChanged, tone: Tone.warn),
      _Round(r),
      if (lines.isNotEmpty) ...[
        SectionHead(l.wfVoiceLines, count: lines.length),
        Panel.rows([
          for (final x in lines)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: Gap.m,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    serverText(context, x.str('text')),
                    style: context.text.bodyMedium!.copyWith(
                      color: context.lyn.ink,
                    ),
                  ),
                  const SizedBox(height: Gap.s),
                  Wrap(
                    spacing: Gap.s,
                    runSpacing: Gap.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (x.b('bare'))
                        StatusPill(l.wfNoSource, tone: Tone.warn),
                      if (x.b('adopted'))
                        StatusPill(l.wfAdopted, tone: Tone.ok)
                      else
                        OutlinedButton(
                          onPressed: busy ? null : () => _adopt(v.str('id'), x),
                          child: Text(l.wfAdopt),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ]),
      ],
      if (v.i('long') > 0) Said(l.wfVoiceLong(v.i('long')), small: true),
      if (r.s('task_id') case final task?)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: busy ? null : () => visit('/ops/workforce/tasks/$task'),
            child: Text(l.wfVoiceWork),
          ),
        ),
    ];
  }
}

/// من يُسأل، وعمَّ، وبأي سقف. السقف يكتبه السائل، والرفض يبقى في الورقة.
class _VoicesSheet extends StatefulWidget {
  const _VoicesSheet(this.module, this.id, this.d, this.sent);

  final String module, id;
  final J d;
  final _Sent sent;

  @override
  State<_VoicesSheet> createState() => _VoicesSheetState();
}

class _VoicesSheetState extends State<_VoicesSheet> {
  static const _most = 5;
  final _who = <String>{};
  final _cap = TextEditingController(), _question = TextEditingController();
  String? _project, _refused;
  bool _busy = false;

  @override
  void dispose() {
    _cap.dispose();
    _question.dispose();
    super.dispose();
  }

  bool get _ready =>
      !_busy &&
      _who.isNotEmpty &&
      (Decimal.tryParse(_cap.text.trim()) ?? Decimal.zero) > Decimal.zero &&
      (!widget.d.b('needs_project') || _project != null);

  Future<void> _send() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _refused = null;
    });
    final question = _question.text.trim();
    try {
      await runWithStepUp(
        context,
        () => widget.sent(
          context.hub.ops.askWorkforceVoices(widget.module, widget.id, {
            'employees': [..._who],
            'cap': _cap.text.trim(),
            if (question.isNotEmpty) 'question': question,
            'project': ?_project,
          }),
        ),
      );
      if (mounted) Navigator.pop(context, context.l.wfVoicesAsked);
    } on ApiException catch (e) {
      // سؤال سبق ضاع رده كان قد وصل: يُعرض هو، ولم يُدفع لهذا.
      if (mounted && e.code == ApiErrorCode.idempotencyKeyReused) {
        return Navigator.pop(context, context.l.wfVoicesEarlier);
      }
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
    final meeting = widget.module == 'meetings';
    final projects = widget.d.l('projects');
    final needs = widget.d.b('needs_project');
    return _Sheet(
      title: meeting ? l.wfPapersAsk : l.wfVoicesAsk,
      children: [
        Said(l.wfVoicesWho(_most)),
        for (final w in widget.d.l('who'))
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(serverText(context, w.str('name'))),
            value: _who.contains(w.str('id')),
            onChanged:
                _busy || (_who.length >= _most && !_who.contains(w.str('id')))
                ? null
                : (on) => setState(
                    () => on ?? false
                        ? _who.add(w.str('id'))
                        : _who.remove(w.str('id')),
                  ),
          ),
        const SizedBox(height: Gap.m),
        TextField(
          controller: _question,
          minLines: 1,
          maxLines: 4,
          inputFormatters: const [ServerLimit(1000)],
          buildCounter: limitCounter(_question, 1000),
          decoration: InputDecoration(labelText: l.wfVoicesQuestion),
        ),
        const SizedBox(height: Gap.m),
        TextField(
          controller: _cap,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          inputFormatters: [latinDigits, const ServerLimit(20)],
          decoration: InputDecoration(
            labelText: l.wfVoicesCap,
            helperText: l.wfVoicesCapNote,
            helperMaxLines: 2,
          ),
        ),
        const SizedBox(height: Gap.m),
        if (projects.isNotEmpty || needs) ...[
          DropdownButtonFormField<String>(
            initialValue: _project,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: needs ? l.wfGiveProject : l.wfGiveProjectMaybe,
              helperText: projects.isEmpty ? l.wfGiveNoProjects : null,
              helperMaxLines: 3,
            ),
            items: [
              for (final p in projects)
                DropdownMenuItem(
                  value: p.str('id'),
                  child: Text(p.str('name')),
                ),
            ],
            onChanged: (v) => setState(() => _project = v),
          ),
          const SizedBox(height: Gap.m),
        ],
        if (_refused case final why?) NoticeBar(why, tone: Tone.bad),
        ListenableBuilder(
          listenable: _cap,
          builder: (_, _) => FilledButton(
            onPressed: _ready ? _send : null,
            child: Text(l.wfVoicesDo),
          ),
        ),
      ],
    );
  }
}
