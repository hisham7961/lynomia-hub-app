/// شاشات بوابة العميل (§12/§17/§18) — كل وجهة بطبيعتها: مشاريع على مسار،
/// فواتير أوراقاً بمتبقيها، وثائق بصلاحيتها، ومحادثات غرفاً. كل ما يظهر بثّه
/// الخادم بأعمدته العميلية حصراً؛ 404 عابر العملاء حالة «غير موجود» نفسها.
library;

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../messages/chat_kit.dart';
import '../modules/record_view.dart' show groupNum;
import 'portal_models.dart';

/// بمنازل المبلغ كما بثّها الخادم (الدينار ثلاث) — لا تُسقط أصفاره.
String portalMoney(PortalInvoice i, Decimal? amount) {
  if (amount == null) return '';
  final dot = (i.total ?? '').indexOf('.');
  final scale = dot < 0 ? 0 : i.total!.length - dot - 1;
  final n = amount.scale > scale ? '$amount' : amount.toStringAsFixed(scale);
  return '${groupNum(n)} ${i.currency ?? ''}'.trim();
}

/// المتبقي بحساب عشري دقيق مما بثّه الخادم — أو `null` حين لا إجمالي.
Decimal? invoiceLeft(PortalInvoice i) {
  final total = Decimal.tryParse(i.total ?? '');
  return total == null
      ? null
      : total - (Decimal.tryParse(i.paid ?? '') ?? Decimal.zero);
}

bool invoiceDue(PortalInvoice i) =>
    i.due != null && (invoiceLeft(i) ?? Decimal.zero) > Decimal.zero;

DateTime? _d(String? s) => DateTime.tryParse(s ?? '');

int _days(DateTime d) =>
    DateUtils.dateOnly(d).difference(DateUtils.dateOnly(DateTime.now())).inDays;

