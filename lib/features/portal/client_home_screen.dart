/// بيت العميل (§12) — لقطة `portal/home`: أين وصل عمله، ما عليه، ومن يحادثه.
///
/// ليس لوحة داخلية بأزرار مخفية: شاشة مستقلة تعرض عالم العميل وحده كما
/// بثّه الخادم، وعضوية معلّقة تظهر عالماً فارغاً صادقاً برسالة واضحة.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'client_shell.dart';
import 'portal_models.dart';
import 'portal_screens.dart';

class ClientHomeScreen extends StatelessWidget {
  const ClientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final account = context.hub.account;
    return Scaffold(
      appBar: AppBar(
        title: Text(account.user?.name ?? l.portalTitle),
        actions: clientHeaderActions(context),
      ),
      body: LoadView<PortalHome>(
        load: () => context.hub.portal.home(),
        emptyWhen: (h) => h.isEmpty,
        emptyMessage: l.portalEmptyWorld,
        builder: (context, h, _) {
          final due = [
            for (final i in h.invoices)
              if (invoiceDue(i)) i,
          ];
          return TwoPane(
            first: [
              if (h.clients.isNotEmpty)
                Text(
                  h.clients.map((c) => c.name).join('، '),
                  style: context.text.bodyMedium,
                ),
              // ما عليه أولاً — كتلة الإشارة الوحيدة، وتغيب حين لا شيء.
              if (due.isNotEmpty) ...[
                const SizedBox(height: Gap.m),
                SignalBlock(
                  onTap: () => context.push('/portal/invoices/${due.first.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HueText(l.portalDueInvoices, context.text.titleSmall),
                      HueText('${due.length}', context.text.displayMedium),
                      HueText(
                        [
                          due.first.docNo ?? '',
                          portalMoney(
                            invoiceLeft(due.first),
                            due.first.currency,
                          ),
                        ].where((s) => s.isNotEmpty).join(' · '),
                        context.text.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
              if (h.projects.isNotEmpty) ...[
                SectionHead(
                  l.portalDelivery,
                  action: l.actionShowAll,
                  onAction: () => context.go('/portal/projects'),
                ),
                for (final p in h.projects) ProjectTrack(p),
              ],
              if (h.engagements.isNotEmpty) ...[
                SectionHead(
                  l.portalEngagements,
                  action: l.actionShowAll,
                  onAction: () => context.push('/portal/engagements'),
                ),
                for (final e in h.engagements)
                  LynRow(
                    icon: LynIcons.handshake,
                    hue: Hue.petrol,
                    title: e.name,
                    subtitle: e.type,
                    status: e.status,
                  ),
              ],
            ],
            second: [
              const SizedBox(height: Gap.m),
              AutoGrid(
                min: 150,
                children: [
                  _Door(
                    LynIcons.lifeBuoy,
                    l.ticketsTitle,
                    Hue.sky,
                    () => context.push('/portal/tickets'),
                  ),
                  _Door(
                    LynIcons.fileText,
                    l.portalDocuments,
                    Hue.graphite,
                    () => context.push('/portal/documents'),
                  ),
                ],
              ),
              if (h.conversations.isNotEmpty) ...[
                SectionHead(
                  l.portalConversations,
                  action: l.actionShowAll,
                  onAction: () => context.go('/portal/conversations'),
                ),
                for (final c in h.conversations) ConversationRow(c),
              ],
              if (h.documents.isNotEmpty) ...[
                SectionHead(l.portalDocuments),
                for (final d in h.documents)
                  LynRow(
                    icon: LynIcons.fileText,
                    title: d.name,
                    subtitle: [?d.cat, ?d.docNo].join(' · '),
                    onTap: () => context.push('/portal/documents/${d.id}'),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Door extends StatelessWidget {
  const _Door(this.icon, this.label, this.hue, this.onTap);

  final IconData icon;
  final String label;
  final Hue hue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(Corner.tile),
    onTap: onTap,
    child: HueHero(
      hue: hue,
      padding: const EdgeInsets.all(Gap.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 26, color: context.lyn.hue(hue).on),
          const SizedBox(height: Gap.xl),
          HueText(label, context.text.titleSmall, lines: 2),
        ],
      ),
    ),
  );
}
