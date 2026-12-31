/// أفعال الأعمال على السجل: قرار الإجازة، الدفعة، إرسال العرض وقبوله، استلام
/// المشتريات، تسليم العهدة واسترجاعها. الأهلية من الخادم حيث يقولها، وحيث لا
/// نقطة أهلية تُعرض بحسب المرحلة ويحكم الخادم عند التنفيذ.
library;

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/writing.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/record_view.dart';
import '../workday/work_repository.dart';
import 'ref_picker.dart';

const _quoteDraft = {'مسودة', 'مراجعة داخلية', 'معتمد'};
const _quoteOpen = {'مُرسل', 'قيد التفاوض', 'اطُّلع عليه', 'طُلب تعديل'};
const _purchaseDue = {'معتمد', 'أُرسل للمورد'};

/// هل لهذا السجل أفعال أعمال في التطبيق؟
bool hasExtras(RecordView v) => switch (v.module) {
  'leaves' || 'fin' || 'assets' => true,
  'quotes' =>
    (v.schema?.can.e ?? false) &&
        (_quoteDraft.contains(v.status) || _quoteOpen.contains(v.status)),
  'purchases' => (v.schema?.can.e ?? false) && _purchaseDue.contains(v.status),
  _ => false,
};

class RecordExtras extends StatefulWidget {
  const RecordExtras({super.key, required this.v, required this.onChanged});

  final RecordView v;
  final Future<void> Function() onChanged;

  @override
  State<RecordExtras> createState() => _RecordExtrasState();
}

class _RecordExtrasState extends State<RecordExtras> {
  J? _can;

  String get _id => widget.v.rec.id;

  @override
  void initState() {
    super.initState();
    _ask();
  }

  @override
  void didUpdateWidget(RecordExtras old) {
    super.didUpdateWidget(old);
    if (old.v.rec != widget.v.rec) _ask();
  }

  Future<void> _ask() async {
    final x = context.hub.extras;
    try {
      final can = switch (widget.v.module) {
        'leaves' => await x.leaveDecision(_id),
        'fin' => await x.payOptions(_id),
        'assets' => await x.custodyAbilities(_id),
        _ => null,
      };
      if (mounted) setState(() => _can = can);
    } on ApiException {
      // لا أهلية تُقرأ (403/404) — لا فعل يُعرض.
      if (mounted) setState(() => _can = null);
    } on NetworkException {
      // بلا شبكة لا نعرض فعلاً لا نعرف أهليته.
      if (mounted) setState(() => _can = null);
    }
  }

  /// سبب الخادم لغياب الفعل، برمزه الآلي. `not_permitted` وما لا نعرفه صمت:
  /// من لا يملك الفعل لا يُحدَّث عنه.
  Widget _why(BuildContext context) {
    final l = context.l;
    final text = switch (_can?.s('reason')) {
      'already_decided' => l.whyLeaveDecided,
      'self_request' => l.whyLeaveSelf,
      'not_decider' => l.whyLeaveNotDecider,
      'settled' => l.whyPaySettled,
      'dead_state' => l.whyPayDead,
      'not_held' => l.whyCustodyNotHeld,
      _ => null,
    };
    return text == null
        ? const SizedBox.shrink()
        : NoticeBar(text, icon: LynIcons.info, tone: Tone.neutral);
  }

  Future<void> _do(Future<void> Function() op, String done) async {
    // فشل لا يُعرف مصيره (ضاع الرد): المتبقي والأهلية يُقرآن من جديد.
    await lynRun(context, op, done: done)
        ? await widget.onChanged()
        : await _ask();
  }

  @override
  Widget build(BuildContext context) => switch (widget.v.module) {
    'leaves' => _leave(context),
    'fin' => _pay(context),
    'assets' => _custody(context),
    'quotes' => _quote(context),
    'purchases' => _purchase(context),
    _ => const SizedBox.shrink(),
  };

