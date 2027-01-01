/// ورقة الطلب (§54): ما المطلوب ومن طلبه، وما سيتغير باعتماده، وعند من الدور.
/// القرار يُختم على الورقة نفسها، وكل منع يُقال بسببه كما كتبه الخادم.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/step_up_flow.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/viz.dart';
import '../../design/widgets.dart';
import '../ops/company_parts.dart' show dayText, serverText;
import 'approval_parts.dart';
import 'approval_repository.dart';

class ApprovalDetailScreen extends StatefulWidget {
  const ApprovalDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<ApprovalDetailScreen> createState() => _ApprovalDetailScreenState();
}

class _ApprovalDetailScreenState extends State<ApprovalDetailScreen> {
  final _view = GlobalKey<LoadViewState<ApprovalSheet>>();
  bool _busy = false;

  /// القرار الذي سجله الخادم الآن — يُختم على الورقة.
  bool? _decided;

  /// وافق القارئ على خطوته وانتقل الدور: الطلب لم يُعتمد بعد.
  bool _stepTaken = false;

  /// سبب كُتب ولم يصل: يعود إلى خانته في المحاولة التالية.
  final _kept = <String, String>{};

  /// الورقة كما هي الآن عند الخادم تغلب ما سُجل هنا قبلها: قد يكون غيره أعاد
  /// فتح الطلب. وكل قرار يتبعه سؤال جديد، فما طُلب قبله لا يصل إلى هنا.
  void _shown(ApprovalSheet? a) {
    if (a == null) return;
    _decided = null;
    if (a.canDecide) _stepTaken = false;
  }