class PortalEngagementsScreen extends StatelessWidget {
  const PortalEngagementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.portalEngagements)),
      body: LoadView<List<PortalEngagement>>(
        load: () => context.hub.portal.engagements(),
        emptyWhen: (v) => v.isEmpty,
        builder: (context, all, _) => LynList(
          children: [
            AutoGrid(
              children: [
                for (final e in all)
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.type ?? '', style: context.text.bodySmall),
                        Text(e.name, style: context.text.titleMedium),
                        const SizedBox(height: Gap.m),
                        Wrap(
                          spacing: Gap.s,
                          runSpacing: Gap.s,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (e.status != null) StatusPill(e.status!),
                            if (_d(e.renewal) case final DateTime d)
                              Text(
                                '${l.docRenewal} ${context.date(d)}',
                                style: context.text.bodySmall,
                              ),
                          ],
                        ),
                        if (e.clientNote?.isNotEmpty ?? false) ...[
                          const SizedBox(height: Gap.m),
                          Text(e.clientNote!, style: context.text.bodyMedium),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// مشروع على مساره: كم أُنجز، وإلى أي إطلاق.
class ProjectTrack extends StatelessWidget {
  const ProjectTrack(this.p, {super.key});

  final PortalProject p;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final done = _d(p.launchActual), exp = _d(p.launchExpected);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.m),
      child: Panel(
        onTap: () => context.push('/portal/projects/${p.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(p.name, style: context.text.titleMedium)),
                if (p.progress != null)
                  Text('${p.progress}%', style: context.text.headlineSmall),
              ],
            ),
            if (p.progress != null) ...[
              const SizedBox(height: Gap.m),
              Meter(p.progress! / 100, hue: Hue.aqua, height: 10),
            ],
            const SizedBox(height: Gap.m),
            Wrap(
              spacing: Gap.m,
              runSpacing: Gap.s,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (p.status != null) StatusPill(p.status!),
                if (done != null)
                  Text(
                    l.portalLaunched(context.date(done)),
                    style: context.text.bodySmall,
                  )
                else if (exp != null)
                  Text(
                    l.portalLaunch(context.date(exp)),
                    style: context.text.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PortalProjectsScreen extends StatelessWidget {
  const PortalProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l.portalProjects)),
    body: LoadView<List<PortalProject>>(
      load: () => context.hub.portal.projects(),
      emptyWhen: (v) => v.isEmpty,
      emptyMessage: context.l.portalProjectsEmpty,
      builder: (context, all, _) => LynList(
        children: [
          AutoGrid(
            gap: Gap.l,
            children: [for (final p in all) ProjectTrack(p)],
          ),
        ],
      ),
    ),
  );
}

class PortalProjectScreen extends StatelessWidget {
  const PortalProjectScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.portalProjects)),
      body: LoadView<PortalProject>(
        load: () => context.hub.portal.project(id),
        builder: (context, p, _) {
          final from = _d(p.startDate);
          final done = _d(p.launchActual);
          final to = done ?? _d(p.launchExpected);
          return TwoPane(
            first: [
              HueHero(
                hue: Hue.aqua,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.clientName != null)
                      HueText(p.clientName!, context.text.bodySmall),
                    HueText(p.name, context.text.headlineSmall),
                    if (p.progress != null) ...[
                      const SizedBox(height: Gap.l),
                      HueText('${p.progress}%', context.text.displayLarge),
                      HueText(l.projectProgress, context.text.titleSmall),
                    ],
                  ],
                ),
              ),
              if (from != null && to != null) ...[
                const SizedBox(height: Gap.m),
                Panel(
                  child: DateLine(
                    from: from,
                    to: to,
                    fromLabel: context.date(from),
                    toLabel: context.date(to),
                    note: done != null
                        ? l.portalLaunched(context.date(done))
                        : context.days(_days(to)),
                    hue: Hue.aqua,
                  ),
                ),
              ],
              if (p.description?.isNotEmpty ?? false) ...[
                const SizedBox(height: Gap.xl),
                Text(
                  p.description!,
                  style: context.text.bodyLarge!.copyWith(height: 1.8),
                ),
              ],
            ],
            second: [
              SectionHead(l.recordAbout),
              Panel(
                child: _Facts([
                  (l.projectStatus, p.status),
                  (l.projectPriority, p.priority),
                  (l.projectEngagement, p.engagementName),
                  if (from == null || to == null) ...[
                    (l.projectStart, _day(context, p.startDate)),
                    (l.projectLaunchExpected, _day(context, p.launchExpected)),
                  ],
                ]),
              ),
            ],
          );
        },
      ),
    );
  }
}

String? _day(BuildContext context, String? s) => switch (_d(s)) {
  final DateTime d => context.date(d),
  _ => s,
};

