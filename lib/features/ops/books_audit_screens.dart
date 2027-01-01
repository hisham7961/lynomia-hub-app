/// تدقيق الدفاتر: ما لا يتفق في السجل المستورد، وقرار إنسان في كل ملاحظة، وما
/// فُحص وما لم يُفحص.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'changes_screens.dart' show severityTone;
import 'company_parts.dart';

/// مبلغ الملاحظة بعملته. والغائب لا مبلغ لها، لا صفر.
String? _amount(BuildContext context, J f) => f.has('amount')
    ? '${money(f.str('amount'))} ${f.str('currency')}'.trim()
    : null;

String? _party(BuildContext context, J f) => f.b('party_hidden')
    ? context.l.auditPartyHidden
    : f.has('party')
    ? serverText(context, f.str('party'))
    : null;

/// قرار قائم: قيل في السجل كما هو الآن.
bool _held(J f) => f.has('decision') && f.o('decision').m['holds'] != false;

class BooksAuditScreen extends StatefulWidget {
  const BooksAuditScreen({super.key, this.initial = const {}});

  /// company · state · check.
  final Map<String, String> initial;

  @override
  State<BooksAuditScreen> createState() => _BooksAuditScreenState();
}

class _BooksAuditScreenState extends State<BooksAuditScreen> with PagedItems {
  final _view = GlobalKey<LoadViewState<J>>();

  @override
  Map<String, String> get firstPicks => {
    for (final k in ['company', 'state', 'check']) k: ?widget.initial[k],
  };

  @override
  Future<J> fetchPage(Map<String, String> q) => context.hub.ops.booksAudit(q);

  Future<void> _set(Map<String, String> v) async {
    picks.set(v);
    await _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.auditTitle)),
      body: LoadView<J>(
        stands: picks.stands,
        key: _view,
        load: loadFirst,
        onShown: (_) => setState(() {}),
        builder: (context, d, reload) {
          final counts = d.o('counts');
          final check = picks.shown['check'] ?? '';
          final named = d
              .l('checks')
              .where((c) => c.str('key') == check)
              .firstOrNull;
          return LynList(
            children: [
              CompanyChip(d, onPick: (v) => _set({'company': v, 'check': ''})),
              const SizedBox(height: Gap.s),
              FilterChips<String>(
                items: [
                  for (final s in d.l('states'))
                    (
                      s.str('key'),
                      counts.has(s.str('key'))
                          ? '${s.str('label')} (${counts.str(s.str('key'))})'
                          : s.str('label'),
                    ),
                ],
                value: d.str('state'),
                onChanged: (v) => _set({'state': v}),
              ),
              if (check.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.s),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LinkChip(
                      l.auditOnly(named?.str('title') ?? check),
                      icon: LynIcons.close,
                      onTap: () => _set({'check': ''}),
                    ),
                  ),
                ),
              const SizedBox(height: Gap.m),
              if (d.m['names'] == false) Said(l.auditNoNames, small: true),
              if (itemsOf(d).isEmpty)
                Panel(child: Text(_none(context, d)))
              else
                for (final f in itemsOf(d))
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.m),
                    child: _Finding(
                      f,
                      onTap: () async {
                        await context.push('/ops/books/audit/${f.str('id')}');
                        if (context.mounted) await reload();
                      },
                    ),
                  ),
              moreButton(d),
              SectionHead(l.auditChecks),
              for (final c in d.l('checks'))
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.m),
                  child: _Check(
                    c,
                    onOnly: c.i('waiting') > 0
                        ? () =>
                              _set({'check': c.str('key'), 'state': 'waiting'})
                        : null,
                  ),
                ),
              if (d.strings('hidden').isNotEmpty)
                Said(
                  l.auditHidden(listed(context, d.strings('hidden'))),
                  small: true,
                ),
            ],
          );
        },
      ),
    );
  }

  /// «لا شيء» لما فُحص كله. وما لم يُفحص يُقال.
  static String _none(BuildContext context, J d) {
    final l = context.l;
    if (d.str('state') != 'waiting') return l.auditNoneHere;
    return d.l('checks').any((c) => c.str('status') == 'pending')
        ? l.auditPending
        : d
              .l('checks')
              .every((c) => const {'clean', 'found'}.contains(c.str('status')))
        ? l.auditNone
        : l.auditNoneSome;
  }
}

class _Finding extends StatelessWidget {
  const _Finding(this.f, {required this.onTap});

