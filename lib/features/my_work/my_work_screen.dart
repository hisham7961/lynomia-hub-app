/// مهامي (§48) — كل ما ينتظر المستخدم في قائمة واحدة مرشّحة بنوعه، ومداخل
/// يومه: الاعتمادات، الحضور، التقويم، الرسائل. الجمع خادمي لا منطق مكرر.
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
import '../../design/widgets.dart';
import '../home/home_screen.dart';
import '../shell/app_shell.dart';

typedef _Work = ({HomeData data, int dm});

class MyWorkScreen extends StatefulWidget {
  const MyWorkScreen({super.key});

  @override
  State<MyWorkScreen> createState() => _MyWorkScreenState();
}

class _MyWorkScreenState extends State<MyWorkScreen> {
  String? _kind;

  Future<_Work> _load() async {
    final dm = context.hub.dm.threads().then(
      (t) => t.unreadTotal,
      onError: (Object _) => 0,
    );
    return (data: await fetchHome(context), dm: await dm);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.myWorkTitle),
        actions: shellHeaderActions(context),
      ),
      body: LoadView<_Work>(
        load: _load,
        builder: (context, w, reload) {
          final h = w.data.home;
          final inbox = w.data.ops?.o('inbox').l('items') ?? const <J>[];
          final kinds = <String, String>{
            for (final i in inbox) i.str('kind'): i.str('label'),
          };
          final seen = {for (final i in inbox) i.target()?.routePath};
          final shown = [
            for (final i in inbox)
              if (_kind == null || i.str('kind') == _kind) i,
          ];
          final tasks = [
            for (final t in h.myWork)
              if (!seen.contains(t.target.routePath)) t,
          ];
          Future<void> go(String path) async {
            await context.push(path);
            await reload();
          }

          return TwoPane(
            first: [
              SectionHead(
                l.homeTurn,
                count: w.data.ops?.o('inbox').i('total') ?? h.approvalsCount,
              ),
              if (kinds.length > 1) ...[
                FilterChips<String?>(
                  items: [
                    (null, l.flowsAll),
                    for (final k in kinds.entries) (k.key, k.value),
                  ],
                  value: _kind,
                  onChanged: (k) => setState(() => _kind = k),
                ),
                const SizedBox(height: Gap.s),
              ],
              if (shown.isEmpty)
                EmptyView(
                  message: l.homeClear,
                  hint: l.homeClearHint,
                  art: ArtKind.clear,
                )
              else
                for (final i in shown) InboxRow(item: i, onDone: reload),
            ],
            second: [
              const SizedBox(height: Gap.l),
              AutoGrid(
                min: 150,
                children: [
                  _Door(
                    LynIcons.stamp,
                    l.myWorkApprovals,
                    Hue.violet,
                    h.approvalsCount,
                    () => go('/approvals'),
                  ),
                  _Door(
                    LynIcons.clock,
                    l.workdayTitle,
                    Hue.aqua,
                    0,
                    () => go('/workday'),
                  ),
                  _Door(
                    LynIcons.calendarDays,
                    l.agendaTitle,
                    Hue.azure,
                    0,
                    () => go('/agenda'),
                  ),
                  _Door(
                    LynIcons.messageCircle,
                    l.myWorkMessages,
                    Hue.orchid,
                    w.dm,
                    () => go('/messages'),
                  ),
                ],
              ),
              if (tasks.isNotEmpty) ...[
                SectionHead(l.myWorkTasks, count: h.myWorkCount),
                for (final t in tasks)
                  LynRow(
                    icon: LynIcons.listChecks,
                    hue: Hue.aqua,
                    title: t.name,
                    subtitle: switch (DateTime.tryParse(t.due ?? '')) {
                      final DateTime d => context.date(d),
                      _ => null,
                    },
                    status: t.status,
                    onTap: () => go(t.target.routePath),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// باب بلون عالمه — العدد كبير حين ينتظر فيه شيء.
class _Door extends StatelessWidget {
  const _Door(this.icon, this.label, this.hue, this.count, this.onTap);

  final IconData icon;
  final String label;
  final Hue hue;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(Corner.tile),
    onTap: onTap,
    child: HueHero(
      hue: hue,
      padding: const EdgeInsets.all(Gap.l),
      child: SizedBox(
        height: 74,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 24, color: context.lyn.hue(hue).on),
                const Spacer(),
                if (count > 0) HueText('$count', context.text.headlineSmall),
              ],
            ),
            HueText(label, context.text.titleSmall, lines: 1),
          ],
        ),
      ),
    ),
  );
}
