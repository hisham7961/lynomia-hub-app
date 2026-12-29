/// الاعتمادات (§54) — كل طلب ورقة قرار: ما المطلوب، كم، ممن، ومتى. القرار
/// يُختم على الورقة نفسها، والتصعيد والتقادم صريحان.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/api/api_envelope.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/step_up_flow.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/record_view.dart' show groupNum;
import 'approval_repository.dart';

String? _money(ApprovalCard a) => a.amount == null
    ? null
    : '${groupNum(a.amount!, trim: true)} ${a.currency ?? ''}'.trim();

int? _daysTo(String? due) {
  final d = DateTime.tryParse(due ?? '');
  return d == null
      ? null
      : DateUtils.dateOnly(d)
            .difference(DateUtils.dateOnly(DateTime.now()))
            .inDays;
}

class ApprovalsScreen extends StatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen> {
  final _more = <ApprovalCard>[];
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.approvalsTitle)),
      body: LoadView<ListPage<ApprovalCard>>(
        load: () async {
          final p = await context.hub.approvals.pending();
          _more.clear();
          _page = 1;
          return p;
        },
        emptyWhen: (p) => p.items.isEmpty,
        emptyMessage: l.approvalsEmpty,
        emptyArt: ArtKind.clear,
        builder: (context, first, reload) {
          final cards = [...first.items, ..._more];
          return LynList(
            children: [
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
                  onPressed: () => lynRun(context, () async {
                    final p = await this.context.hub.approvals.pending(
                      page: ++_page,
                    );
                    if (mounted) setState(() => _more.addAll(p.items));
                  }),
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
    final money = _money(a);
    final days = _daysTo(a.due);
    return Paper(
      hue: Hue.violet,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 28),
            child: Text(
              [
                ?a.type,
                if (a.requestedBy != null)
                  context.l.approvalRequested(a.requestedBy!),
              ].join(' · '),
              style: context.text.bodySmall,
            ),
          ),
          const SizedBox(height: Gap.xs),
          Text(
            a.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleMedium,
          ),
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

class ApprovalDetailScreen extends StatefulWidget {
  const ApprovalDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<ApprovalDetailScreen> createState() => _ApprovalDetailScreenState();
}

class _ApprovalDetailScreenState extends State<ApprovalDetailScreen> {
  final _view = GlobalKey<LoadViewState<ApprovalCard>>();
  bool _deciding = false;

  /// القرار الذي سجله الخادم الآن — يُختم على الورقة.
  bool? _decided;

  /// مفتاح ثابت للقرار الواحد — إعادة المحاولة لا تحسم مرتين (§58).
  String _decisionKey = const Uuid().v4();

  Future<void> _decide(bool approve) async {
    final l = context.l;
    final c = context.hub;
    String? note;
    if (!approve) {
      note = await lynPrompt(
        context,
        title: l.actionReject,
        label: l.approvalRejectReason,
        action: l.actionReject,
        maxLines: 4,
        required: false,
      );
      if (note == null || !mounted) return;
    }
    setState(() => _deciding = true);
    try {
      await runWithStepUp(
        context,
        () => c.approvals.decide(
          widget.id,
          approve: approve,
          note: note,
          idempotencyKey: _decisionKey,
        ),
      );
      if (!mounted) return;
      _decisionKey = const Uuid().v4();
      HapticFeedback.mediumImpact();
      setState(() => _decided = approve);
      await _view.currentState?.reload();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == ApiErrorCode.versionConflict) {
        // الطلب تقادم — السجل تغير بعد التقديم (§54): تحديث ثم قرار جديد.
        _decisionKey = const Uuid().v4();
        lynToast(context, l.approvalStale, error: true);
        await _view.currentState?.reload();
      } else {
        lynToast(context, describeError(context, e), error: true);
      }
    } on NetworkException catch (e) {
      if (mounted) lynToast(context, describeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _deciding = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l.approvalsTitle)),
    body: LoadView<ApprovalCard>(
      key: _view,
      load: () => context.hub.approvals.show(widget.id),
      builder: (context, a, _) => LynList(children: [_sheet(context, a)]),
    ),
  );

  Widget _sheet(BuildContext context, ApprovalCard a) {
    final l = context.l;
    final money = _money(a);
    final due = DateTime.tryParse(a.due ?? '');
    final at = DateTime.tryParse(a.createdAt ?? '')?.toLocal();
    // الختم من حال الخادم؛ والقرار الذي سُجل الآن يغني حتى يصل التحديث.
    final ok = _decided ?? (a.status == 'معتمد' ? true : null);
    final no = _decided == false || a.status == 'مرفوض';
    return Paper(
      hue: Hue.violet,
      padding: const EdgeInsets.all(Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(a.type ?? '', style: context.text.bodySmall),
          const SizedBox(height: Gap.xs),
          Text(a.title, style: context.text.headlineSmall),
          if (money != null) ...[
            const SizedBox(height: Gap.xl),
            Text(money, style: context.text.displaySmall),
          ],
          if (a.requestedBy != null || at != null) ...[
            const SizedBox(height: Gap.xl),
            Row(
              children: [
                if (a.requestedBy != null) ...[
                  LynAvatar(a.requestedBy!, size: 44),
                  const SizedBox(width: Gap.m),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (a.requestedBy != null)
                        Text(
                          l.approvalRequested(a.requestedBy!),
                          style: context.text.titleSmall,
                        ),
                      if (at != null)
                        Text(
                          '${l.approvalSubmitted} ${context.ago(at)}',
                          style: context.text.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (a.reason?.isNotEmpty ?? false) ...[
            const SizedBox(height: Gap.xl),
            Text(l.approvalReason, style: context.text.bodySmall),
            const SizedBox(height: Gap.xs),
            Text(
              a.reason!,
              style: context.text.bodyLarge!.copyWith(height: 1.8),
            ),
          ],
          if (due != null && at != null) ...[
            const SizedBox(height: Gap.xl),
            DateLine(
              from: at,
              to: due,
              fromLabel: context.date(at),
              toLabel: context.date(due),
              note: context.days(_daysTo(a.due)!),
              hue: Hue.violet,
            ),
          ],
          if (a.op != null) ...[
            const SizedBox(height: Gap.l),
            NoticeBar(
              a.op == 'd' ? l.approvalDeleteOp : l.approvalEditOp,
              tone: a.op == 'd' ? Tone.bad : Tone.neutral,
              icon: a.op == 'd' ? LynIcons.trash2 : LynIcons.pencil,
            ),
          ],
          if (a.target != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.push(a.target!.routePath),
                icon: const Icon(LynIcons.externalLink, size: 18),
                label: Text(l.approvalOpenTarget),
              ),
            ),
          const SizedBox(height: Gap.xl),
          if (ok == true || no)
            Center(
              child: Stamp(
                no ? l.approvalStampNo : l.approvalStampOk,
                tone: no ? Tone.bad : Tone.ok,
                note: _decided != null
                    ? context.date(DateTime.now())
                    : switch (DateTime.tryParse(a.decidedAt ?? '')) {
                        final DateTime d => context.date(d.toLocal()),
                        _ => null,
                      },
              ),
            )
          else if (a.canDecide)
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: FilledButton.icon(
                    onPressed: _deciding ? null : () => _decide(true),
                    icon: const Icon(LynIcons.stamp, size: 20),
                    label: Text(l.actionApprove),
                  ),
                ),
                const SizedBox(width: Gap.m),
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: _deciding ? null : () => _decide(false),
                    child: Text(l.actionReject),
                  ),
                ),
              ],
            )
          else ...[
            StatusPill(a.status),
            const SizedBox(height: Gap.s),
            Text(l.approvalNoTurn, style: context.text.bodySmall),
          ],
        ],
      ),
    );
  }
}
