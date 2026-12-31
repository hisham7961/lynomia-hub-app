/// الملف القانوني في صفحة السجل: كلفة القضية ومواعيدها، واعتماد المحضر وأرباحه،
/// والرد على المراسلة، وكيان الشركة، والسرية المهنية للورقة.
/// ويغيب كله لمن لا يصله القسم، ولخادم أقدم منه.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../ops/company_parts.dart';
import 'law_forms.dart' show ownerOptions;
import 'law_parts.dart';

class LawPanel extends StatefulWidget {
  const LawPanel(
    this.module,
    this.id, {
    super.key,
    this.of,
    this.behind,
    this.onChanged,
  });

  static const modules = {'cases', 'acts', 'letters', 'companies', 'files'};

  final String module, id;

  /// السجل كما قُرئ: نسخة جديدة منه تعني قراءة جديدة هنا.
  final Object? of;

  /// لِمَ لم يُقرأ السجل بعد آخر تغيير: لا قرار على ما كان فيه.
  final Object? behind;

  /// السجل نفسه يتغير بالفعل (حاله، تاريخ اعتماده): يُقرأ من جديد.
  final VoidCallback? onChanged;

  @override
  State<LawPanel> createState() => _LawPanelState();
}

class _LawPanelState extends State<LawPanel> with ActsOnce {
  J? _d;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(LawPanel old) {
    super.didUpdateWidget(old);
    if (identical(old.of, widget.of)) return;
    // لا زر حي على ما قبل التعديل حتى يُقرأ ما بعده.
    _reading = true;
    _load();
  }

  /// السجل تغيّر ولم يُقرأ هنا بعد. وليس [busy]: ما فُتح من ورقة يمضي في سبيله.
  bool _reading = false;

  bool get _locked => busy || _reading;

  /// رقم القراءة: متأخرة سبقتها أخرى لا تعيد زراً حُسم طلبه.
  int _gen = 0;

  /// آخر قراءة بدأت: من تجاوزته غيره ينتظرها.
  Future<void> _last = Future.value();

  Future<void> _load() => _last = _read();

  Future<void> _read() async {
    final gen = ++_gen;
    final law = context.hub.law;
    try {
      final d = await switch (widget.module) {
        'cases' => law.lawsuit(widget.id),
        'acts' => law.minute(widget.id),
        'letters' => law.letter(widget.id),
        'files' => law.paper('document', widget.id),
        _ => law.company(widget.id),
      };
      if (!mounted) return;
      if (gen != _gen) return await _last;
      setState(() {
        _d = d;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (gen != _gen) return await _last;
      // القسم مطفأ أو محجوب، أو خادم لا يعرفه: لا شيء يُقال.
      final none =
          e.code == ApiErrorCode.forbidden ||
          e.code == ApiErrorCode.resourceNotFound;
      setState(() {
        _d = null;
        _error = none ? null : e;
      });
    } on NetworkException catch (e) {
      // قرار على ما لم يُقرأ من جديد لا يُعرض: قد يكون حُسم.
      if (!mounted) return;
      if (gen != _gen) return await _last;
      setState(() {
        _d = null;
        _error = e;
      });
    } finally {
      if (mounted && gen == _gen && _reading) {
        setState(() => _reading = false);
      }
    }
  }

  @override
  Future<void> reread() async {
    await _load();
    widget.onChanged?.call();
  }

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) await _load();
  }

  Future<J> _decide(String what, [Map<String, dynamic>? body]) =>
      context.hub.law.decide(widget.id, what, body);

  @override
  Widget build(BuildContext context) {
    final d = _d;
    // من لا قسم له هنا لا يُقال له إن ملفه تعذّر.
    final behind = d == null && _error == null ? null : widget.behind;
    if (behind ?? _error case final e?) {
      return Padding(
        padding: const EdgeInsets.only(top: Gap.m),
        child: NoticeBar(
          context.l.lawPanelFailed(describeError(context, e)),
          tone: Tone.warn,
          action: context.l.actionRetry,
          onAction: behind == null ? _load : widget.onChanged,
        ),
      );
    }
    if (d == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (widget.module) {
        'cases' => _case(context, d),
        'acts' => _act(context, d),
        'letters' => _letter(context, d),
        'files' => _paper(context, d),
        _ => _company(context, d),
      },
    );
  }

