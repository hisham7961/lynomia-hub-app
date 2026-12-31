/// الرئيسية (§47) — تجيب سؤالاً واحداً أولاً: ما الذي ينتظرني؟ لوح الإشارة
/// وحده بلونها، وبعده الأقرب موعداً على خط، ثم حال الأتمتة والأرقام. كل رقم
/// من `ops/overview` و`home` — ولا قسم لمن لا يملكه.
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
import '../modules/faces.g.dart';
import '../profile/prefs_repository.dart';
import '../shell/app_shell.dart';
import 'home_repository.dart';

typedef HomeData = ({
  HomeSnapshot home,
  J? ops,
  List<PinTarget> pins,
  String? notice,
});

/// اللقطتان معاً — النظرة التشغيلية إضافة: غيابها (خادم أقدم/لا صلاحية) لا يُسقط البيت.
Future<HomeData> fetchHome(BuildContext context) async {
  final c = context.hub;
  final ops = c.ops.overview().then<J?>((v) => v, onError: (Object _) => null);
  // المثبتات قسم ثانوي كذلك.
  final pins = c.serverPrefs.fetch().then(
    (p) => p.pinned,
    onError: (Object _) => const <PinTarget>[],
  );
  // من لا شركة في نطاقه الآن قوائمه كلها فارغة: يُقال السبب ومتى تُفتح.
  final companies = c.account.bootstrap?.companies;
  final notice = companies != null && companies.items.isEmpty
      ? c.bootstrap.companyNotice().then<String?>(
          (v) => v,
          onError: (Object _) => null,
        )
      : Future<String?>.value();
  return (
    home: await c.home.fetch(),
    ops: await ops,
    pins: await pins,
    notice: await notice,
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.hub.account.user?.name ?? '';
    return Scaffold(
      appBar: AppBar(
        titleSpacing: Gap.l,
        title: Row(
          children: [
            const LynMark(size: 30),
            const SizedBox(width: Gap.s),
            Flexible(
              child: Text(
                context.l.homeGreeting(name.split(' ').first),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium,
              ),
            ),
          ],
        ),
        actions: shellHeaderActions(context),
      ),
      body: ValueListenableBuilder(
        valueListenable: context.hub.serverPrefs.pinsRevision,
        builder: (context, revision, _) => LoadView<HomeData>(
          key: ValueKey(revision),
          load: () => fetchHome(context),
          builder: (context, d, reload) => _Body(data: d, reload: reload),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.data, required this.reload});

  final HomeData data;
  final Future<void> Function() reload;

  Future<void> _open(BuildContext context, String path) async {
    await context.push(path);
    await reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final h = data.home;
    final ops = data.ops;
    final inbox = ops?.o('inbox').l('items') ?? const <J>[];
    // السجل الواحد يظهر مرة: ما في «الدور عليك» لا يتكرر تحته.
    final seen = {for (final i in inbox) i.target()?.routePath};
    List<HomeItem> fresh(List<HomeItem> items) => [
      for (final i in items)
        if (seen.add(i.target.routePath)) i,
    ];
    final due = fresh([...h.attention, ...h.due]);
    final work = fresh(h.myWork);
    final projects = fresh(h.projects);
    final counts = ops?.l('counts') ?? const <J>[];
    final statuses = ops?.l('tasks_by_status') ?? const <J>[];

    final first = <Widget>[
      if (data.notice case final why?) NoticeBar(why, icon: LynIcons.building2),
      _Turn(data: data, open: (p) => _open(context, p)),
      if (inbox.length > 1) ...[
        const SizedBox(height: Gap.s),
        for (final i in inbox.skip(1).take(4))
          InboxRow(item: i, onDone: reload),
        if ((ops?.o('inbox').i('total') ?? 0) > 5)
          TextButton(
            onPressed: () => context.go('/mywork'),
            child: Text(l.actionShowAll),
          ),
      ],
      if (data.pins.any((p) => p.module != null)) ...[
        SectionHead(
          l.pinsTitle,
          action: l.pinsEdit,
          onAction: () => context.push('/pins'),
        ),
        Wrap(
          spacing: Gap.s,
          runSpacing: Gap.s,
          children: [
            // وجهة بلا وحدة صفحة ويب لا نظير لها هنا، فلا تُعرض زراً ميتاً.
            for (final p in data.pins)
              if (p.module case final m?)
                LinkChip(
                  p.label,
                  icon: LynIcons.pin,
                  hue: kModuleHues[m],
                  onTap: () => _open(context, '/m/$m'),
                ),
          ],
        ),
      ],
      if (due.isNotEmpty) ...[
        SectionHead(l.homeDue),
        _DueLine(due.take(6).toList(), open: (p) => _open(context, p)),
      ],
      if (work.isNotEmpty) _items(context, l.homeMyTasks, work),
    ];
    final second = <Widget>[
      if (ops != null && ops.has('automation')) ...[
        SectionHead(
          l.homeAutomation,
          action: l.flowsTitle,
          onAction: () => _open(context, '/ops/flows'),
        ),
        _Automation(ops.o('automation')),
      ],
      if (statuses.any((s) => s.i('value') > 0)) ...[
        SectionHead(
          l.homeTasksByStatus,
          action: l.actionShowAll,
          onAction: () => context.push('/m/tasks'),
        ),
        Panel(
          child: SplitBar([
            for (final s in statuses) (s.str('label'), s.i('value')),
          ]),
        ),
      ],
      if (counts.isNotEmpty) ...[
        SectionHead(l.homeNumbers),
        KpiStrip([
          for (final k in counts)
            Kpi(
              k.str('label'),
              k.i('count'),
              note: k.i('new_this_week') > 0
                  ? '+${l.homeNewWeek(k.i('new_this_week'))}'
                  : null,
              onTap: () => context.push('/m/${k.str('module')}'),
            ),
        ]),
      ],
      if (projects.isNotEmpty) _items(context, l.homeProjects, projects),
      if (h.recent.isNotEmpty) ...[
        SectionHead(
          l.homeRecent,
          action: l.actionShowAll,
          onAction: (ops?.o('access').b('activity') ?? false)
              ? () => context.push('/ops/activity')
              : null,
        ),
        for (final a in h.recent.take(6))
          LynRow(
            leading: LynAvatar(a.who ?? '', size: 34),
            title: [
              a.action,
              a.name,
            ].where((s) => (s ?? '').isNotEmpty).join(': '),
            subtitle: [
              a.who,
              a.when,
            ].where((s) => (s ?? '').isNotEmpty).join(' · '),
            onTap: a.target == null
                ? null
                : () => _open(context, a.target!.routePath),
          ),
      ],
    ];
    return TwoPane(first: first, second: second);
  }

  Widget _items(BuildContext context, String title, List<HomeItem> items) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHead(title),
          Panel.rows([
            for (final i in items)
              LynRow(
                title: i.name,
                subtitle: [
                  i.label,
                  i.field,
                  i.due,
                ].where((s) => (s ?? '').isNotEmpty).join(' · '),
                status: i.status,
                onTap: () => _open(context, i.target.routePath),
              ),
          ]),
        ],
      );
}