  final J f;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NameWithState(
          f.str('title'),
          _held(f) ? f.o('decision').str('label') : f.str('severity_label'),
          tone: _held(f) ? Tone.neutral : severityTone(f.str('severity')),
        ),
        Text(
          serverText(context, f.str('condition')),
          style: context.text.bodyMedium,
        ),
        Text(
          listed(context, [
            ltr(f.str('reference')),
            if (f.has('day')) dayText(context, f.str('day')),
            ?_party(context, f),
          ]),
          style: context.text.bodySmall,
        ),
        if (_amount(context, f) case final a?)
          FigureRow(serverText(context, f.str('amount_label')), a),
      ],
    ),
  );
}

class _Check extends StatelessWidget {
  const _Check(this.c, {this.onOnly});

  final J c;
  final VoidCallback? onOnly;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final (label, tone) = switch (c.str('status')) {
      'found' => (l.auditFound, Tone.warn),
      'clean' => (l.auditClean, Tone.ok),
      'not_checked' => (l.auditNotChecked, Tone.neutral),
      'pending' => (l.auditWaits, Tone.neutral),
      _ => (l.stockUnknown, Tone.neutral),
    };
    return Panel(
      child: Fold(
        label: l.auditCheckMore,
        header: NameWithState(c.str('title'), label, tone: tone),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Said(c.str('why')),
            Said(c.str('rule')),
            if (!c.b('sure')) Said(l.auditUnsure, small: true),
            for (final y in c.l('years'))
              Said(
                [
                  y.has('year') ? ltr(y.str('year')) : l.srcNow,
                  switch (y.str('status')) {
                    'found' => l.auditYearFound(
                      y.i('affected'),
                      y.i('examined'),
                    ),
                    'clean' => l.auditYearClean(y.i('examined')),
                    _ => y.s('said') ?? l.auditNotChecked,
                  },
                  ...y.strings('notes'),
                ].map((s) => serverText(context, s)).join(': '),
                small: true,
              ),
            if (onOnly != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(onPressed: onOnly, child: Text(l.auditShow)),
              ),
          ],
        ),
      ),
    );
  }
}

/// ملاحظة بمستندها كما هو في المستورد، والقرار فيها.
class BooksFindingScreen extends StatefulWidget {
  const BooksFindingScreen({super.key, required this.id});

  final String id;

  @override
  State<BooksFindingScreen> createState() => _BooksFindingScreenState();
}

class _BooksFindingScreenState extends State<BooksFindingScreen> with ActsOnce {
  final _view = GlobalKey<LoadViewState<J>>();

  @override
  Future<void> reread() => shown(_view.currentState);

  /// مهمة كُتبت ولم تصل: تعود إلى ورقتها.
  Map<String, String?> _task = const {};