  Widget _leave(BuildContext context) {
    final l = context.l;
    final can = _can;
    if (can == null || !can.b('can_decide')) return _why(context);
    return SignalBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HueText(l.approvalWaiting, context.text.titleLarge),
          const SizedBox(height: Gap.l),
          Row(
            children: [
              if (can.b('can_approve'))
                Expanded(
                  child: FilledButton(
                    style: _onSignal(context),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      _do(
                        () => context.hub.extras.decideLeave(_id, 'approve'),
                        l.approvalDecided,
                      );
                    },
                    child: Text(l.leaveApprove),
                  ),
                ),
              if (can.b('can_reject')) ...[
                const SizedBox(width: Gap.s),
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: context.lyn.onHot,
                    ),
                    onPressed: () async {
                      final why = await lynPrompt(
                        context,
                        title: l.leaveReject,
                        label: l.leaveReason,
                        action: l.leaveReject,
                        maxLines: 4,
                        maxLength: 500,
                      );
                      if (why != null && mounted) {
                        await _do(
                          () => context.hub.extras.decideLeave(
                            _id,
                            'reject',
                            why,
                          ),
                          l.approvalDecided,
                        );
                      }
                    },
                    child: Text(l.leaveReject),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  ButtonStyle _onSignal(BuildContext context) => FilledButton.styleFrom(
    backgroundColor: context.lyn.onHot,
    foregroundColor: context.lyn.hot,
  );

  Widget _pay(BuildContext context) {
    final l = context.l;
    final can = _can;
    if (can == null || !can.b('can_pay')) return _why(context);
    // محجوب عن دوره: لا يُقال «المتبقي» بلا رقم.
    final left = can.s('remaining');
    return HueHero(
      hue: Hue.azure,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (left != null) ...[
            HueText(
              l.payRemaining(
                '${cash(left, can.str('currency'))} ${can.str('currency')}',
              ),
              context.text.titleLarge,
            ),
            const SizedBox(height: Gap.l),
          ],
          FilledButton.icon(
            onPressed: () async {
              final body = await showModalBottomSheet<Map<String, dynamic>>(
                context: context,
                isScrollControlled: true,
                builder: (_) => _PaySheet(can),
              );
              if (body != null && mounted) {
                await _do(() => context.hub.extras.pay(_id, body), l.payDone);
              }
            },
            icon: const Icon(LynIcons.wallet, size: 18),
            label: Text(l.payTitle),
          ),
        ],
      ),
    );
  }

  Widget _custody(BuildContext context) {
    final l = context.l;
    final can = _can;
    if (can == null || !(can.b('can_handover') || can.b('can_recover'))) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (can.b('can_handover'))
          FilledButton.icon(
            onPressed: () async {
              final to = await pickRef(
                context,
                ref: 'users',
                title: l.custodyTo,
              );
              if (to == null || !context.mounted) return;
              if (!await lynConfirm(
                    context,
                    title: l.custodyHandover,
                    body: to.name,
                    action: l.actionConfirm,
                    cancel: l.actionCancel,
                  ) ||
                  !mounted) {
                return;
              }
              await _do(
                () => this.context.hub.extras.handover(_id, to.id, null),
                l.actionDone,
              );
            },
            icon: const Icon(LynIcons.handshake, size: 18),
            label: Text(l.custodyHandover),
          ),
        if (!can.b('can_recover')) ...[
          const SizedBox(height: Gap.s),
          _why(context),
        ],
        if (can.b('can_recover')) ...[
          const SizedBox(height: Gap.s),
          OutlinedButton.icon(
            onPressed: () async {
              if (await lynConfirm(
                    context,
                    title: l.custodyRecover,
                    body: widget.v.title,
                    action: l.custodyRecover,
                    cancel: l.actionCancel,
                  ) &&
                  mounted) {
                await _do(
                  () => this.context.hub.extras.recover(_id, null),
                  l.actionDone,
                );
              }
            },
            icon: const Icon(LynIcons.undo2, size: 18),
            label: Text(l.custodyRecover),
          ),
        ],
      ],
    );
  }

  Widget _quote(BuildContext context) {
    final l = context.l;
    final x = context.hub.extras;
    if (_quoteDraft.contains(widget.v.status)) {
      return FilledButton.icon(
        onPressed: () async {
          var escalated = false;
          if (await lynRun(context, () async {
            escalated = (await x.sendQuote(_id)).str('outcome') == 'escalated';
          })) {
            if (context.mounted) {
              lynToast(context, escalated ? l.quoteEscalated : l.quoteSent);
            }
            await widget.onChanged();
          }
        },
        icon: const Icon(LynIcons.send, size: 18),
        label: Text(l.quoteSend),
      );
    }
    if (!_quoteOpen.contains(widget.v.status)) return const SizedBox.shrink();
    return FilledButton.icon(
      onPressed: () async {
        if (await lynConfirm(
              context,
              title: l.quoteAccept,
              body: widget.v.title,
              action: l.actionConfirm,
              cancel: l.actionCancel,
            ) &&
            mounted) {
          await _do(() => x.acceptQuote(_id), l.quoteAccepted);
        }
      },
      icon: const Icon(LynIcons.handshake, size: 18),
      label: Text(l.quoteAccept),
    );
  }

  Widget _purchase(BuildContext context) {
    final l = context.l;
    if (!_purchaseDue.contains(widget.v.status)) return const SizedBox.shrink();
    return FilledButton.icon(
      onPressed: () async {
        if (await lynConfirm(
              context,
              title: l.purchaseReceive,
              body: widget.v.title,
              action: l.actionConfirm,
              cancel: l.actionCancel,
            ) &&
            mounted) {
          await _do(
            () => context.hub.extras.receivePurchase(_id),
            l.purchaseReceived,
          );
        }
      },
      icon: const Icon(LynIcons.packageCheck, size: 18),
      label: Text(l.purchaseReceive),
    );
  }
}

