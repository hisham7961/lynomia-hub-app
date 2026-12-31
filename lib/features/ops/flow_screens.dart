/// المسارات — كل أتمتة خط: ما يبدؤها، شرطها، ثم أفعالها محطات. مفتاح تشغيلها
/// وسجل تنفيذها من الخادم؛ لا تنفيذ محلياً.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/viz.dart';
import '../../design/widgets.dart';

IconData flowActionIcon(String type) => switch (type) {
  'notify' => LynIcons.bell,
  'email' || 'mail' => LynIcons.mail,
  'webhook' || 'http' => LynIcons.plug,
  'task' || 'create' => LynIcons.listChecks,
  'set' || 'update' => LynIcons.pencil,
  'approval' => LynIcons.stamp,
  _ => LynIcons.zap,
};

Tone _runTone(String s) => switch (s) {
  'ok' => Tone.ok,
  'partial' => Tone.warn,
  _ => Tone.bad,
};

class FlowsScreen extends StatefulWidget {
  const FlowsScreen({super.key});

  @override
  State<FlowsScreen> createState() => _FlowsScreenState();
}

class _FlowsScreenState extends State<FlowsScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  bool? _on;
  String _q = '';

  Future<void> _toggle(J flow, bool on) async {
    if (await toggleFlow(context, flow, on)) {
      await _view.currentState?.reload(acted: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    return Scaffold(
      appBar: AppBar(title: Text(l.flowsTitle)),
      body: LoadView<J>(
        key: _view,
        load: () => context.hub.ops.flows(q: _q, enabled: _on),
        builder: (context, d, _) {
          final daily = d.o('daily');
          List<int> ints(String k) => [
            for (final v in daily.m[k] as List? ?? const []) (v as num).round(),
          ];
          final items = d.l('items');
          return LynList(
            children: [
              Panel(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Facts([
                      Fact(
                        '${d.i('enabled')}/${d.i('total')}',
                        l.flowsOn,
                        big: true,
                      ),
                      Fact(
                        '${daily.i('failed')}',
                        l.flowsFailed14,
                        big: true,
                        color: daily.i('failed') > 0 ? c.bad : null,
                      ),
                    ]),
                    const SizedBox(height: Gap.m),
                    DailyBars(
                      labels: daily.strings('labels'),
                      ok: ints('ok'),
                      bad: ints('bad'),
                      caption: l.dayRuns,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.l),
              TextField(
                decoration: InputDecoration(
                  hintText: l.flowsSearch,
                  prefixIcon: const Icon(LynIcons.search),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (q) {
                  _q = q.trim();
                  _view.currentState?.reload();
                },
              ),
              const SizedBox(height: Gap.s),
              Segmented<bool?>(
                items: [
                  (null, l.flowsAll),
                  (true, l.flowsOn),
                  (false, l.flowsOff),
                ],
                value: _on,
                onChanged: (v) {
                  setState(() => _on = v);
                  _view.currentState?.reload();
                },
              ),
              const SizedBox(height: Gap.l),
              if (items.isEmpty)
                EmptyView(message: l.flowsEmpty, art: ArtKind.search),
              for (final f in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.m),
                  child: _FlowTrack(f, onToggle: (v) => _toggle(f, v)),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// تشغيل/إيقاف مسار — الإيقاف وحده يحتاج تأكيداً لأنه يصمت أثراً يعتمد عليه غيرك.
Future<bool> toggleFlow(BuildContext context, J flow, bool on) async {
  final l = context.l;
  if (!on &&
      !await lynConfirm(
        context,
        title: l.flowDisable,
        body: l.flowDisableBody,
        action: l.flowDisable,
        cancel: l.actionCancel,
      )) {
    return false;
  }
  if (!context.mounted) return false;
  return lynRun(
    context,
    () => context.hub.ops.setFlow(flow.str('id'), on),
    done: on ? l.flowEnabledDone : l.flowDisabledDone,
  );
}

/// مسار على سطر: المشغِّل محطة أولى وكل فعل محطة تليه على الخط نفسه.
class _FlowTrack extends StatelessWidget {
  const _FlowTrack(this.f, {required this.onToggle});

  final J f;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final l = context.l;
    final on = f.b('enabled');
    final recent = f.strings('recent');
    final line = on ? c.hue(Hue.teal).mark : c.body;
    final actions = f.l('actions');
    Widget stop(IconData icon, {bool first = false}) => Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: on ? (first ? line : c.wash(Hue.teal)) : c.up,
        shape: BoxShape.circle,
        border: Border.all(color: line, width: 2),
      ),
      child: Icon(
        icon,
        size: 16,
        color: on
            ? (first ? c.hue(Hue.teal).on : c.hue(Hue.teal).ink)
            : c.inkSoft,
      ),
    );
    return Panel(
      onTap: () => context.push('/ops/flows/${f.str('id')}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  f.str('name'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
              ),
              Switch(
                value: on,
                onChanged: onToggle,
                thumbIcon: WidgetStatePropertyAll(
                  Icon(on ? LynIcons.play : LynIcons.pause),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.s),
          ExcludeSemantics(
            child: Row(
              children: [
                stop(LynIcons.zap, first: true),
                for (final a in actions.take(4)) ...[
                  Expanded(child: Container(height: 3, color: line)),
                  stop(flowActionIcon(a.str('type'))),
                ],
                if (actions.length < 2) const Spacer(flex: 2),
              ],
            ),
          ),
          const SizedBox(height: Gap.s),
          Text(
            [
              f.str('module_label'),
              f.str('trigger'),
            ].where((s) => s.isNotEmpty).join(' · '),
            style: context.text.bodySmall,
          ),
          Text(
            actions.map((a) => a.str('label')).join(' ← '),
            style: context.text.bodySmall!.copyWith(color: c.ink),
          ),
          const SizedBox(height: Gap.s),
          Row(
            children: [
              if (recent.isNotEmpty)
                RunPulse(recent, label: l.flowRecent(recent.length)),
              const SizedBox(width: Gap.s),
              Expanded(
                child: Text(
                  f.at('last_run_at') == null
                      ? l.flowNever
                      : context.ago(f.at('last_run_at')),
                  style: context.text.labelSmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FlowScreen extends StatefulWidget {
  const FlowScreen({super.key, required this.id});

  final String id;

  @override
  State<FlowScreen> createState() => _FlowScreenState();
}

class _FlowScreenState extends State<FlowScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  final List<J> _more = [];
  String? _next;

  Future<J> _load() async {
    final d = await context.hub.ops.flow(widget.id);
    _more.clear();
    _next = d.s('next_before');
    return d;
  }

  Future<void> _older() => lynRun(context, () async {
    final d = await context.hub.ops.flow(widget.id, before: _next);
    if (!mounted) return;
    setState(() {
      _more.addAll(d.l('runs'));
      _next = d.s('next_before');
    });
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.flowsTitle)),
      body: LoadView<J>(
        key: _view,
        load: _load,
        builder: (context, d, reload) {
          final f = d.o('flow');
          final on = f.b('enabled');
          final runs = [...d.l('runs'), ..._more];
          return LynList(
            children: [
              HueHero(
                hue: on ? Hue.teal : Hue.graphite,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HueText(f.str('name'), context.text.headlineSmall),
                    const SizedBox(height: Gap.xs),
                    HueText(
                      on ? l.flowsOn : l.flowsOff,
                      context.text.bodySmall,
                    ),
                    const SizedBox(height: Gap.l),
                    FilledButton.icon(
                      onPressed: () async {
                        if (await toggleFlow(context, f, !on)) {
                          await reload(acted: true);
                        }
                      },
                      icon: Icon(on ? LynIcons.pause : LynIcons.play, size: 18),
                      label: Text(on ? l.flowDisable : l.flowEnable),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.l),
              Panel(
                child: ThreadView([
                  ThreadNode(
                    title: f.str('trigger'),
                    note: '${l.flowTrigger} · ${f.str('module_label')}',
                    icon: LynIcons.zap,
                    current: on,
                  ),
                  if (f.s('condition') != null)
                    ThreadNode(
                      title: f.str('condition'),
                      note: l.flowCondition,
                      icon: LynIcons.gitBranch,
                    ),
                  for (final a in f.l('actions'))
                    ThreadNode(
                      title: a.str('label'),
                      note: a.str('text'),
                      icon: flowActionIcon(a.str('type')),
                      tone: Tone.ok,
                    ),
                ]),
              ),
              SectionHead(l.flowRuns, count: f.i('runs')),
              if (runs.isEmpty)
                EmptyView(message: l.flowRunsEmpty)
              else
                Panel.rows([for (final r in runs) _RunRow(r)]),
              if (_next != null)
                TextButton(onPressed: _older, child: Text(l.loadMore)),
            ],
          );
        },
      ),
    );
  }
}

/// تنفيذ واحد: محطات خطواته بعلامة نجاح أو فشل، والخطأ مقروء تحتها.
class _RunRow extends StatelessWidget {
  const _RunRow(this.r);

  final J r;

  @override
  Widget build(BuildContext context) {
    final steps = r.l('steps');
    final errors = [for (final s in steps) ?s.s('error')];
    final target = r.s('module') != null && r.s('record_id') != null
        ? '/r/${r.str('module')}/${r.str('record_id')}'
        : null;
    return InkWell(
      onTap: target == null ? null : () => context.push(target),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusPill(
                  r.str('status_label'),
                  tone: _runTone(r.str('status')),
                ),
                const Spacer(),
                if (r.has('ms'))
                  Text(
                    '${r.i('ms')} ms',
                    textDirection: TextDirection.ltr,
                    style: context.text.labelSmall,
                  ),
                const SizedBox(width: Gap.s),
                Text(
                  context.ago(r.at('created_at')),
                  style: context.text.labelSmall,
                ),
              ],
            ),
            if (steps.isNotEmpty) ...[
              const SizedBox(height: Gap.s),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final s in steps)
                    LinkChip(
                      s.str('label'),
                      icon: s.b('ok') ? LynIcons.check : LynIcons.close,
                      hue: s.b('ok') ? Hue.teal : Hue.coral,
                    ),
                ],
              ),
            ],
            for (final e in errors)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  e,
                  style: context.text.bodySmall!.copyWith(
                    color: context.lyn.bad,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