  List<Widget> _dates(BuildContext context, J d) => [
    if (d.l('near').isNotEmpty) ...[
      SectionHead(context.l.lawNear),
      Panel.rows([for (final x in d.l('near')) LawDateRow(x, here: widget.id)]),
    ],
    if (d.b('near_hidden')) Said(context.l.lawNearHidden, small: true),
  ];

  List<Widget> _links(
    BuildContext context,
    String title,
    String module,
    List<J> rows,
  ) => [
    if (rows.isNotEmpty) ...[
      SectionHead(title),
      Panel.rows([
        for (final x in rows)
          LynRow(
            title: serverText(context, x.str('title')),
            titleLines: 3,
            subtitle: x.has('on') ? dayText(context, x.str('on')) : null,
            onTap: () => _open('/r/$module/${x.str('id')}'),
          ),
      ]),
    ],
  ];

  // ── القضية ──

  List<Widget> _case(BuildContext context, J d) {
    final l = context.l;
    final costs = d.o('costs'), lines = costs.l('lines');
    final write = d.b('may_write');
    return [
      ..._dates(context, d),
      ..._links(context, l.lawAbout, 'cases', d.l('about')),
      ..._links(context, l.lawContested, 'cases', d.l('contested')),
      if (d.b('about_unknown')) Said(l.lawAboutUnknown, small: true),
      SectionHead(l.lawCosts),
      if (!d.has('costs'))
        Panel(child: Text(l.lawCostsHidden))
      else ...[
        Panel(
          padding: const EdgeInsets.symmetric(vertical: Gap.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final t in costs.l('totals'))
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.l),
                  child: FigureRow(
                    l.lawPaidIn(t.str('currency')),
                    t.has('paid') ? money(t.str('paid')) : l.stockUnknown,
                    note: l.lawOwedNote(
                      t.has('owed') ? money(t.str('owed')) : l.stockUnknown,
                    ),
                    strong: true,
                  ),
                ),
              if (lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(Gap.l),
                  child: Text(l.lawCostsNone),
                ),
              for (final x in lines)
                SpendTile(
                  x,
                  title: x.str('kind'),
                  more: [serverText(context, x.str('note'))],
                  actions: [
                    if (x.o('document').has('id'))
                      _openPaper(context, x.o('document').str('id')),
                    if (write && x.str('state') == 'word')
                      if (d.l('documents').isNotEmpty)
                        TextButton(
                          onPressed: () => _open(
                            pathOf('/ops/law/cases/${widget.id}/cost', {
                              'replaces': x.str('id'),
                            }),
                          ),
                          child: Text(l.lawCostPaper),
                        ),
                    if (write)
                      TextButton(
                        onPressed: _locked
                            ? null
                            : () => actWhy(
                                x.str('id'),
                                (why) => context.hub.law.cost(widget.id, {
                                  'do': 'remove',
                                  'line': x.str('id'),
                                  'reason': why,
                                }),
                                title: l.lawCostRemove,
                                label: l.approvalReason,
                                action: l.lawCostRemove,
                              ),
                        child: Text(l.lawCostRemove),
                      ),
                  ],
                ),
            ],
          ),
        ),
        if (costs.i('unseen') > 0)
          Said(l.lawCostsUnseen(costs.i('unseen')), small: true),
        if (costs.i('void') > 0)
          Said(l.lawCostsVoid(costs.i('void')), small: true),
        if (write)
          TextButton(
            onPressed: () => _open('/ops/law/cases/${widget.id}/cost'),
            child: Text(l.lawCostAdd),
          ),
      ],
    ];
  }

  Widget _openPaper(BuildContext context, String id) => TextButton(
    onPressed: () => context.push('/r/fin/$id'),
    child: Text(context.l.lawOpenPaper),
  );

  // ── المحضر ──

  List<Widget> _act(BuildContext context, J d) {
    final l = context.l;
    if (d.b('hidden')) {
      return [SectionHead(l.lawActHead), Panel(child: Text(l.lawActHidden))];
    }
    final may = d.o('may'), w = d.o('waits'), writes = d.o('writes');
    final cancels = w.str('for') == 'cancel';
    Widget signed(String key, String Function(String who) by, String bare) {
      final x = d.o(key);
      return Said(
        [
          listed(context, [
            x.has('by') ? by(x.str('by')) : bare,
            if (x.has('on')) dayText(context, x.str('on')),
          ]),
          x.str('why'),
        ].where((s) => s.isNotEmpty).join('\n'),
      );
    }

    return [
      SectionHead(l.lawActHead),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              d.has('cancelled')
                  ? l.lawActCancelled
                  : d.has('approved')
                  ? l.lawActApproved
                  : d.b('draft')
                  ? l.lawActDraft
                  : l.stockUnknown,
              style: context.text.titleMedium,
            ),
            if (d.has('approved'))
              signed('approved', l.lawApprovedBy, l.lawActApproved),
            if (d.has('cancelled'))
              signed('cancelled', l.lawCancelledBy, l.lawActCancelled),
            if (d.has('refused'))
              signed('refused', l.lawRefusedBy, l.lawActRefused),
            if (d.b('blind')) Said(l.lawActBlind, small: true),
            if (d.l('lacks').isNotEmpty)
              Said(
                [for (final x in d.l('lacks')) x.str('text')].join('\n'),
                head: l.lawActLacks,
              ),
            Said(d.str('paper_moved')),
            if (d.o('paper').has('id'))
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => _open('/r/files/${d.o('paper').str('id')}'),
                  icon: const Icon(LynIcons.fileText, size: 18),
                  label: Text(d.o('paper').s('name') ?? l.lawActPaper),
                ),
              ),
            if (d.has('waits')) ...[
              const Divider(height: Gap.xl),
              Text(
                cancels ? l.lawWaitsCancel : l.lawWaitsApprove,
                style: context.text.titleSmall,
              ),
              Said(
                [
                  listed(context, [
                    if (w.has('by')) l.lawAskedBy(w.str('by')),
                    if (w.has('on')) dayText(context, w.str('on')),
                  ]),
                  w.str('why'),
                  if (w.b('stale')) l.lawWaitsStale,
                ].where((s) => s.isNotEmpty).join('\n'),
              ),
              if (!w.b('stale')) Said(w.str('why_not_approve')),
              const SizedBox(height: Gap.s),
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                children: [
                  // بصمة ما قُرئ شرط الحسم: ما تغير بعدها يُقرأ أولاً.
                  if (!w.b('stale') &&
                      !w.has('why_not_approve') &&
                      w.has('seen'))
                    FilledButton(
                      onPressed: _locked
                          ? null
                          : () => act(
                              () => _decide('approve', {
                                'seen': w.str('seen'),
                                'asked': w.s('asked'),
                              }),
                            ),
                      child: Text(cancels ? l.lawApproveCancel : l.lawApprove),
                    ),
                  if (!w.has('why_not_reject'))
                    OutlinedButton(
                      onPressed: _locked
                          ? null
                          : () => actWhy(
                              // سبب لطلب لا يُعرض لطلب بعده.
                              'reject${w.s('asked') ?? '${w.str('for')}${w.str('seen')}'}',
                              (why) => _decide('reject', {
                                'note': why,
                                // الطلب المعروض: ما حُسم وجاء غيره يرده الخادم. وخادم
                                // لا يقوله لا يُرسل إليه.
                                'asked': w.s('asked'),
                              }),
                              title: l.actionReject,
                              label: l.approvalReason,
                              action: l.actionReject,
                              minLength: 1,
                            ),
                      child: Text(l.actionReject),
                    ),
                ],
              ),
            ],
            if (may.b('ask'))
              FilledButton(
                onPressed: _locked ? null : () => act(() => _decide('ask')),
                child: Text(l.lawAsk),
              ),
            if (may.b('cancel'))
              TextButton(
                onPressed: _locked
                    ? null
                    : () => actWhy(
                        'cancel',
                        (why) => _decide('cancel', {'reason': why}),
                        title: l.lawAskCancel,
                        label: l.approvalReason,
                        action: l.lawAskCancel,
                        minLength: 10,
                      ),
                child: Text(l.lawAskCancel),
              )
            else if (d.has('approved') &&
                !d.has('cancelled') &&
                d.strings('rests').isNotEmpty)
              Said(
                d.strings('rests').join('\n'),
                head: l.lawRests,
                small: true,
              ),
            if (d.has('writes'))
              TextButton(
                onPressed: () => _open(
                  pathOf('${entityPath(writes.str('entity_id'))}/fact', {
                    'key': writes.str('key'),
                    'source': writes.str('source'),
                  }),
                ),
                child: Text(l.lawActWrites(writes.str('label'))),
              ),
          ],
        ),
      ),
      if (d.b('dividend_hidden')) ...[
        SectionHead(l.lawDividend),
        Panel(child: Text(l.lawDividendHidden)),
      ] else if (d.has('dividend'))
        ..._dividend(context, d),
    ];
  }

  List<Widget> _dividend(BuildContext context, J d) {
    final l = context.l;
    final v = d.o('dividend'), may = d.o('may');
    final cur = v.str('currency');
    String cash(J x, String k) =>
        x.has(k) ? '${money(x.str(k))} $cur'.trim() : l.stockUnknown;
    bool some(J x, String k) => x.str(k).contains(RegExp('[1-9]'));
    final names = {for (final o in v.l('owners')) o.str('id'): o.str('name')};
    return [
      SectionHead(l.lawDividend),
      if (v.has('why_not')) Said(v.str('why_not')),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FigureRow(l.lawDivTotal, cash(v, 'total'), strong: true),
            FigureRow(l.lawDivLeft, cash(v, 'left')),
            if (some(v, 'over')) FigureRow(l.lawDivOver, cash(v, 'over')),
            if (v.has('unattached'))
              FigureRow(
                l.lawDivLoose,
                cash(v, 'unattached'),
                note: l.lawDivLooseNote,
              ),
            if (v.i('unseen') > 0)
              Said(l.lawDivUnseen(v.i('unseen')), small: true),
          ],
        ),
      ),
      for (final o in v.l('owners'))
        Padding(
          padding: const EdgeInsets.only(top: Gap.m),
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FigureRow(
                  listed(context, [
                    serverText(context, o.str('name')),
                    serverText(context, o.str('mark')),
                  ]),
                  ltr('${o.str('share')}%'),
                  strong: true,
                ),
                FigureRow(l.lawDivDue, cash(o, 'due')),
                FigureRow(l.lawPaid, cash(o, 'paid')),
                if (some(o, 'owed')) FigureRow(l.lawOwed, cash(o, 'owed')),
                FigureRow(l.lawDivLeft, cash(o, 'left')),
                if (some(o, 'over')) FigureRow(l.lawDivOver, cash(o, 'over')),
                // باقٍ لا يُعرف لا يمنع الدفع: الخادم يحكم فيه.
                if (may.b('pay') && (!o.has('left') || some(o, 'left')))
                  TextButton(
                    onPressed: () => _open(
                      pathOf('/ops/law/acts/${widget.id}/pay', {
                        'owner': o.str('id'),
                      }),
                    ),
                    child: Text(l.lawPay),
                  ),
              ],
            ),
          ),
        ),
      if (v.l('payments').isNotEmpty) ...[
        SectionHead(l.lawPayments),
        Panel.rows([
          for (final p in v.l('payments'))
            SpendTile(
              p,
              title: names[p.str('owner_id')] ?? p.s('name') ?? l.lawPayUnknown,
              more: [
                if (p.b('unattached')) l.lawPayLoose,
                if (p.b('not_an_owner')) l.lawPayNotOwner,
                if (p.b('by_name_only')) l.lawPayByName,
                if (p.has('reference')) l.lawPayRefIs(ltr(p.str('reference'))),
                if (p.has('said'))
                  listed(context, [
                    p.o('said').has('by')
                        ? l.lawSaidBy(p.o('said').str('by'))
                        : l.lawSaidSome,
                    if (p.o('said').has('on'))
                      dayText(context, p.o('said').str('on')),
                    serverText(context, p.o('said').str('why')),
                  ]),
              ],
              actions: [
                if (p.o('document').has('id'))
                  _openPaper(context, p.o('document').str('id')),
                if (may.b('whose') && p.b('may_say_whose'))
                  TextButton(
                    onPressed: _locked ? null : () => _whose(v, p),
                    child: Text(l.lawWhose),
                  ),
                if (may.b('unpay'))
                  TextButton(
                    onPressed: _locked
                        ? null
                        : () => actWhy(
                            p.str('id'),
                            (why) => _decide('unpay', {
                              'line': p.str('id'),
                              'reason': why,
                            }),
                            title: l.lawUnpay,
                            label: l.approvalReason,
                            action: l.lawUnpay,
                          ),
                    child: Text(l.lawUnpay),
                  ),
              ],
            ),
        ]),
      ],
    ];
  }

  /// دفعة لا يُعرف صاحبها: لأي مالك هي، أو ليست لأحد منهم، وكيف عُرف.
  Future<void> _whose(J dividend, J p) async {
    final l = context.l;
    final to = await pickOption(context, l.lawWhose, [
      ...ownerOptions(context, dividend),
      J({'key': 'none', 'label': l.lawWhoseNone}),
    ]);
    if (to == null || !mounted) return;
    await actWhy(
      '${p.str('id')}/$to',
      (why) => _decide('whose', {'line': p.str('id'), 'to': to, 'reason': why}),
      title: l.lawWhose,
      label: l.lawWhoseWhy,
      action: l.actionSave,
      maxLength: 300,
    );
  }

  // ── المراسلة ──

  List<Widget> _letter(BuildContext context, J d) {
    final l = context.l;
    if (d.b('hidden')) {
      return [SectionHead(l.lawReply), Panel(child: Text(l.lawLetterHidden))];
    }
    final a = d.o('answer');
    final late = a.has('late_days') && a.i('late_days') > 0;
    return [
      ..._dates(context, d),
      if (d.has('answer')) ...[
        SectionHead(l.lawReply),
        Panel.rows([
          LynRow(
            icon: LynIcons.circleCheck,
            tone: late ? Tone.warn : Tone.ok,
            title: serverText(context, a.str('title')),
            titleLines: 3,
            subtitle: listed(context, [
              if (a.has('on')) dayText(context, a.str('on')),
              if (late) l.lawReplyLate(a.i('late_days')),
            ]),
            onTap: () => _open('/r/letters/${a.str('id')}'),
          ),
        ]),
      ],
      ..._links(context, l.lawMoreReplies, 'letters', d.l('more')),
      ..._links(context, l.lawDrafts, 'letters', d.l('drafts')),
      ..._links(context, l.lawLetterAbout, 'letters', d.l('about')),
      if (d.has('reply')) ...[
        const SizedBox(height: Gap.m),
        if (d.b('waits') && !d.has('answer'))
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.s),
            child: Said(l.lawReplyWaits, small: true),
          ),
        FilledButton(
          onPressed: () async {
            await context.push('/m/letters/new', extra: d.o('reply').m);
            if (mounted) await reread();
          },
          child: Text(l.lawReplyWrite),
        ),
      ],
    ];
  }

  // ── الشركة ──

  List<Widget> _company(BuildContext context, J d) {
    final l = context.l;
    final e = d.o('entity');
    final late = e.l('near').any((x) => x.b('late'));
    return [
      const SizedBox(height: Gap.m),
      Panel(
        padding: EdgeInsets.zero,
        child: LynRow(
          glyph: kLaw,
          tone: late ? Tone.bad : Tone.neutral,
          title: d.has('entity')
              ? serverText(context, e.str('name'))
              : l.lawTitle,
          titleLines: 3,
          subtitle: d.has('entity')
              ? [
                  if (late) l.lawLate,
                  if (e.i('unknown') > 0) l.lawUnknown(e.i('unknown')),
                  if (!late && e.i('unknown') == 0) l.lawOpenFile,
                ].join('\n')
              : d.has('waiting')
              ? l.lawCompanyWaiting
              : l.lawCompanyNone,
          subtitleLines: 4,
          onTap: () => _open('/ops/law/companies/${widget.id}'),
        ),
      ),
    ];
  }

  // ── الورقة ──

  List<Widget> _paper(BuildContext context, J d) {
    final l = context.l;
    final may = d.o('may');
    // لا وسم عليها، ولا يملك وضعه: لا شيء يُقال.
    if (!d.b('privileged') && !may.b('mark')) return const [];
    return [
      const SizedBox(height: Gap.m),
      Panel(
        padding: EdgeInsets.zero,
        child: LynRow(
          icon: LynIcons.lock,
          title: d.b('privileged') ? l.lawPrivileged : l.lawPrivilege,
          subtitle: d.b('privileged')
              ? serverText(context, d.o('note').str('why'))
              : l.lawPrivilegeOff,
          subtitleLines: 3,
          onTap: () => _open('/ops/law/papers/document/${widget.id}'),
        ),
      ),
    ];
  }
}

