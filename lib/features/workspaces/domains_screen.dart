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
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/faces.g.dart';
import '../ops/compliance_screens.dart' show kContinuity, kDuty;
import '../ops/plans_screens.dart' show kPlan;
import '../ops/workforce_screens.dart' show kRobot;
import '../shell/app_shell.dart';
import 'ia_models.dart';

/// ما يملكه المستخدم من المراكز — يقوله الخادم (`overview.access`).
mixin _Access<W extends StatefulWidget> on State<W> {
  J? _access;

  /// عطل لا جواب: الإذن غير معروف، وغياب مدخله يُقال.
  Object? _failed;

  @override
  void initState() {
    super.initState();
    _loadAccess();
  }

  Future<void> _loadAccess() async {
    try {
      final o = await context.hub.ops.overview();
      if (!mounted) return;
      setState(() {
        _access = o.o('access');
        _failed = null;
      });
    } on Object catch (e) {
      if (mounted && !isWithdrawn(e)) {
        setState(() => _failed = e);
      }
      // المراكز إضافة على الشجرة — غيابها لا يحجب المجالات.
    }
  }
}

class DomainsScreen extends StatefulWidget {
  const DomainsScreen({super.key});

  @override
  State<DomainsScreen> createState() => _DomainsScreenState();
}

/// وجهات مراكزها أحدث من أقدم خادم: تظهر حين يمنحها الخادم (`overview.access`)،
/// فلا تفتح على خادم لا يعرفها شاشة «غير موجود».
const _granted = {
  'law.index': 'law',
  'sources.quality': 'sources',
  'companychanges.index': 'changes',
  'closing.index': 'closing',
  'currency.rates': 'exchange_rates',
};

/// ما يظهر من وجهات القسم.
List<IaDestination> _shown(IaSection s, J? access) => [
  for (final x in s.destinations)
    if (_granted[x.route] case final k
        when k == null || (access?.b(k) ?? false))
      x,
];

/// أفي هذه المجالات مدخل لا يُعرف أيُمنح؟
bool _unsure(Iterable<IaDomain> domains) => domains.any(
  (d) => d.sections.any(
    (s) => s.destinations.any((x) => _granted.containsKey(x.route)),
  ),
);

/// مدخل غاب لأن إذنه لم يُعرف، لا لأنه لم يُمنح.
class _AccessFailed extends StatelessWidget {
  const _AccessFailed(this.error, this.onRetry);

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.m),
    child: NoticeBar(
      context.l.domainAccessUnknown(describeError(context, error)),
      action: context.l.actionRetry,
      onAction: onRetry,
    ),
  );
}

int _count(IaDomain d, J? access) =>
    d.sections.fold(0, (n, s) => n + _shown(s, access).length);

