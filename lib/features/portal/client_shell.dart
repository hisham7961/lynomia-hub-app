/// قشرة العميل (§12) — غلاف بوابة العميل: بيت مستقل ووجهات البوابة حصراً.
///
/// لا وجهة داخلية هنا أصلاً (لا مهام، لا مجالات، لا اعتمادات): القشرة تُختار
/// من `account_type` الخادمي، والعزل الحقيقي خادمي (`MobilePortalGuard`) —
/// فحتى نداء يدوي لمسار داخلي يُصدّ 404 من الخادم لا من إخفاء الأزرار.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../shell/app_shell.dart';

class ClientShell extends StatelessWidget {
  const ClientShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ShellFrame(
      shell: shell,
      listenable: context.hub.account,
      items: () => [
        NavItem(LynIcons.house, l.navHome),
        NavItem(LynIcons.rocket, l.portalProjects),
        NavItem(LynIcons.receiptText, l.portalInvoices),
        NavItem(LynIcons.messageCircle, l.portalConversations),
        NavItem(LynIcons.circleUser, l.navAccount),
      ],
    );
  }
}

/// أيقونات رأس بوابة العميل — إشعارات فقط (مسموحة لحساب العميل خادمياً).
List<Widget> clientHeaderActions(BuildContext context) {
  final account = context.hub.account;
  return [
    ListenableBuilder(
      listenable: account,
      builder: (context, _) => IconButton(
        tooltip: context.l.notificationsTitle,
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
