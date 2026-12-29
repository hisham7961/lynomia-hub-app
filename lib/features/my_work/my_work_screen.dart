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

          return LynList(
            children: [
              _Shortcuts([
                (
                  LynIcons.stamp,
                  l.myWorkApprovals,
                  h.approvalsCount,
                  () => go('/approvals'),
                ),
                (LynIcons.clock, l.workdayTitle, 0, () => go('/workday')),
                (LynIcons.calendarDays, l.agendaTitle, 0, () => go('/agenda')),
                (
                  LynIcons.messageCircle,
                  l.myWorkMessages,
                  w.dm,
                  () => go('/messages'),
                ),
              ]),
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
                Panel(
                  child: EmptyView(
                    message: l.homeClear,
                    hint: l.homeClearHint,
                    art: ArtKind.clear,
                  ),
                )
              else
                Panel.rows([
                  for (final i in shown) InboxRow(item: i, onDone: reload),
                ]),
              if (tasks.isNotEmpty) ...[
                SectionHead(l.myWorkTasks, count: h.myWorkCount),
                Panel.rows([
                  for (final t in tasks)
                    LynRow(
                      icon: LynIcons.listChecks,
                      title: t.name,
                      subtitle: t.due,
                      status: t.status,
                      onTap: () => go(t.target.routePath),
                    ),
                ]),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// أربعة مداخل متصلة — أيقونة فوق اسمها، والعدد حين ينتظر شيء.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts(this.items);

  final List<(IconData, String, int, VoidCallback)> items;

  @override
  Widget build(BuildContext context) => Panel(
    padding: EdgeInsets.zero,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icon, label, count, onTap)) in items.indexed) ...[
            if (i > 0) const VerticalDivider(width: 1),
            Expanded(
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: Gap.m,
                    horizontal: Gap.xs,
                  ),
                  child: Column(
                    children: [
                      Badge(
                        isLabelVisible: count > 0,
                        label: Text('$count'),
                        child: Icon(icon, color: context.lyn.brand),
                      ),
                      const SizedBox(height: Gap.s),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: context.text.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