class _DomainsScreenState extends State<DomainsScreen> with _Access {
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final account = AppScope.of(context).account;
    final a = _access;
    bool can(String k) => a?.b(k) ?? false;
    final centers = <(Object, String, String, String)>[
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
      if (can('sales'))
        (LynIcons.trendingDown, l.salesTitle, l.salesAbout, '/ops/sales'),
      if (can('companies'))
        (LynIcons.building2, l.cosTitle, l.cosAbout, '/ops/companies'),
      if (can('decisions'))
        (LynIcons.stamp, l.decTitle, l.decAbout, '/ops/decisions'),
      if (can('books'))
        (LynIcons.notebookPen, l.booksTitle, l.booksAbout, '/ops/books'),
      if (can('books_audit'))
        (LynIcons.scanLine, l.auditTitle, l.auditAbout, '/ops/books/audit'),
      if (can('books_kinds'))
        (LynIcons.listChecks, l.kindTitle, l.kindAbout, '/ops/books/kinds'),
      if (can('closing'))
        (LynIcons.lock, l.closeTitle, l.closeAbout, '/ops/closing'),
      if (can('exchange_rates'))
        (LynIcons.arrowUpDown, l.rateTitle, l.rateAbout, '/ops/exchange-rates'),
      if (can('changes'))
        (LynIcons.activity, l.chgTitle, l.chgAbout, '/ops/changes'),
      if (can('sources'))
        (LynIcons.database, l.srcTitle, l.srcAbout, '/ops/sources'),
      if (can('law'))
        (LynIcons.building2, l.lawTitle, l.lawAboutAll, '/ops/law'),
      if (can('stock'))
        (LynIcons.boxes, l.stockTitle, l.stockAbout, '/ops/stock'),
      if (can('customers'))
        (
          LynIcons.userCheck,
          l.customersTitle,
          l.customersAbout,
          '/ops/customers',
        ),
      if (can('outlook'))
        (LynIcons.trendingUp, l.outTitle, l.outAbout, '/ops/outlook'),
      if (can('reports'))
        (LynIcons.layoutGrid, l.repTitle, l.repAbout, '/ops/reports'),
      if (can('plans')) (kPlan, l.planTitle, l.planAbout, '/ops/plans'),
      if (can('compliance'))
        (kDuty, l.dutiesTitle, l.dutiesAbout, '/ops/compliance'),
      if (can('continuity'))
        (kContinuity, l.contTitle, l.contAbout, '/ops/continuity'),
      if (can('workforce')) (kRobot, l.wfTitle, l.wfAbout, '/ops/workforce'),
      if (can('kpis')) (LynIcons.target, l.kpisTitle, l.kpisAbout, '/ops/kpis'),
      if (can('team')) (LynIcons.users, l.teamTitle, l.teamAbout, '/ops/team'),
      if (can('activity'))
        (LynIcons.activity, l.activityTitle, l.activityAbout, '/ops/activity'),
    ];
    final tools = [
      if (account.flag('can_ask')) (LynIcons.sparkles, l.askTitle, '/ask'),
      (LynIcons.clock, l.workdayTitle, '/workday'),
      (LynIcons.notebookPen, l.reportsTitle, '/reports'),
      (LynIcons.calendarDays, l.agendaTitle, '/agenda'),
      (LynIcons.package, l.custodyTitle, '/custody'),
      (LynIcons.scanLine, l.inventoryTitle, '/inventory'),
      (LynIcons.bookmark, l.savedTitle, '/saved'),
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
              if (_failed case final e?
                  when a == null && _unsure(account.ia.domains))
                _AccessFailed(e, _loadAccess),
              if (account.ia.domains.isEmpty)
                const EmptyView()
              else
                AutoGrid(
                  min: 158,
                  children: [
                    for (final (i, d) in account.ia.domains.indexed)
                      _DomainBlock(
                        d,
                        hue: domainHue(d, i),
                        items: _count(d, a),
                      ),
                  ],
                ),
              if (centers.isNotEmpty) ...[
                SectionHead(l.centersTitle),
                AutoGrid(
                  min: 300,
                  gap: 0,
                  children: [
                    for (final (mark, title, about, path) in centers)
                      LynRow(
                        icon: mark is IconData ? mark : null,
                        glyph: mark is String ? mark : null,
                        hue: Hue.teal,
                        title: title,
                        subtitle: about,
                        onTap: () => context.push(path),
                      ),
                  ],
                ),
              ],
              SectionHead(l.toolsTitle),
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                children: [
                  for (final (icon, title, path) in tools)
                    LinkChip(
                      title,
                      icon: icon,
                      onTap: () => context.push(path),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// لون المجال من وحدته الأولى — فتبقى العائلة بلونها أينما ظهرت.
Hue domainHue(IaDomain d, int i) {
  for (final s in d.sections) {
    for (final x in s.destinations) {
      if (kModuleHues[x.module] case final Hue h) return h;
    }
  }
  return Hue.values[i % Hue.values.length];
}

class _DomainBlock extends StatelessWidget {
  const _DomainBlock(this.d, {required this.hue, required this.items});

  final IaDomain d;
  final Hue hue;
  final int items;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(Corner.tile),
    onTap: () => context.go('/domains/${d.key}'),
    child: HueHero(
      hue: hue,
      padding: const EdgeInsets.all(Gap.l),
      child: SizedBox(
        height: 128,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LynGlyph(d.icon ?? '📁', size: 30, color: context.lyn.hue(hue).on),
            const Spacer(),
            HueText(d.label, context.text.titleMedium, lines: 2),
            HueText(context.l.domainItems(items), context.text.bodySmall),
          ],
        ),
      ),
    ),
  );
}

class DomainDetailScreen extends StatefulWidget {
  const DomainDetailScreen({super.key, required this.domainKey});

  final String domainKey;

  @override
  State<DomainDetailScreen> createState() => _DomainDetailScreenState();
}

class _DomainDetailScreenState extends State<DomainDetailScreen> with _Access {
  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account;
    return ListenableBuilder(
      listenable: account,
      builder: (context, _) {
        final domain = account.ia.domains
            .where((d) => d.key == widget.domainKey)
            .firstOrNull;
        return Scaffold(
          appBar: AppBar(title: Text(domain?.label ?? widget.domainKey)),
          body: domain == null
              ? const EmptyView()
              : LynList(
                  children: [
                    if (_failed case final e?
                        when _access == null && _unsure([domain]))
                      _AccessFailed(e, _loadAccess),
                    HueHero(
                      hue: domainHue(domain, 0),
                      child: Row(
                        children: [
                          LynGlyph(
                            domain.icon ?? '📁',
                            size: 44,
                            color: context.lyn.hue(domainHue(domain, 0)).on,
                          ),
                          const SizedBox(width: Gap.l),
                          Expanded(
                            child: HueText(
                              context.l.domainItems(_count(domain, _access)),
                              context.text.headlineSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final (section, shown) in domain.sections.map(
                      (s) => (s, _shown(s, _access)),
                    ))
                      if (shown.isNotEmpty || section.destinations.isEmpty) ...[
                        SectionHead(section.label),
                        AutoGrid(
                          min: 300,
                          gap: 0,
                          children: [
                            for (final dest in _ordered(shown))
                              DestinationTile(destination: dest),
                          ],
                        ),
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
    'companysales.index': '/ops/sales',
    'companybooks.index': '/ops/books',
    'companystock.index': '/ops/stock',
    'companycustomers.index': '/ops/customers',
    'strategy.index': '/ops/plans',
    'compliance.board': '/ops/compliance',
    'law.index': '/ops/law',
    'sources.quality': '/ops/sources',
    'companychanges.index': '/ops/changes',
    'closing.index': '/ops/closing',
    'currency.rates': '/ops/exchange-rates',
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
      icon: LynIcons.circleDot,
      hue: kModuleHues[destination.module] ?? Hue.graphite,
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