/// دفعة: المبلغ كبير، والمتبقي سقفه — مقارنة عشرية لا عائمة.
class _PaySheet extends StatefulWidget {
  const _PaySheet(this.o);

  final J o;

  @override
  State<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends State<_PaySheet> {
  /// حساب المستند كما هو: لا يُرسل `bankId` فيأخذه الخادم.
  static const _document = '';

  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(text: widget.o.str('remaining'));
  final _ref = TextEditingController();
  late final _banks = widget.o.l('banks');

  /// ما يُرسل لدفعة بلا حساب. خادم لا يسميه يرفضها، فلا خيار لها.
  late final _none = widget.o.s('no_bank_id');

  /// على المستند حساب لا يظهر لهذا القارئ، وترك الاختيار يعنيه.
  late final _hidden = widget.o.b('document_bank_unlisted');
  late final bool _choosing = _banks.isNotEmpty || _hidden;
  late String? _bank = _first();
  DateTime _day = DateTime.now();

  String? _first() {
    final own = widget.o.s('default_bank_id');
    if (_banks.any((b) => b.s('id') == own)) return own;
    return _hidden ? _document : _none;
  }

  @override
  void dispose() {
    _amount.dispose();
    _ref.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final left = widget.o.s('remaining');
    final options = [
      if (_hidden)
        (
          _document,
          widget.o.b('bank_hidden') ? l.payBankMaybe : l.payBankDocument,
        ),
      if (_none case final none?) (none, l.payBankNone),
      for (final b in _banks) (b.str('id'), b.str('name')),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Gap.l,
        0,
        Gap.l,
        Gap.l + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.payTitle, style: context.text.titleLarge),
                const SizedBox(height: Gap.l),
                TextFormField(
                  controller: _amount,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [latinDigits],
                  textDirection: TextDirection.ltr,
                  // الرقم تحت عنوانه لا ملاصقاً لعملته.
                  textAlign: Directionality.of(context) == TextDirection.rtl
                      ? TextAlign.right
                      : TextAlign.left,
                  style: context.text.headlineMedium,
                  decoration: InputDecoration(
                    labelText: l.payAmount,
                    suffixText: widget.o.str('currency'),
                    helperText: left == null ? null : l.payRemaining(left),
                  ),
                  validator: (t) {
                    final n = Decimal.tryParse(t?.trim() ?? '');
                    if (n == null || n <= Decimal.zero) return l.payInvalid;
                    final cap = Decimal.tryParse(left ?? '');
                    return cap != null && n > cap ? l.payTooMuch : null;
                  },
                ),
                if (_choosing) ...[
                  const SizedBox(height: Gap.m),
                  DropdownButtonFormField<String>(
                    initialValue: _bank,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l.payBank,
                      helperText: _bank != null && _bank == _none
                          ? l.payBankNoneHint
                          : null,
                    ),
                    items: [
                      for (final (value, name) in options)
                        DropdownMenuItem(value: value, child: Text(name)),
                    ],
                    // القائمة تلف الاسم الطويل كاملاً، والخانة تقول إنه أطول.
                    itemHeight: null,
                    selectedItemBuilder: (_) => [
                      for (final o in options)
                        Text(
                          o.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                    onChanged: (v) => setState(() => _bank = v),
                  ),
                  if (_bank == _document) ...[
                    const SizedBox(height: Gap.s),
                    NoticeBar(
                      widget.o.b('bank_hidden')
                          ? l.payBankMasked
                          : l.payBankHidden,
                    ),
                  ],
                ],
                const SizedBox(height: Gap.m),
                OutlinedButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _day,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setState(() => _day = d);
                  },
                  icon: const Icon(LynIcons.calendarDays, size: 18),
                  label: Text('${l.payDate}: ${context.date(_day)}'),
                ),
                const SizedBox(height: Gap.m),
                TextFormField(
                  controller: _ref,
                  inputFormatters: const [ServerLimit(200)],
                  buildCounter: limitCounter(_ref, 200),
                  decoration: InputDecoration(labelText: l.payRef),
                ),
                const SizedBox(height: Gap.s),
                FilledButton(
                  onPressed: () {
                    if (!_form.currentState!.validate()) return;
                    Navigator.pop(context, {
                      'amount': _amount.text.trim(),
                      if (_choosing && _bank != _document) 'bankId': ?_bank,
                      'payDate': WorkRepository.ymd(_day),
                      if (_ref.text.trim().isNotEmpty)
                        'payRef': _ref.text.trim(),
                    });
                  },
                  child: Text(l.payTitle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
