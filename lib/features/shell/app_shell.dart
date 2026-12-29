/// الغلاف المصادق (§16 §129) — خمس وجهات على خيط واحد، ومحطة بلون الإشارة
/// تقول «أنت هنا». وصول سريع للماسح والرسائل والإشعارات من الرأس.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/di/app_scope.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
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

  void _go(int i) {
    HapticFeedback.selectionClick();
    shell.goBranch(i, initialLocation: i == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final nav = ListenableBuilder(
      listenable: listenable,
      builder: (context, _) => TrackNav(
        items: items(),
        current: shell.currentIndex,
        onTap: _go,
        vertical: wide,
      ),
    );
    final body = Column(
      children: [
        const _OfflineStrip(),
        Expanded(child: shell),
      ],
    );
    return Scaffold(
      body: wide
          ? Row(
              children: [
                nav,
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: wide ? null : nav,
    );
  }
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
                color: context.lyn.bg(Tone.warn),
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

/// مسار التنقل: لوح أسود في الوضعين، ومحطة الموضع الحالي بلون الإشارة.
/// أفقي عائم على الهاتف، وعمود جانبي على اللوحي.
class TrackNav extends StatelessWidget {
  const TrackNav({
    super.key,
    required this.items,
    required this.current,
    required this.onTap,
    this.vertical = false,
  });

  final List<NavItem> items;
  final int current;
  final ValueChanged<int> onTap;
  final bool vertical;

  static const _off = Color(0xFFB9BBC4);

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final black = c.dark ? c.card : const Color(0xFF0B0B0D);
    if (vertical) {
      return SafeArea(
        child: Container(
          width: 104,
          margin: const EdgeInsets.all(Gap.m),
          decoration: BoxDecoration(
            color: black,
            borderRadius: BorderRadius.circular(Corner.tile),
          ),
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: Gap.xl),
                child: LynMark(size: 40, onDark: true),
              ),
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.xs),
                  child: _tab(context, c, i),
                ),
            ],
          ),
        ),
      );
    }
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: Gap.m),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.m, Gap.xs, Gap.m, 0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: black,
            borderRadius: BorderRadius.circular(34),
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _tab(context, c, i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, LynColors c, int i) {
    final on = i == current;
    final it = items[i];
    return Semantics(
      button: true,
      selected: on,
      child: InkResponse(
        onTap: () => onTap(i),
        radius: 40,
        child: SizedBox(
          height: 68,
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: it.badge > 0,
                label: Text(it.badge > 99 ? '99+' : '${it.badge}'),
                child: AnimatedContainer(
                  duration: Motion.of(context, Motion.base),
                  curve: Motion.curve,
                  width: on ? 46 : 34,
                  height: 32,
                  decoration: ShapeDecoration(
                    color: on ? c.hot : Colors.transparent,
                    shape: const StadiumBorder(),
                  ),
                  child: Icon(it.icon, size: 20, color: on ? c.onHot : _off),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                it.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.2),
                style: context.text.labelSmall!.copyWith(
                  color: on ? Colors.white : _off,
                  fontWeight: on ? FontWeight.w600 : FontWeight.w500,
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