/// السرية المهنية لورقة: من وضعها ولماذا، ووضعها أو رفعها بسبب.
class LawPaperScreen extends StatefulWidget {
  const LawPaperScreen({super.key, required this.of, required this.id});

  /// `document` أو `attachment`.
  final String of, id;

  @override
  State<LawPaperScreen> createState() => _LawPaperScreenState();
}

class _LawPaperScreenState extends State<LawPaperScreen> with ActsOnce {
  final _view = GlobalKey<LoadViewState<J>>();

  @override
  Future<void> reread() => shown(_view.currentState);

  Future<void> _mark(J d) async {
    final l = context.l;
    String? about;
    // ما على قضية فهو عنها، ولا يُسأل.
    if (d.l('cases').isNotEmpty && d.str('module') != 'cases') {
      about = await pickOption(context, l.lawMarkCase, [
        J({'key': '', 'label': l.lawMarkNoCase}),
        for (final c in d.l('cases'))
          J({'key': c.str('id'), 'label': c.str('title')}),
      ]);
      if (about == null || !mounted) return;
    }
    await actWhy(
      'mark',
      (why) => context.hub.law.hold(
        widget.of,
        widget.id,
        'mark',
        reason: why,
        about: about?.isEmpty ?? true ? null : about,
      ),
      title: l.lawMark,
      label: l.lawMarkWhy,
      action: l.lawMark,
      helper: l.lawMarkNote,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.lawPrivilege)),
      body: LoadView<J>(
        single: true,
        key: _view,
        load: () => context.hub.law.paper(widget.of, widget.id),
        builder: (context, d, _) {
          final n = d.o('note'), may = d.o('may');
          return LynList(
            children: [
              Text(
                serverText(context, d.str('name')),
                style: context.text.titleLarge,
              ),
              const SizedBox(height: Gap.m),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      d.b('privileged') ? l.lawPrivileged : l.lawPrivilegeOff,
                      style: context.text.titleMedium,
                    ),
                    Said(
                      d.b('privileged') ? l.lawPrivilegedMeans : l.lawMarkNote,
                    ),
                    if (d.b('with_document')) Said(l.lawWithDocument),
                    if (d.has('note')) ...[
                      Said(n.str('why')),
                      Said(
                        listed(context, [
                          n.str('by'),
                          if (n.has('on')) dayText(context, n.str('on')),
                        ]),
                        small: true,
                      ),
                      if (n.has('case'))
                        TextButton(
                          onPressed: () =>
                              context.push('/r/cases/${n.o('case').str('id')}'),
                          child: Text(n.o('case').str('title')),
                        ),
                    ],
                    const SizedBox(height: Gap.m),
                    if (may.b('mark'))
                      FilledButton(
                        onPressed: busy ? null : () => _mark(d),
                        child: Text(l.lawMark),
                      ),
                    if (may.b('lift'))
                      OutlinedButton(
                        onPressed: busy
                            ? null
                            : () => actWhy(
                                'lift',
                                (why) => context.hub.law.hold(
                                  widget.of,
                                  widget.id,
                                  'lift',
                                  reason: why,
                                ),
                                title: l.lawLift,
                                label: l.approvalReason,
                                action: l.lawLift,
                                helper: l.lawLiftNote,
                              ),
                        child: Text(l.lawLift),
                      ),
                  ],
                ),
              ),
              if (n.l('same').isNotEmpty || n.i('same_unseen') > 0) ...[
                SectionHead(l.lawSame),
                Said(l.lawSameNote, small: true),
                const SizedBox(height: Gap.s),
                if (n.l('same').isNotEmpty)
                  Panel.rows([
                    for (final x in n.l('same'))
                      LynRow(
                        title: serverText(context, x.str('name')),
                        titleLines: 3,
                        onTap: () => context.push(
                          '/r/${x.str('module')}/${x.str('id')}',
                        ),
                      ),
                  ]),
                if (n.i('same_unseen') > 0)
                  Said(l.lawSameUnseen(n.i('same_unseen')), small: true),
              ],
            ],
          );
        },
      ),
    );
  }
}