  /// خطوة على الطلب: مرة واحدة، والورقة تُقرأ من جديد حين يقول الخادم إن الحال
  /// غير ما كان معروضاً.
  Future<ApprovalDecision?> _run(Future<ApprovalDecision> Function() op) async {
    if (_busy) return null;
    setState(() => _busy = true);
    try {
      final r = await runWithStepUp(context, op);
      if (mounted) HapticFeedback.mediumImpact();
      return r;
    } on ApiException catch (e) {
      if (!mounted) return null;
      lynToast(context, _why(e), error: true);
      if (const {
        ApiErrorCode.versionConflict,
        ApiErrorCode.businessRuleViolation,
        ApiErrorCode.forbidden,
      }.contains(e.code)) {
        await _view.currentState?.reload();
      }
    } on NetworkException catch (e) {
      if (mounted) lynToast(context, describeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    return null;
  }

  /// السبب المسمى جملته من الخادم أدق من أي جملة عامة هنا.
  String _why(ApiException e) => e.details['reason'] != null && e.message != ''
      ? serverText(context, e.message)
      : e.code == ApiErrorCode.versionConflict
      ? context.l.approvalStale
      : describeError(context, e);

  Future<void> _approve(ApprovalSheet a) async {
    final l = context.l;
    if (a.insteadOf case final who?) {
      if (!await lynConfirm(
            context,
            title: l.approvalInsteadTitle(who),
            body: l.approvalInsteadBody,
            action: l.approvalInsteadAction,
            cancel: l.actionCancel,
          ) ||
          !mounted) {
        return;
      }
    }
    final repo = context.hub.approvals;
    final r = await _run(
      () => repo.decide(widget.id, approve: true, seen: a.seen),
    );
    if (r == null || !mounted) return;
    setState(() {
      _stepTaken = r.stepOnly;
      // رد محفوظ بلا رمز لا يقول أاعتُمد أم سُجلت خطوة: تقوله القراءة.
      _decided = r.stepOnly || r.code.isEmpty ? null : true;
    });
    // ما كُتب وما لم يُكتب بجملة الخادم: «معتمد» وحدها لا تقوله.
    if (!r.stepOnly && r.message.isNotEmpty) {
      lynToast(context, serverText(context, r.message));
    }
    await _view.currentState?.reload();
  }

  Future<void> _reject(ApprovalSheet a) async {
    final l = context.l;
    final note = await lynPrompt(
      context,
      title: l.actionReject,
      label: l.approvalRejectReason,
      action: l.actionReject,
      initial: _kept['reject'],
      maxLines: 4,
      maxLength: 2000,
      required: false,
    );
    if (note == null || !mounted) return;
    _kept['reject'] = note;
    final repo = context.hub.approvals;
    final r = await _run(
      () => repo.decide(widget.id, approve: false, note: note, seen: a.seen),
    );
    if (r == null || !mounted) return;
    _kept.remove('reject');
    setState(() => _decided = false);
    await _view.currentState?.reload();
  }

  Future<void> _withdraw() async {
    final l = context.l;
    final note = await lynPrompt(
      context,
      title: l.approvalWithdraw,
      label: l.approvalWithdrawNote,
      action: l.approvalWithdraw,
      initial: _kept['withdraw'],
      maxLines: 3,
      maxLength: 500,
      required: false,
    );
    if (note == null || !mounted) return;
    _kept['withdraw'] = note;
    final repo = context.hub.approvals;
    if (await _run(
              () => repo.withdraw(widget.id, note.isEmpty ? null : note),
            ) ==
            null ||
        !mounted) {
      return;
    }
    _kept.remove('withdraw');
    lynToast(context, l.approvalWithdrawn);
    await _view.currentState?.reload();
  }

  Future<void> _takeBack(String title) async {
    final l = context.l;
    final why = await lynPrompt(
      context,
      title: title,
      label: l.approvalTakeBackWhy,
      action: title,
      initial: _kept['back'],
      maxLines: 3,
      maxLength: 2000,
      minLength: 3,
      helper: l.approvalTakeBackMin,
    );
    if (why == null || !mounted) return;
    _kept['back'] = why;
    final repo = context.hub.approvals;
    if (await _run(() => repo.takeBack(widget.id, why)) == null || !mounted) {
      return;
    }
    _kept.remove('back');
    setState(() {
      _decided = null;
      _stepTaken = false;
    });
    lynToast(context, l.approvalTakenBack);
    await _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: BarTitle(context.l.approvalsTitle)),
    body: LoadView<ApprovalSheet>(
      key: _view,
      load: () => context.hub.approvals.show(widget.id),
      onShown: _shown,
      builder: (context, a, _) => LynList(
        children: [
          if (_mine(a))
            NoticeBar(
              switch (a.chain.s('turn_name')) {
                final who? => context.l.approvalStepTaken(who),
                _ => context.l.approvalStepTakenOn,
              },
              tone: Tone.ok,
              icon: LynIcons.circleCheck,
            ),
          _Request(a, decided: _decided),
          _Changes(a.j),
          if (a.ordered) _Chain(a.chain),
          _decision(context, a),
          _History(a.j.l('history')),
        ],
      ),
    ),
  );

  /// خطوة القارئ تمت والطلب ينتظر غيره: الآن، أو حين يعود إلى الورقة.
  bool _mine(ApprovalSheet a) =>
      a.ordered &&
      a.card.decidedAt == null &&
      (_stepTaken || a.j.b('can_take_back'));

  /// ما يفعله القارئ هنا، أو لماذا لا يفعله.
  Widget _decision(BuildContext context, ApprovalSheet a) {
    final l = context.l;
    final settled = _decided != null || a.j.has('closed');
    // خطوته كُتبت، ولو تعذرت القراءة بعدها وبقي المعروض ما قبلها.
    final approve = !settled && !_stepTaken && a.canDecide;
    final reject = !settled && a.canReject;
    final back = a.j.b('can_take_back');
    final stepBack = back && a.card.decidedAt == null;
    final backTitle = stepBack ? l.approvalTakeBackStep : l.approvalTakeBack;
    final open = !settled && a.card.decidedAt == null && a.verdict == null;
    final blocked = open && !_mine(a) ? a.blocked : null;
    final parts = <Widget>[
      if (blocked != null)
        NoticeBar(
          serverText(context, blocked),
          tone: Tone.neutral,
          icon: LynIcons.lock,
        ),
      if (approve && a.insteadOf != null)
        NoticeBar(l.approvalInsteadOf(a.insteadOf!), icon: LynIcons.users),
      if (approve || reject)
        Row(
          children: [
            if (approve) ...[
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _approve(a),
                  icon: const Icon(LynIcons.stamp, size: 20),
                  label: Text(l.actionApprove),
                ),
              ),
              const SizedBox(width: Gap.m),
            ],
            if (reject)
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _reject(a),
                  child: Text(l.actionReject),
                ),
              ),
          ],
        )
      else if (open && blocked == null && !a.j.b('can_withdraw') && !_mine(a))
        Text(l.approvalNoTurn, style: context.text.bodySmall),
      if (a.j.b('can_withdraw') && !settled)
        OutlinedButton.icon(
          onPressed: _busy ? null : _withdraw,
          icon: const Icon(LynIcons.undo2, size: 18),
          label: Text(l.approvalWithdraw),
        ),
      if (back)
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _takeBack(backTitle),
          icon: const Icon(LynIcons.undo2, size: 18),
          label: Text(backTitle),
        ),
      if (a.j.s('take_back_blocked') case final why?)
        IconLine(LynIcons.info, serverText(context, why)),
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.s,
        children: parts,
      ),
    );
  }
}

