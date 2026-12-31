/// «اسأل Hub» — سطر السؤال أسفل الشاشة، والإجابة نص مقروء تحته مصادره
/// بعددها ورابطها. لا اقتراحات مختلقة ولا إجابة بلا مصدرها.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_envelope.dart';
import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../messages/chat_kit.dart';
import '../modules/record_view.dart' show cash;
import '../ops/sales_screens.dart' show ltr;

class AskScreen extends StatefulWidget {
  const AskScreen({super.key, this.question});

  final String? question;

  @override
  State<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends State<AskScreen> {
  final List<(String, J?)> _turns = [];

  /// مراحل السؤال الجاري كما يبلغها الخادم.
  List<J> _stages = const [];
  String? _thread;
  final _end = ScrollController();

  @override
  void initState() {
    super.initState();
    final q = widget.question?.trim() ?? '';
    if (q.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ask(q));
    }
  }

  @override
  void dispose() {
    _end.dispose();
    super.dispose();
  }

  Future<bool> _ask(String q) async {
    setState(() {
      _turns.add((q, null));
      _stages = const [];
    });
    J? a;
    final ok = await lynRun(context, () async {
      a = await context.hub.ask.ask(
        q,
        _thread,
        onStage: (s) {
          if (mounted) setState(() => _stages = [..._stages, s]);
        },
      );
    });
    if (!mounted) return ok;
    setState(() {
      _turns.removeLast();
      if (a != null) {
        _turns.add((q, a));
        _thread = a!.s('thread') ?? _thread;
      }
    });
    return ok;
  }

  Future<void> _threads() async {
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _Threads(),
    );
    if (id == null || !mounted) return;
    await lynRun(context, () async {
      final t = await context.hub.ask.thread(id);
      if (!mounted) return;
      setState(() {
        _thread = id;
        _turns
          ..clear()
          ..addAll([for (final x in t.l('turns')) (x.str('question'), x)]);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.askTitle),
        actions: [
          if (_turns.isNotEmpty)
            IconButton(
              tooltip: l.askNew,
              icon: const Icon(LynIcons.plus),
              onPressed: () => setState(() {
                _turns.clear();
                _thread = null;
              }),
            ),
          IconButton(
            tooltip: l.askThreads,
            icon: const Icon(LynIcons.history),
            onPressed: _threads,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _turns.isEmpty
                ? EmptyView(
                    message: l.askEmpty,
                    hint: l.askEmptyHint,
                    art: ArtKind.search,
                  )
                : ListView(
                    controller: _end,
                    reverse: true,
                    padding: const EdgeInsets.all(Gap.l),
                    children: [
                      for (final (q, a) in _turns.reversed)
                        a == null ? _Working(q, _stages) : _Turn(q, a),
                    ],
                  ),
          ),
          Composer(hint: l.askHint, onSend: _ask),
        ],
      ),
    );
  }
}

/// سؤال يعمل عليه الخادم: ما قرأه حتى الآن، وما يفعله في هذه اللحظة.
class _Working extends StatelessWidget {
  const _Working(this.q, this.stages);

  final String q;
  final List<J> stages;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final read = stages.where((s) => s.str('stage') == 'read');
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(q, style: context.text.headlineSmall),
          const SizedBox(height: Gap.m),
          for (final s in read)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.s),
              child: Row(
                children: [
                  Icon(LynIcons.check, size: 18, color: context.lyn.ok),
                  const SizedBox(width: Gap.m),
                  Expanded(
                    child: Text(
                      l.askRead(s.s('label') ?? l.askYourData, s.i('rows')),
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: Gap.m),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    read.isEmpty ? l.askThinking : l.askWriting,
                    style: context.text.bodyMedium,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Turn extends StatelessWidget {
  const _Turn(this.q, this.a);

  final String q;
  final J a;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final text = a.b('hidden')
        ? (a.s('hidden_note') ?? l.askHidden)
        : a.s('answer') ?? a.s('message') ?? a.s('failure') ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(q, style: context.text.headlineSmall),
          const SizedBox(height: Gap.m),
          SelectableText(
            text,
            style: context.text.bodyLarge!.copyWith(
              height: 1.75,
              color: a.b('ok') && !a.b('hidden') ? c.ink : c.inkSoft,
            ),
          ),
          if (a.b('partial'))
            Padding(
              padding: const EdgeInsets.only(top: Gap.m),
              child: NoticeBar(l.askIncomplete, tone: Tone.warn),
            ),
          for (final f in a.l('figures')) _Figures(f),
          if (a.l('sources').isNotEmpty) ...[
            const SizedBox(height: Gap.l),
            Text(l.askSources, style: context.text.labelMedium),
            const SizedBox(height: Gap.s),
            Wrap(
              spacing: Gap.s,
              runSpacing: Gap.s,
              children: [
                for (final s in a.l('sources'))
                  LinkChip(
                    '${s.i('n')} · ${s.str('label')} · ${l.askRows(s.i('rows'))}',
                    icon: LynIcons.database,
                    // مصدر بسجل واحد يفتحه، وبعدة سجلات يفتح وحدتها.
                    onTap: s.s('module') == null
                        ? null
                        : () => context.push(
                            s.strings('ids').length == 1
                                ? '/r/${s.str('module')}/${s.strings('ids').single}'
                                : '/m/${s.str('module')}',
                          ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// ما قاسه Hub وبُني عليه الجواب: كل رقم بتعريفه وفترته، وباب إلى شاشته.
class _Figures extends StatelessWidget {
  const _Figures(this.f);

  final J f;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final path = screenPath(f.m['screen']);
    return Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final m in f.l('items'))
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.has('value')
                          ? '${m.str('label')}: ${ltr('${cash(m.str('value'), m.s('currency'))}${m.str('unit') == 'percent' ? '%' : ''}')} ${m.str('currency')}'
                          : '${m.str('label')}: ${l.stockUnknown}',
                      style: context.text.titleSmall,
                    ),
                    Text(
                      [
                        if (m.has('from'))
                          l.salesFromTo(ltr(m.str('from')), ltr(m.str('to'))),
                        m.str('definition'),
                      ].join('. '),
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            if (path != null)
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                children: [
                  FilledButton(
                    onPressed: () => context.push(path),
                    child: Text(
                      f.b('can_follow_up') ? l.askFollowUp : l.askOpenFigures,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Threads extends StatelessWidget {
  const _Threads();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .7,
      child: LoadView<J>(
        load: context.hub.ask.threads,
        emptyWhen: (d) => d.l('threads').isEmpty,
        builder: (context, d, reload) => LynList(
          children: [
            Text(l.askThreads, style: context.text.titleLarge),
            const SizedBox(height: Gap.m),
            for (final t in d.l('threads'))
              LynRow(
                title: t.str('title'),
                subtitle: context.ago(t.at('last_at')),
                trailing: IconButton(
                  tooltip: l.askDelete,
                  icon: const Icon(LynIcons.trash2, size: 18),
                  onPressed: () async {
                    if (await lynRun(
                      context,
                      () => context.hub.ask.deleteThread(t.str('id')),
                    )) {
                      await reload();
                    }
                  },
                ),
                onTap: () => Navigator.pop(context, t.str('id')),
              ),
          ],
        ),
      ),
    );
  }
}