class PortalDocumentsScreen extends StatelessWidget {
  const PortalDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.portalDocuments)),
      body: LoadView<List<PortalDocument>>(
        load: () => context.hub.portal.documents(),
        emptyWhen: (v) => v.isEmpty,
        emptyMessage: l.portalDocsEmpty,
        builder: (context, all, _) => LynList(
          children: [
            AutoGrid(
              min: 156,
              children: [
                for (final d in all)
                  Paper(
                    hue: Hue.graphite,
                    onTap: () => context.push('/portal/documents/${d.id}'),
                    child: SizedBox(
                      height: 150,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 24),
                            child: Text(
                              d.cat ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall,
                            ),
                          ),
                          const SizedBox(height: Gap.xs),
                          Text(
                            d.name,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                          const Spacer(),
                          _Validity(d.expiry),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Validity extends StatelessWidget {
  const _Validity(this.expiry);

  final String? expiry;

  @override
  Widget build(BuildContext context) {
    final d = _d(expiry);
    if (d == null) return const SizedBox.shrink();
    final over = _days(d) < 0;
    return Row(
      children: [
        Lamp(on: !over, hue: over ? Hue.coral : Hue.teal, size: 10),
        const SizedBox(width: Gap.s),
        Expanded(
          child: Text(
            over
                ? context.l.portalExpired(context.date(d))
                : context.l.portalValid(context.date(d)),
            style: context.text.bodySmall,
          ),
        ),
      ],
    );
  }
}

class PortalDocumentScreen extends StatelessWidget {
  const PortalDocumentScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.portalDocuments)),
      body: LoadView<PortalDocument>(
        load: () => context.hub.portal.document(id),
        builder: (context, d, _) => LynList(
          children: [
            Paper(
              hue: Hue.graphite,
              padding: const EdgeInsets.all(Gap.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(d.cat ?? '', style: context.text.bodySmall),
                  Text(d.name, style: context.text.headlineSmall),
                  const SizedBox(height: Gap.m),
                  _Validity(d.expiry),
                  const SizedBox(height: Gap.xl),
                  _Facts([
                    (l.docNo, d.docNo),
                    (l.docIssueDate, _day(context, d.issueDate)),
                    (l.docExpiry, _day(context, d.expiry)),
                  ]),
                  if (d.description?.isNotEmpty ?? false) ...[
                    const SizedBox(height: Gap.l),
                    Text(
                      d.description!,
                      style: context.text.bodyLarge!.copyWith(height: 1.8),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PortalInvoicesScreen extends StatelessWidget {
  const PortalInvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.portalInvoices)),
      body: LoadView<List<PortalInvoice>>(
        load: () => context.hub.portal.invoices(),
        emptyWhen: (v) => v.isEmpty,
        emptyMessage: l.portalInvoicesEmpty,
        builder: (context, all, _) {
          final due = [
            for (final i in all)
              if (invoiceDue(i)) i,
          ];
          final rest = [
            for (final i in all)
              if (!invoiceDue(i)) i,
          ];
          return LynList(
            children: [
              if (due.isNotEmpty) ...[
                SectionHead(l.portalDueInvoices, count: due.length),
                AutoGrid(children: [for (final i in due) _Invoice(i)]),
              ],
              if (rest.isNotEmpty) ...[
                SectionHead(l.portalInvoices, count: rest.length),
                for (final i in rest)
                  LynRow(
                    icon: LynIcons.receiptText,
                    hue: Hue.azure,
                    title: i.docNo ?? i.kind ?? '',
                    subtitle: [
                      ?_day(context, i.date),
                      portalMoney(i, Decimal.tryParse(i.total ?? '')),
                    ].where((s) => s.isNotEmpty).join(' · '),
                    status: i.state,
                    onTap: () => context.push('/portal/invoices/${i.id}'),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Invoice extends StatelessWidget {
  const _Invoice(this.i);

  final PortalInvoice i;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final due = _d(i.due);
    final late = due != null && _days(due) < 0;
    return Paper(
      hue: late ? Hue.coral : Hue.azure,
      onTap: () => context.push('/portal/invoices/${i.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text([?i.kind, ?i.docNo].join(' · '), style: context.text.bodySmall),
          const SizedBox(height: Gap.s),
          Text(
            portalMoney(i, invoiceLeft(i)),
            style: context.text.headlineMedium,
          ),
          Text(l.portalUnpaid, style: context.text.bodySmall),
          if (due != null) ...[
            const SizedBox(height: Gap.m),
            StatusPill(
              late
                  ? context.days(_days(due))
                  : l.portalInvoiceDue(context.date(due)),
              hue: late ? Hue.coral : Hue.azure,
            ),
          ],
        ],
      ),
    );
  }
}

class PortalInvoiceScreen extends StatelessWidget {
  const PortalInvoiceScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.portalInvoices)),
      body: LoadView<PortalInvoice>(
        load: () => context.hub.portal.invoice(id),
        builder: (context, i, _) {
          final total = Decimal.tryParse(i.total ?? '');
          final paid = Decimal.tryParse(i.paid ?? '') ?? Decimal.zero;
          final left = invoiceLeft(i);
          final settled = left != null && left <= Decimal.zero;
          return LynList(
            children: [
              Paper(
                hue: Hue.azure,
                padding: const EdgeInsets.all(Gap.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(i.kind ?? '', style: context.text.bodySmall),
                    Text(i.docNo ?? '', style: context.text.titleLarge),
                    const SizedBox(height: Gap.xl),
                    if (total != null) ...[
                      Text(
                        portalMoney(i, settled ? total : left),
                        style: context.text.displaySmall,
                      ),
                      Text(
                        settled ? l.portalPaidAll : l.portalUnpaid,
                        style: context.text.bodyMedium,
                      ),
                      const SizedBox(height: Gap.l),
                      // نسبة العرض وحدها عائمة — الأرقام المكتوبة عشرية.
                      Meter(
                        total > Decimal.zero ? (paid / total).toDouble() : 0,
                        hue: Hue.azure,
                        height: 12,
                      ),
                      const SizedBox(height: Gap.xl),
                    ],
                    _Facts([
                      (l.invoiceTotal, portalMoney(i, total)),
                      (l.invoicePaid, portalMoney(i, paid)),
                      (l.invoiceState, i.state),
                      (l.invoiceDate, _day(context, i.date)),
                      (l.invoiceDue, _day(context, i.due)),
                    ]),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ConversationRow extends StatelessWidget {
  const ConversationRow(this.c, {super.key});

  final PortalConversation c;

  @override
  Widget build(BuildContext context) => LynRow(
    leading: LynAvatar(c.title ?? '', size: 44),
    title: c.title ?? context.l.portalConversations,
    subtitle: switch (_d(c.updatedAt)) {
      final DateTime d => context.ago(d.toLocal()),
      _ => null,
    },
    onTap: () => context.push('/portal/conversations/${c.id}'),
  );
}

class PortalConversationsScreen extends StatelessWidget {
  const PortalConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l.portalConversations)),
    body: LoadView<List<PortalConversation>>(
      load: () => context.hub.portal.conversations(),
      emptyWhen: (v) => v.isEmpty,
      emptyMessage: context.l.portalChatsEmpty,
      builder: (context, all, _) =>
          LynList(children: [for (final c in all) ConversationRow(c)]),
    ),
  );
}

/// غرفة محادثة العميل (§17): القارئ يخفي `internal` بنيوياً على الخادم،
/// والإرسال عبر سكّة التعليقات الواحدة (module=channel) — الخادم يفرض
/// `internal=false` لحساب العميل مهما أرسل التطبيق.
class PortalConversationScreen extends StatefulWidget {
  const PortalConversationScreen({super.key, required this.id});

  final String id;

  @override
  State<PortalConversationScreen> createState() =>
      _PortalConversationScreenState();
}

class _PortalConversationScreenState extends State<PortalConversationScreen> {
  final _view = GlobalKey<LoadViewState<PortalConversationThread>>();
  String? _title;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(_title ?? l.portalConversations)),
      body: Column(
        children: [
          Expanded(
            child: LoadView<PortalConversationThread>(
              key: _view,
              load: () async {
                final t = await context.hub.portal.conversation(widget.id);
                if (mounted) setState(() => _title = t.conversation.title);
                return t;
              },
              emptyWhen: (t) => t.messages.isEmpty,
              emptyMessage: l.conversationEmpty,
              builder: (context, t, _) => ChatList(
                showAuthors: true,
                messages: [
                  for (final m in t.messages)
                    ChatMessage(
                      id: m.id,
                      mine: m.mine,
                      author: m.userName,
                      body: m.body,
                      at: _d(m.createdAt)?.toLocal(),
                    ),
                ],
              ),
            ),
          ),
          Composer(
            hint: l.conversationWrite,
            onSend: (body) async {
              final ok = await lynRun(
                context,
                () => context.hub.comments.post(
                  module: 'channel',
                  recordId: widget.id,
                  body: body,
                  idempotencyKey: const Uuid().v4(),
                ),
              );
              if (ok) await _view.currentState?.reload();
              return ok;
            },
          ),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts(this.rows);

  final List<(String, String?)> rows;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (label, value) in rows)
        if (value?.isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.s),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 128,
                  child: Text(label, style: context.text.bodySmall),
                ),
                Expanded(child: Text(value!, style: context.text.titleSmall)),
              ],
            ),
          ),
    ],
  );
}
