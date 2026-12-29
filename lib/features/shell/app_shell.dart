/// الغلاف المصادق (§16 §129) — خمس وجهات على خيط واحد، وعقدة زعفرانية تقول
/// «أنت هنا». وصول سريع للماسح والرسائل والإشعارات من الرأس.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/di/app_scope.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final account = context.hub.account;
    return ShellFrame(
      shell: shell,
      listenable: account,
      items: () => [
        NavItem(LynIcons.house, l.navHome),
        NavItem(
          LynIcons.listChecks,
          l.navMyWork,
          badge: account.unreadNotifications,
        ),
        NavItem(LynIcons.layoutGrid, l.navDomains),
        NavItem(LynIcons.search, l.navSearch),
        NavItem(LynIcons.circleUser, l.navAccount),
      ],
    );
  }
}

class NavItem {
  const NavItem(this.icon, this.label, {this.badge = 0});

  final IconData icon;
  final String label;
  final int badge;
}

/// إطار مشترك لقشرتي الداخلي والعميل: شريط انقطاع، محتوى، وشريط الخيط.
class ShellFrame extends StatelessWidget {
  const ShellFrame({
    super.key,
    required this.shell,
    required this.items,
    required this.listenable,
  });

  final StatefulNavigationShell shell;
  final List<NavItem> Function() items;
  final Listenable listenable;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        const _OfflineStrip(),
        Expanded(child: shell),
      ],
    ),
    bottomNavigationBar: ListenableBuilder(
      listenable: listenable,
      builder: (context, _) => ThreadNavBar(
        items: items(),
        current: shell.currentIndex,
        onTap: (i) {
          HapticFeedback.selectionClick();
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
      ),
    ),
  );
}

class _OfflineStrip extends StatelessWidget {
  const _OfflineStrip();

  @override
  Widget build(BuildContext context) {
    final connectivity = context.hub.connectivity;
    return ListenableBuilder(
      listenable: connectivity,
      builder: (context, _) => AnimatedSize(
        duration: Motion.of(context, Motion.base),
        curve: Motion.curve,
        child: connectivity.online
            ? const SizedBox(width: double.infinity)
            : Material(
                color: context.lyn.warnBg,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          LynIcons.cloudOff,
                          size: 16,
                          color: context.lyn.warn,
                        ),
                        const SizedBox(width: Gap.s),
                        Text(
                          context.l.stateOffline,
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// شريط التنقل: خيط واحد تنزلق عليه عقدة الموضع الحالي.
class ThreadNavBar extends StatelessWidget {
  const ThreadNavBar({
    super.key,
    required this.items,
    required this.current,
    required this.onTap,
  });

  final List<NavItem> items;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Material(
      color: c.card,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 7,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    top: 0,
                    child: Container(height: 1, color: c.lineStrong),
                  ),
                  AnimatedAlign(
                    duration: Motion.of(context, Motion.base),
                    curve: Motion.curve,
                    alignment: AlignmentDirectional(
                      (current + .5) / items.length * 2 - 1,
                      -1,
                    ),
                    child: Transform.translate(
                      offset: const Offset(0, -4),
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: c.hot,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.card, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(child: _tab(context, c, i)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, LynColors c, int i) {
    final on = i == current;
    final it = items[i];
    final color = on ? c.ink : c.inkSoft;
    return Semantics(
      button: true,
      selected: on,
      child: InkResponse(
        onTap: () => onTap(i),
        radius: 44,
        child: SizedBox(
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: it.badge > 0,
                label: Text(it.badge > 99 ? '99+' : '${it.badge}'),
                child: Icon(it.icon, size: 22, color: on ? c.brand : color),
              ),
              const SizedBox(height: 3),
              Text(
                it.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.3),
                style: context.text.labelSmall!.copyWith(
                  color: color,
                  fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// أيقونات رأس مشتركة: إشعارات + رسائل + ماسح (وصول سريع §16).
List<Widget> shellHeaderActions(BuildContext context, {Color? color}) {
  final account = AppScope.of(context).account;
  final l = context.l;
  return [
    IconButton(
      tooltip: l.scannerTitle,
      color: color,
      icon: const Icon(LynIcons.scanLine),
      onPressed: () => context.push('/scanner'),
    ),
    IconButton(
      tooltip: l.messagesTitle,
      color: color,
      icon: const Icon(LynIcons.messageCircle),
      onPressed: () => context.push('/messages'),
    ),
    ListenableBuilder(
      listenable: account,
      builder: (context, _) => IconButton(
        tooltip: l.notificationsTitle,
        color: color,
        icon: Badge(
          isLabelVisible: account.unreadNotifications > 0,
          label: Text('${account.unreadNotifications}'),
          child: const Icon(LynIcons.bell),
        ),
        onPressed: () => context.push('/notifications'),
      ),
    ),
  ];
}