/// ما المطلوب ومن طلبه ولماذا، والختم إن حُسم أو أُغلق.
class _Request extends StatelessWidget {
  const _Request(this.sheet, {required this.decided});

  final ApprovalSheet sheet;
  final bool? decided;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final a = sheet.card;
    final who = sheet.requester;
    final money = approvalMoney(a);
    final due = DateTime.tryParse(a.due ?? '');
    final ends = DateTime.tryParse(a.expiresAt ?? '')?.toLocal();
    final at = DateTime.tryParse(a.createdAt ?? '')?.toLocal();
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
          if (a.masked.isNotEmpty) ...[
            const SizedBox(height: Gap.m),
            IconLine(
              LynIcons.lock,
              a.masked.contains('amount')
                  ? l.approvalAmountHidden
                  : l.approvalMasked,
            ),
          ],
          if (who != null || at != null) ...[
            const SizedBox(height: Gap.xl),
            Row(
              children: [
                if (who != null) ...[
                  LynAvatar(who, size: 44),
                  const SizedBox(width: Gap.m),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (who != null)
                        Text(
                          l.approvalRequested(who),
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
              note: context.days(daysTo(a.due)!),
              hue: Hue.violet,
            ),
          ],
          if (ends != null) ...[
            const SizedBox(height: Gap.m),
            IconLine(LynIcons.timer, l.approvalExpires(context.date(ends))),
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
          ..._stamp(context),
        ],
      ),
    );
  }

  /// الختم من حال الخادم، والقرار الذي سُجل الآن يغني حتى يصل التحديث.
  List<Widget> _stamp(BuildContext context) {
    final l = context.l;
    final j = sheet.j, closed = sheet.j.o('closed');
    final verdict = decided ?? sheet.verdict;
    final no = verdict == false, ok = verdict == true;
    final shut = decided == null && j.has('closed');
    if (!no && !ok && !shut) return const [];
    final at = decided != null
        ? DateTime.now()
        : (shut ? closed.at('at') : j.at('decided_at'));
    final note = shut ? closed.s('note') : j.s('decision_note');
    return [
      const SizedBox(height: Gap.xl),
      Center(
        child: Stamp(
          shut
              ? switch (closed.str('as')) {
                  'withdrawn' => l.approvalClosedWithdrawn,
                  'superseded' => l.approvalClosedReplaced,
                  'expired' => l.approvalClosedExpired,
                  _ => closed.str('label'),
                }
              : no
              ? l.approvalStampNo
              : l.approvalStampOk,
          tone: shut
              ? Tone.neutral
              : no
              ? Tone.bad
              : Tone.ok,
          note: at == null ? null : context.date(at),
        ),
      ),
      if (note != null) ...[
        const SizedBox(height: Gap.l),
        Text(note, textAlign: TextAlign.center, style: context.text.bodyMedium),
      ],
      if (shut)
        if (closed.s('superseded_by') case final newer?)
          Center(
            child: TextButton(
              onPressed: () => context.push('/approvals/$newer'),
              child: Text(l.approvalNewer),
            ),
          ),
    ];
  }
}

/// ما سيتغير إن اعتُمد: الآن وما يصير، وما لن يُكتب باعتماد هذا القارئ ولماذا.
class _Changes extends StatelessWidget {
  const _Changes(this.j);