  Future<void> _decide(J d, String what) async {
    final l = context.l;
    final f = d.o('finding');
    final ops = context.hub.ops;
    Future<void> send([Map<String, String?> more = const {}]) =>
        ops.decideFinding(widget.id, {
          'decision': what,
          'seen': f.str('seen'),
          ...more,
        });
    switch (what) {
      case 'accepted':
        await actWhy(
          what,
          (why) => send({'reason': why}),
          title: l.auditAccept,
          label: l.approvalReason,
          action: l.auditAccept,
          minLength: 3,
          done: l.auditSaved,
        );
      case 'task':
        await once(() async {
          final now = DateTime.now();
          final input = await askTask(
            context,
            J({
              'title': f.str('title'),
              'due': isoDay(DateTime(now.year, now.month, now.day + 3)),
              'body': serverText(context, f.str('do')),
              ..._task,
            }),
            [for (final p in d.l('people')) (p.str('key'), p.str('label'))],
          );
          if (input == null || !mounted) return false;
          _task = input;
          if (await tell(() => send(input), done: l.auditSaved)) {
            _task = const {};
          }
          return true;
        });
      default:
        await act(send, done: l.auditSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.auditOne)),
      body: LoadView<J>(
        key: _view,
        load: () => context.hub.ops.booksFinding(widget.id),
        builder: (context, d, _) {
          final f = d.o('finding'), doc = d.o('document');
          final said = f.o('decision'), task = f.o('task');
          return LynList(
            children: [
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NameWithState(
                      f.str('title'),
                      f.str('severity_label'),
                      tone: severityTone(f.str('severity')),
                    ),
                    Said(f.str('condition')),
                    if (!f.b('sure')) Said(l.auditUnsure, small: true),
                    const SizedBox(height: Gap.s),
                    FigureRow(l.auditReference, ltr(f.str('reference'))),
                    if (f.has('day'))
                      FigureRow(l.auditDay, dayText(context, f.str('day'))),
                    if (_party(context, f) case final p?)
                      FigureRow(l.auditParty, p),
                    for (final x in f.l('facts'))
                      FigureRow(
                        serverText(context, x.str('label')),
                        factText(context, x),
                      ),
                    if (_amount(context, f) case final a?)
                      FigureRow(
                        serverText(context, f.str('amount_label')),
                        a,
                        strong: true,
                      ),
                    if (f.has('gone_at'))
                      Said(l.auditGone(context.date(f.at('gone_at')!))),
                  ],
                ),
              ),
              SectionHead(l.auditDecision),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (said.has('what')) ...[
                      Text(
                        serverText(context, said.str('label')),
                        style: context.text.titleMedium,
                      ),
                      Said(said.str('reason')),
                      Said(
                        listed(context, [
                          said.str('by'),
                          if (said.at('at') case final at?) context.date(at),
                        ]),
                        small: true,
                      ),
                      if (said.m['holds'] == false) Said(l.auditNoLonger),
                    ] else
                      Text(l.auditUndecided, style: context.text.titleMedium),
                    if (task.has('id'))
                      LynRow(
                        title: task.str('title'),
                        titleLines: 2,
                        trailing: StatusPill(task.str('status')),
                        onTap: () => context.push('/r/tasks/${task.str('id')}'),
                      )
                    else if (f.b('has_task'))
                      Said(l.salesTaskTaken, small: true),
                    Said(f.str('do'), head: l.auditDo),
                    if (d.b('may_decide')) ...[
                      const SizedBox(height: Gap.m),
                      for (final x in d.l('decisions'))
                        if ((x.str('key') != said.str('what') ||
                                said.m['holds'] == false) &&
                            (x.str('key') != 'task' || d.b('may_open_task')))
                          OutlinedButton(
                            onPressed: busy
                                ? null
                                : () => _decide(d, x.str('key')),
                            child: Text(serverText(context, x.str('label'))),
                          ),
                      if (said.has('what'))
                        TextButton(
                          onPressed: busy ? null : () => _decide(d, 'again'),
                          child: Text(l.auditAgain),
                        ),
                    ] else
                      Said(d.str('why'), small: true),
                  ],
                ),
              ),
              if (d.has('document')) ..._document(context, doc),
              if (f.has('open'))
                TextButton(
                  onPressed: () => context.push(
                    pathOf('/ops/books/lines', {
                      for (final e in f.o('open').m.entries)
                        e.key: e.value?.toString(),
                    }),
                  ),
                  child: Text(l.auditLines),
                ),
              Said(f.str('rule'), head: l.auditRule, small: true),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _document(BuildContext context, J doc) {
    final l = context.l;
    String cash(J x, String k) => x.has(k)
        ? '${money(x.str(k))} ${x.str('currency')}'.trim()
        : l.stockUnknown;
    return [
      SectionHead(l.auditDocument(ltr(doc.str('name')))),
      if (doc.b('withheld')) Said(l.auditWithheld),
      Panel(
        child: Column(
          children: [
            for (final x in doc.l('head'))
              FigureRow(
                serverText(context, x.str('label')),
                factText(context, x),
              ),
          ],
        ),
      ),
      if (doc.l('items').isNotEmpty) ...[
        SectionHead(l.auditItems),
        Panel(
          child: Column(
            children: [
              for (final x in doc.l('items'))
                FigureRow(
                  serverText(context, x.str('name')),
                  cash(x, 'amount'),
                  note: x.has('quantity')
                      ? l.auditQuantity(money(x.str('quantity')))
                      : null,
                ),
            ],
          ),
        ),
      ],
      if (doc.l('entry').isNotEmpty) ...[
        SectionHead(l.auditEntry),
        Panel(
          padding: const EdgeInsets.all(Gap.m),
          child: FigureTable(
            [l.auditAccount, l.auditDebit, l.auditCredit],
            [
              for (final x in doc.l('entry'))
                [
                  listed(context, [
                    serverText(context, x.str('account')),
                    if (x.has('party')) serverText(context, x.str('party')),
                  ]),
                  cash(x, 'debit'),
                  cash(x, 'credit'),
                ],
            ],
          ),
        ),
      ],
      for (final n in doc.strings('notes')) Said(n, small: true),
    ];
  }
}