/// لوح الإشارة: العدد، وأول ما ينتظر بسببه وزر فتحه — أو هدوء صادق.
class _Turn extends StatelessWidget {
  const _Turn({required this.data, required this.open});

  final HomeData data;
  final Future<void> Function(String) open;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final inbox = data.ops?.o('inbox');
    final total = inbox?.i('total') ?? data.home.approvalsCount;
    final late = inbox?.i('late') ?? 0;
    final top = inbox?.l('items').firstOrNull;
    if (total == 0) {
      return Panel(
        child: Row(
          children: [
            const LynArt(ArtKind.clear, width: 110),
            const SizedBox(width: Gap.l),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.homeClear, style: context.text.titleLarge),
                  Text(l.homeClearHint, style: context.text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final path = top == null ? '/approvals' : inboxPath(top);
    return SignalBlock(
      onTap: path == null ? null : () => open(path),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CountUp(
                total,
                style: context.text.displayLarge!.copyWith(
                  color: c.onHot,
                  height: 1,
                ),
              ),
              const SizedBox(width: Gap.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HueText(l.homeTurn, context.text.titleLarge),
                    if (late > 0)
                      HueText(l.homeLateCount(late), context.text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          if (top != null) ...[
            HueText(top.str('title'), context.text.titleLarge, lines: 2),
            HueText(
              isolateParts(
                [
                  top.str('label'),
                  top.str('why'),
                  if (top.m['days'] case final num d) context.days(d.toInt()),
                ].where((s) => s.isNotEmpty).join(' · '),
              ),
              context.text.bodySmall,
            ),
          ] else
            HueText(l.homeApprovalsPending, context.text.titleLarge),
          if (path != null) ...[
            const SizedBox(height: Gap.l),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: c.onHot,
                  foregroundColor: c.hot,
                ),
                onPressed: () => open(path),
                child: Text(l.actionOpen),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// المستحق على خط: نقطة لكل موعد، والمتأخر بنقطة ممتلئة مرجانية.
class _DueLine extends StatelessWidget {
  const _DueLine(this.items, {required this.open});

  final List<HomeItem> items;
  final Future<void> Function(String) open;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Column(
      children: [
        for (final (n, i) in items.indexed)
          InkWell(
            borderRadius: BorderRadius.circular(Radii.m),
            onTap: () => open(i.target.routePath),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 30,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: n == 0 ? 28 : 0,
                          bottom: n == items.length - 1 ? 28 : 0,
                          child: Container(width: 2, color: c.lineStrong),
                        ),
                        Lamp(
                          on: (i.days ?? 0) < 0,
                          hue: (i.days ?? 0) < 0
                              ? Hue.coral
                              : kModuleHues[i.target.module] ?? Hue.aqua,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Gap.s),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: Gap.m),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            i.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                          Text(
                            [
                              i.label,
                              i.field,
                            ].where((s) => (s ?? '').isNotEmpty).join(' · '),
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      i.days == null ? i.due ?? '' : context.days(i.days!),
                      style: context.text.labelMedium!.copyWith(
                        color: (i.days ?? 0) < 0 ? c.bad : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// وجهة بند «الدور عليك».
String? inboxPath(J item) => item.target()?.routePath;

/// بند «الدور عليك» — السبب ظاهر، والتأخر كلمة لا لون فقط.
class InboxRow extends StatelessWidget {
  const InboxRow({super.key, required this.item, required this.onDone});

  final J item;
  final Future<void> Function() onDone;

  static (IconData, Hue) lookOf(String kind) => switch (kind) {
    'approval' => (LynIcons.stamp, Hue.violet),
    'sign' => (LynIcons.pencil, Hue.violet),
    'policy' || 'kb' => (LynIcons.fileText, Hue.graphite),
    'request' => (LynIcons.inbox, Hue.violet),
    'leave' => (LynIcons.calendarDays, Hue.orchid),
    'meeting' => (LynIcons.calendarDays, Hue.sky),
    'task' => (LynIcons.listChecks, Hue.aqua),
    'decision' => (LynIcons.gitBranch, Hue.violet),
    'ticket' => (LynIcons.lifeBuoy, Hue.sky),
    'ack' => (LynIcons.packageCheck, Hue.amber),
    'obligation' => (LynIcons.handshake, Hue.petrol),
    'compliance' => (LynIcons.shieldCheck, Hue.teal),
    _ => (LynIcons.circleDot, Hue.graphite),
  };

  @override
  Widget build(BuildContext context) {
    final days = item.m['days'];
    final (icon, hue) = lookOf(item.str('kind'));
    final path = inboxPath(item);
    return LynRow(
      icon: icon,
      hue: days is num && days < 0 ? Hue.coral : hue,
      title: item.str('title'),
      titleLines: 2,
      subtitle: [
        item.str('label'),
        item.str('why'),
        if (days is num) context.days(days.toInt()),
      ].where((s) => s.isNotEmpty).join(' · '),
      onTap: path == null
          ? null
          : () async {
              await context.push(path);
              await onDone();
            },
    );
  }
}

class _Automation extends StatelessWidget {
  const _Automation(this.a);

  final J a;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final failed = a.i('failed');
    List<int> ints(String k) => [
      for (final v in a.m[k] as List? ?? const []) (v as num).round(),
    ];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.homeAutomationRuns(a.i('total')),
                  style: context.text.titleMedium,
                ),
              ),
              if (failed > 0)
                StatusPill(l.homeAutomationFailed(failed), tone: Tone.bad),
            ],
          ),
          const SizedBox(height: Gap.m),
          DailyBars(
            labels: a.strings('labels'),
            ok: ints('ok'),
            bad: ints('bad'),
            caption: (d, ok, bad) => l.dayRuns(d, ok, bad),
          ),
        ],
      ),
    );
  }
}