  final J j;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final rows = j.l('changes');
    final hidden = j.i('hidden_changes');
    if (rows.isEmpty && hidden == 0) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.approvalChanges),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, r) in rows.indexed) ...[
                if (i > 0) const Divider(height: Gap.xl),
                Text(r.str('label'), style: context.text.titleSmall),
                const SizedBox(height: Gap.xs),
                _side(context, l.approvalNow, r.str('current')),
                _side(context, l.approvalAfter, r.str('requested'), to: true),
                if (r.s('why') case final why?)
                  IconLine(
                    LynIcons.lock,
                    serverText(context, why),
                    tone: Tone.warn,
                  ),
              ],
              if (hidden > 0) ...[
                if (rows.isNotEmpty) const Divider(height: Gap.xl),
                IconLine(LynIcons.lock, l.approvalHiddenChanges(hidden)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _side(
    BuildContext context,
    String name,
    String value, {
    bool to = false,
  }) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(52),
            child: Text(name, style: context.text.bodySmall),
          ),
          Expanded(
            child: Text(
              RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)
                  ? dayText(context, value)
                  : serverText(context, value),
              style: to
                  ? context.text.titleSmall
                  : context.text.bodyMedium!.copyWith(
                      color: context.lyn.inkSoft,
                    ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// السلسلة بالترتيب: من وافق، وعند من الدور، ومن بعده.
class _Chain extends StatelessWidget {
  const _Chain(this.chain);

  final J chain;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final me = context.hub.account.user?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.approvalChain),
        Panel(
          child: ThreadView([
            for (final s in chain.l('steps'))
              ThreadNode(
                title: s.str('user_id') == me
                    ? '${s.str('name')} · ${l.approvalStepYou}'
                    : s.str('name'),
                note: _said(context, s),
                icon: switch (s.str('state')) {
                  'done' => LynIcons.check,
                  'now' => LynIcons.stamp,
                  'refused' => LynIcons.close,
                  _ => null,
                },
                tone: switch (s.str('state')) {
                  'done' => Tone.ok,
                  'refused' => Tone.bad,
                  _ => Tone.neutral,
                },
                current: s.str('state') == 'now',
              ),
          ]),
        ),
      ],
    );
  }

  String _said(BuildContext context, J s) {
    final l = context.l;
    final by = s.s('by');
    final at = s.at('at');
    return [
      switch (s.str('state')) {
        'done' => by == null ? l.approvalStepDone : l.approvalStepBy(by),
        'now' => s.b('able') ? l.approvalStepNow : l.approvalStepUnable,
        'wait' => l.approvalStepWait,
        'refused' => by == null ? l.approvalStepNo : l.approvalStepNoBy(by),
        'closed' => l.approvalStepClosed,
        // حال لم يعرفها هذا الإصدار: لا يُقال عنها شيء.
        _ => '',
      },
      if (at != null) context.ago(at),
    ].where((t) => t.isNotEmpty).join(' · ');
  }
}

/// سيرة الطلب: قُدم، عُدل، حُسم، سُحب — وكل محاولة رُدت وسببها.
class _History extends StatefulWidget {
  const _History(this.events);

  final List<J> events;

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  static const _last = 4;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final all = widget.events;
    if (all.isEmpty) return const SizedBox.shrink();
    final l = context.l;
    final shown = _all || all.length <= _last + 1
        ? all
        : all.sublist(all.length - _last);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.approvalHistory),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (shown.length < all.length)
                TextButton(
                  onPressed: () => setState(() => _all = true),
                  child: Text(l.approvalHistoryAll(all.length)),
                ),
              ThreadView([
                for (final e in shown)
                  ThreadNode(
                    title: e.str('label'),
                    note: [
                      [?e.s('by'), context.ago(e.at('at'))].join(' · '),
                      ?e.s('note'),
                    ].join('\n'),
                    icon: switch (e.str('action')) {
                      'requested' => LynIcons.send,
                      'amended' => LynIcons.pencil,
                      'approved' || 'step' => LynIcons.check,
                      'rejected' => LynIcons.close,
                      'withdrawn' || 'taken_back' => LynIcons.undo2,
                      'expired' => LynIcons.timer,
                      'refused' => LynIcons.ban,
                      'reopened' => LynIcons.refreshCw,
                      'rerouted' => LynIcons.gitBranch,
                      _ => null,
                    },
                    tone: switch (e.str('action')) {
                      'approved' || 'step' => Tone.ok,
                      'rejected' => Tone.bad,
                      _ => Tone.neutral,
                    },
                  ),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}
