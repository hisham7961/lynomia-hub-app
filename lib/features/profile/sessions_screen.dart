/// جلسات الجوال (§39) — هذا الجهاز أولاً بحجمه، ثم أجهزة أخرى تُنهى من مكانها.
library;

import 'package:flutter/material.dart';

import '../../core/auth/auth_repository.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  static String _name(BuildContext context, MobileSessionInfo s) => [
    switch (s.platform) {
      'ios' => 'iPhone / iPad',
      'android' => 'Android',
      final String p when p.isNotEmpty => p,
      _ => context.l.sessionsUnknown,
    },
    if (s.appVersion != null) 'v${s.appVersion}',
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.accountSessions)),
      body: LoadView<List<MobileSessionInfo>>(
        load: () =>
            context.hub.auth.sessions(currentId: context.hub.session.sessionId),
        emptyWhen: (s) => s.isEmpty,
        builder: (context, all, reload) {
          final mine = all.where((s) => s.current).firstOrNull;
          final others = [
            for (final s in all)
              if (!s.current) s,
          ];
          String when(MobileSessionInfo s) =>
              l.sessionsActiveNote(context.ago(s.lastUsedAt?.toLocal()));
          return LynList(
            children: [
              if (mine != null)
                HueHero(
                  hue: Hue.teal,
                  child: Row(
                    children: [
                      Icon(
                        LynIcons.smartphone,
                        size: 44,
                        color: context.lyn.hue(Hue.teal).on,
                      ),
                      const SizedBox(width: Gap.l),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            HueText(l.sessionsThis, context.text.bodySmall),
                            HueText(
                              _name(context, mine),
                              context.text.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (others.isNotEmpty) ...[
                SectionHead(l.sessionsOther, count: others.length),
                for (final s in others)
                  LynRow(
                    icon: LynIcons.smartphone,
                    title: _name(context, s),
                    subtitle: s.lastUsedAt == null ? null : when(s),
                    trailing: TextButton(
                      onPressed: () async {
                        if (await lynConfirm(
                              context,
                              title: l.accountSessionRevoke,
                              body: l.sessionsEndBody,
                              action: l.sessionsEnd,
                              cancel: l.actionCancel,
                              danger: true,
                            ) &&
                            context.mounted &&
                            await lynRun(
                              context,
                              () => context.hub.auth.revokeSession(s.id),
                            )) {
                          await reload();
                        }
                      },
                      child: Text(l.sessionsEnd),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
