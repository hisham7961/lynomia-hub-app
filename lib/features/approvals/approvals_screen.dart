/// الاعتمادات (§54) — ما ينتظر قراري، وما قدمته أنا ومن ينتظره. كل طلب ورقة:
/// ما المطلوب، كم، ومتى.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_envelope.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../ops/company_parts.dart' show serverText;
import 'approval_parts.dart';
import 'approval_repository.dart';

typedef _Queues = ({
  ListPage<ApprovalCard> queue,
  ListPage<ApprovalCard>? mine,
  bool mineFailed,
});

class ApprovalsScreen extends StatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen> {
  final _more = <ApprovalCard>[];
  int _page = 1;

  /// قائمة تبدلت أو حُدثت: صفحة طُلبت قبلها لا تُلحق بها.
  int _gen = 0;

  /// القائمة التي تُطلب صفحتها الآن: لمستان لا تكرران الصفحة.
  int? _asking;

  /// ما اختاره القارئ، وقبل أن يختار: الطابور، أو طلباته إن خلا الطابور.
  bool? _mine;

  Future<_Queues> _load() async {
    final repo = context.hub.approvals;
    final queue = repo.pending();
    // قائمتي إضافة: فشلها لا يحجب ما ينتظر قراري، ويُقال فلا يُظن خلوها.
    var failed = false;
    final mine = repo.mine().then<ListPage<ApprovalCard>?>(
      (p) => p,
      onError: (Object e) {
        if (e is! ApiException && e is! NetworkException) throw e;
        failed = true;
        return null;
      },
    )..ignore();
    final q = await queue, own = await mine;
    return (queue: q, mine: own, mineFailed: failed);
  }

  void _fresh() {
    _gen++;
    _more.clear();
    _page = 1;
  }

  Future<void> _next(bool mine) async {
    if (_asking == _gen) return;
    final next = _page + 1, gen = _asking = _gen;
    final repo = context.hub.approvals;
    await lynRun(context, () async {
      final p = mine
          ? await repo.mine(page: next)
          : await repo.pending(page: next);
      if (!mounted || p == null || gen != _gen) return;
      setState(() {
        _page = next;
        _more.addAll(p.items);
      });
    });
    if (_asking == gen) _asking = null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.approvalsTitle)),
      body: LoadView<_Queues>(
        load: _load,
        onShown: (_) => _fresh(),
        emptyWhen: (r) =>
            r.mine == null && !r.mineFailed && r.queue.items.isEmpty,
        emptyMessage: l.approvalsEmpty,
        emptyArt: ArtKind.clear,
        builder: (context, r, reload) {
          final mine =
              r.mine != null &&
              (_mine ?? (r.queue.total == 0 && r.mine!.total > 0));
          final first = mine ? r.mine! : r.queue;
          final cards = [...first.items, ..._more];
          return LynList(
            children: [
              if (r.mineFailed)
                NoticeBar(
                  l.approvalMineFailed,
                  action: l.actionRetry,
                  onAction: reload,
                ),
              if (r.mine case final own?) ...[
                Segmented<bool>(
                  items: [
                    (false, l.approvalTabQueue(r.queue.total)),
                    (true, l.approvalTabMine(own.total)),
                  ],
                  value: mine,
                  onChanged: (v) => setState(() {
                    _mine = v;
                    _fresh();
                  }),
                ),
                const SizedBox(height: Gap.l),
              ],
              if (cards.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.xxl),
                  child: EmptyView(
                    message: mine ? l.approvalMineEmpty : l.approvalsEmpty,
                    art: ArtKind.clear,
                  ),
                ),
              if (cards.isNotEmpty && r.mine == null) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CountUp(first.total, style: context.text.displayMedium),
                    const SizedBox(width: Gap.m),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        l.approvalWaiting,
                        style: context.text.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.l),
              ],
              AutoGrid(
                children: [
                  for (final a in cards)
                    _Card(
                      a,
                      onTap: () async {
                        await context.push('/approvals/${a.id}');
                        await reload();
                      },
                    ),
                ],
              ),
              if (cards.length < first.total) ...[
                const SizedBox(height: Gap.l),
                OutlinedButton(
                  onPressed: () => _next(mine),
                  child: Text(l.loadMore),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(this.a, {required this.onTap});

  final ApprovalCard a;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final money = approvalMoney(a);
    final days = daysTo(a.due);
    final ends = DateTime.tryParse(a.expiresAt ?? '')?.toLocal();
    return Paper(
      hue: Hue.violet,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (a.type != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 28),
              child: Text(a.type!, style: context.text.bodySmall),
            ),
          const SizedBox(height: Gap.xs),
          Text(
            a.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleMedium,
          ),
          if (a.waitingOn != null ||
              ends != null ||
              a.masked.contains('amount')) ...[
            const SizedBox(height: Gap.s),
            if (a.masked.contains('amount'))
              IconLine(LynIcons.lock, l.approvalAmountHidden),
            if (a.waitingOn != null)
              IconLine(
                LynIcons.circleDot,
                l.approvalTurnAt(serverText(context, a.waitingOn!)),
              ),
            if (ends != null)
              IconLine(LynIcons.timer, l.approvalExpires(context.date(ends))),
          ],
          const SizedBox(height: Gap.l),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(money ?? '', style: context.text.headlineSmall),
              ),
              if (days != null)
                StatusPill(
                  context.days(days),
                  hue: days < 0
                      ? Hue.coral
                      : days <= 2
                      ? Hue.amber
                      : Hue.graphite,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
