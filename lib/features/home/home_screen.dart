/// الرئيسية (§47) — تجيب سؤالاً واحداً أولاً: ما الذي ينتظرني؟ ثم حال الأتمتة
/// والأرقام. كل رقم ورسم من `ops/overview` و`home` — ولا قسم لمن لا يملكه.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/viz.dart';
import '../../design/widgets.dart';
import '../shell/app_shell.dart';
import 'home_repository.dart';

typedef HomeData = ({HomeSnapshot home, J? ops});

/// اللقطتان معاً — النظرة التشغيلية إضافة: غيابها (خادم أقدم/لا صلاحية) لا يُسقط البيت.
Future<HomeData> fetchHome(BuildContext context) async {
  final c = context.hub;
  final ops = c.ops.overview().then<J?>((v) => v, onError: (Object _) => null);
  return (home: await c.home.fetch(), ops: await ops);
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      body: LoadView<HomeData>(
        load: () => fetchHome(context),
        builder: (context, d, reload) => LynList(
          padding: const EdgeInsets.only(bottom: Gap.xxl),
          children: [
            _Header(data: d),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.l),
              child: _Body(data: d, reload: reload),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final l = context.l;
    final name = context.hub.account.user?.name ?? '';
    final inbox = data.ops?.o('inbox');
    final total =
        inbox?.i('total') ?? data.home.myWorkCount + data.home.approvalsCount;
    final late = inbox?.i('late') ?? 0;
    return Container(
      color: c.petrol,
      padding: EdgeInsets.fromLTRB(
        Gap.l,
        MediaQuery.paddingOf(context).top + Gap.xs,
        Gap.s,
        Gap.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const LynMark(size: 30, onDark: true),
              const SizedBox(width: Gap.s),
              Expanded(
                child: Text(
                  l.homeGreeting(name.split(' ').first),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium!.copyWith(color: c.onPetrol),
                ),
              ),
              ...shellHeaderActions(context, color: c.onPetrol),
            ],
          ),
          const SizedBox(height: Gap.l),
          if (total == 0) ...[
            Text(
              l.homeClear,
              style: context.text.headlineSmall!.copyWith(color: c.onPetrol),
            ),
            Text(
              l.homeClearHint,
              style: context.text.bodySmall!.copyWith(color: c.onPetrolSoft),
            ),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CountUp(
                  total,
                  style: context.text.displayMedium!.copyWith(
                    color: c.hot,
                    height: 1,
                  ),
                ),
                const SizedBox(width: Gap.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.homeTurn,
                        style: context.text.titleLarge!.copyWith(
                          color: c.onPetrol,
                        ),
                      ),
                      if (late > 0)
                        Text(
                          l.homeLateCount(late),
                          style: context.text.bodySmall!.copyWith(
                            color: c.onPetrolSoft,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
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
    final auto = ops != null && ops.has('automation')
        ? ops.o('automation')
        : null;
    final counts = ops?.l('counts') ?? const <J>[];
    final statuses = ops?.l('tasks_by_status') ?? const <J>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (inbox.isNotEmpty) ...[
          const SizedBox(height: Gap.l),
          Panel.rows([
            for (final i in inbox.take(6)) InboxRow(item: i, onDone: reload),
          ]),
          if ((ops?.o('inbox').i('total') ?? 0) > 6)
            TextButton(
              onPressed: () => context.go('/mywork'),
              child: Text(l.actionShowAll),
            ),
        ] else if (h.approvalsCount > 0) ...[
          const SizedBox(height: Gap.l),
          Panel.rows([
            LynRow(
              icon: LynIcons.stamp,
              tone: Tone.warn,
              title: l.homeApprovalsPending,
              trailing: CountUp(h.approvalsCount),
              onTap: () => _open(context, '/approvals'),
            ),
          ]),
        ],
        if (auto != null) ...[
          SectionHead(
            l.homeAutomation,
            action: l.flowsTitle,
            onAction: () => _open(context, '/ops/flows'),
          ),
          _Automation(auto),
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
        if (due.isNotEmpty) _items(context, l.homeDue, due),
        if (work.isNotEmpty) _items(context, l.homeMyTasks, work),
        if (h.projects.isNotEmpty)
          _items(context, l.homeProjects, fresh(h.projects)),
        if (h.recent.isNotEmpty) ...[
          SectionHead(
            l.homeRecent,
            action: l.actionShowAll,
            onAction: (ops?.o('access').b('activity') ?? false)
                ? () => context.push('/ops/activity')
                : null,
          ),
          Panel.rows([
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
          ]),
        ],
      ],
    );
  }

  Widget _items(BuildContext context, String title, List<HomeItem> items) =>
      items.isEmpty
      ? const SizedBox.shrink()
      : Column(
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

/// بند «الدور عليك» — السبب ظاهر، والتأخر كلمة لا لون فقط.
class InboxRow extends StatelessWidget {
  const InboxRow({super.key, required this.item, required this.onDone});

  final J item;
  final Future<void> Function() onDone;

  static IconData iconOf(String kind) => switch (kind) {
    'approval' => LynIcons.stamp,
    'sign' => LynIcons.pencil,
    'policy' || 'kb' => LynIcons.fileText,
    'request' => LynIcons.inbox,
    'leave' || 'meeting' => LynIcons.calendarDays,
    'task' => LynIcons.listChecks,
    'decision' => LynIcons.gitBranch,
    'ticket' => LynIcons.lifeBuoy,
    'ack' => LynIcons.packageCheck,
    'obligation' => LynIcons.handshake,
    'compliance' => LynIcons.shieldCheck,
    _ => LynIcons.circleDot,
  };

  @override
  Widget build(BuildContext context) {
    final days = item.m['days'];
    final late = days is num && days < 0;
    final target = item.target();
    return LynRow(
      icon: iconOf(item.str('kind')),
      tone: late ? Tone.bad : Tone.neutral,
      title: item.str('title'),
      titleLines: 2,
      subtitle: [
        item.str('label'),
        item.str('why'),
        if (days is num) context.days(days.toInt()),
      ].where((s) => s.isNotEmpty).join(' · '),
      onTap: target == null
          ? null
          : () async {
              await context.push(
                target.module == 'approvals'
                    ? '/approvals/${target.id}'
                    : target.routePath,
              );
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
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l.homeAutomationRuns(a.i('total')),
                style: context.text.titleMedium,
              ),
              const Spacer(),
              if (failed > 0)
                StatusPill(l.homeAutomationFailed(failed), tone: Tone.bad),
            ],
          ),
          const SizedBox(height: Gap.m),
          DailyBars(
            labels: a.strings('labels'),
            ok: [
              for (final v in a.m['ok'] as List? ?? const [])
                (v as num).round(),
            ],
            bad: [
              for (final v in a.m['bad'] as List? ?? const [])
                (v as num).round(),
            ],
            caption: (d, ok, bad) => l.dayRuns(d, ok, bad),
          ),
        ],
      ),
    );
  }
}
