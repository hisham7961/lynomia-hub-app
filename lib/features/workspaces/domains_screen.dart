/// المجالات (§49) — مراكز التشغيل وأدواتي أولاً، ثم شجرة IA الخادمية:
/// مجالات ← أقسام ← وجهات مسموحة فقط.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/di/app_scope.dart';
import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../shell/app_shell.dart';
import 'ia_models.dart';

class DomainsScreen extends StatefulWidget {
  const DomainsScreen({super.key});

  @override
  State<DomainsScreen> createState() => _DomainsScreenState();
}

class _DomainsScreenState extends State<DomainsScreen> {
  /// ما يملكه المستخدم من المراكز — يقوله الخادم (`overview.access`).
  J? _access;

  @override
  void initState() {
    super.initState();
    _loadAccess();
  }

  Future<void> _loadAccess() async {
    try {
      final o = await context.hub.ops.overview();
      if (mounted) setState(() => _access = o.o('access'));
    } on Object {
      // المراكز إضافة على الشجرة — غيابها لا يحجب المجالات.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final account = AppScope.of(context).account;
    final a = _access;
    bool can(String k) => a?.b(k) ?? false;
    final centers = [
      if (can('flows'))
        (LynIcons.workflow, l.flowsTitle, l.flowsAbout, '/ops/flows'),
      if (can('integrations'))
        (
          LynIcons.plug,
          l.integrationsTitle,
          l.integrationsAbout,
          '/ops/integrations',
        ),
      if (can('security'))
        (
          LynIcons.shieldCheck,
          l.securityTitle,
          l.securityAbout,
          '/ops/security',
        ),
      if (can('kpis')) (LynIcons.target, l.kpisTitle, l.kpisAbout, '/ops/kpis'),
      if (can('team')) (LynIcons.users, l.teamTitle, l.teamAbout, '/ops/team'),
      if (can('activity'))
        (LynIcons.activity, l.activityTitle, l.activityAbout, '/ops/activity'),
    ];
    final tools = [
      if (account.flag('can_ask'))
        (LynIcons.sparkles, l.askTitle, l.askAbout, '/ask'),
      (LynIcons.clock, l.workdayTitle, l.workdayAbout, '/workday'),
      (LynIcons.notebookPen, l.reportsTitle, l.reportsAbout, '/reports'),
      (LynIcons.calendarDays, l.agendaTitle, l.agendaAbout, '/agenda'),
      (LynIcons.package, l.custodyTitle, l.custodyAbout, '/custody'),
      (LynIcons.scanLine, l.inventoryTitle, l.inventoryAbout, '/inventory'),
      (LynIcons.bookmark, l.savedTitle, l.savedAbout, '/saved'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.domainsTitle),
        actions: shellHeaderActions(context),
      ),
      body: ListenableBuilder(
        listenable: account,
        builder: (context, _) => RefreshIndicator(
          onRefresh: () async {
            await account.refreshEntitlements();
            await _loadAccess();
          },
          child: LynList(
            children: [
              if (account.ia.domains.isEmpty)
                const Panel(child: EmptyView())
              else
                Panel.rows([
                  for (final d in account.ia.domains)
                    LynRow(
                      glyph: d.icon ?? '📁',
                      title: d.label,
                      subtitle: l.domainItems(
                        d.sections.fold(0, (n, s) => n + s.destinations.length),
                      ),
                      onTap: () => context.go('/domains/${d.key}'),
                    ),
                ]),
              if (centers.isNotEmpty) ...[
                SectionHead(l.centersTitle),
                _links(context, centers, Tone.brand),
              ],
              SectionHead(l.toolsTitle),
              _links(context, tools, Tone.neutral),
            ],
          ),
        ),
      ),
    );
  }

  Widget _links(
    BuildContext context,
    List<(IconData, String, String, String)> items,
    Tone tone,
  ) => Panel.rows([
    for (final (icon, title, about, path) in items)
      LynRow(
        icon: icon,
        tone: tone,
        title: title,
        subtitle: about,
        onTap: () => context.push(path),
      ),
  ]);
}

class DomainDetailScreen extends StatelessWidget {
  const DomainDetailScreen({super.key, required this.domainKey});

  final String domainKey;

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account;
    return ListenableBuilder(
      listenable: account,
      builder: (context, _) {
        final domain = account.ia.domains
            .where((d) => d.key == domainKey)
            .firstOrNull;
        return Scaffold(
          appBar: AppBar(title: Text(domain?.label ?? domainKey)),
          body: domain == null
              ? const EmptyView()
              : LynList(
                  children: [
                    for (final section in domain.sections) ...[
                      SectionHead(section.label),
                      Panel.rows([
                        for (final dest in _ordered(section.destinations))
                          DestinationTile(destination: dest),
                      ]),
                    ],
                  ],
                ),
        );
      },
    );
  }

  /// primary ثم secondary ثم advanced (§16 — importance يقود الترتيب).
  List<IaDestination> _ordered(List<IaDestination> list) {
    int rank(String importance) => switch (importance) {
      'primary' => 0,
      'secondary' => 1,
      _ => 2,
    };
    final sorted = [...list]
      ..sort((a, b) => rank(a.importance).compareTo(rank(b.importance)));
    return sorted;
  }
}

class DestinationTile extends StatelessWidget {
  const DestinationTile({super.key, required this.destination});

  final IaDestination destination;

  /// صفحات ويب صار لها مركز أصلي في التطبيق — تُفتح هنا لا في المتصفح.
  static const _native = {
    'flows.runs': '/ops/flows',
    'integrations.index': '/ops/integrations',
    'security.index': '/ops/security',
    'kpis.index': '/ops/kpis',
    'audit.index': '/ops/activity',
    'team.index': '/ops/team',
    'approvals.index': '/approvals',
    'calendar': '/agenda',
    'calendar.index': '/agenda',
    'alerts': '/agenda',
    'conversations.index': '/messages',
    'notifications.index': '/notifications',
    'attendance.index': '/workday',
    'inventory.index': '/inventory',
    'ask.index': '/ask',
  };

  @override
  Widget build(BuildContext context) {
    final native = _native[destination.route];
    final web = native == null && destination.mobile == MobileFit.webOnly;
    return LynRow(
      title: destination.label,
      subtitle: web ? context.l.webOnlyDestination : null,
      trailing: web
          ? Icon(LynIcons.externalLink, size: 18, color: context.lyn.inkSoft)
          : null,
      onTap: () {
        if (native != null) {
          context.push(native);
        } else if (destination.module != null && !web) {
          // الوجهة الأساسية: قائمة الوحدة عبر المحرك العام (§18).
          context.push('/m/${destination.module}');
        } else if (web) {
          // وجهة ويب — تفتح في متصفح مضمن (§16)، لا شاشة زائفة.
          launchUrl(
            AppScope.of(context).env.apiRoot,
            mode: LaunchMode.inAppBrowserView,
          );
        }
      },
    );
  }
}
