/// ملفات القرار: ما الخيارات، وما الدليل، وماذا كان متوقعاً، وماذا حدث. للقراءة:
/// الاعتماد وتسجيل النتيجة على الويب. والرصيد وتقدم الخيار حكم الخادم بنصه.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/record_view.dart' show groupNum;
import 'company_parts.dart';
import 'workforce_screens.dart' show VoicesPanel;

/// عدد لا مبلغ: كسر كله أصفار لا يُكتب.
String _num(String raw) => ltr(groupNum(raw, trim: true));

class DecisionsScreen extends StatefulWidget {
  const DecisionsScreen({super.key});

  @override
  State<DecisionsScreen> createState() => _DecisionsScreenState();
}

class _DecisionsScreenState extends State<DecisionsScreen> with PagedItems {
  @override
  Map<String, String> get firstPicks => const {};

  @override
  Future<J> fetchPage(Map<String, String> q) => context.hub.ops.decisions(q);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.decTitle)),
      body: LoadView<J>(
        load: loadFirst,
        emptyWhen: (d) => d.l('items').isEmpty,
        emptyMessage: l.decEmpty,
        builder: (context, d, _) => LynList(
          children: [
            if (d.i('due') > 0)
              NoticeBar(l.decDueCount(d.i('due')), tone: Tone.warn),
            SectionHead(l.decTitle, count: d.i('count')),
            for (final x in itemsOf(d))
              LynRow(
                title: x.str('title'),
                titleLines: 3,
                subtitle: x.has('review_on')
                    ? l.decReviewOn(dayText(context, x.str('review_on')))
                    : l.decNoReview,
                trailing: x.b('due')
                    ? StatusPill(l.decDue, tone: Tone.warn)
                    : null,
                onTap: () => context.push('/ops/decisions/${x.str('id')}'),
              ),
            moreButton(d),
          ],
        ),
      ),
    );
  }
}

class DecisionScreen extends StatelessWidget {
  const DecisionScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.decOne)),
      body: LoadView<J>(
        load: () => context.hub.ops.decision(id),
        builder: (context, d, _) => LynList(
          children: [
            _Head(d),
            VoicesPanel('decisions', id, of: d.m),
            if (d.b('words_hidden')) NoticeBar(l.decHidden),
            if (d.l('options').isNotEmpty) ...[
              SectionHead(l.decOptions, count: d.l('options').length),
              for (final o in d.l('options'))
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.m),
                  child: _Option(o, d),
                ),
              Text(l.decMiddle, style: context.text.bodySmall),
            ],
            SectionHead(l.decExpected),
            _Expected(d.o('expected'), hidden: d.b('words_hidden')),
            SectionHead(l.decEvidence, count: d.l('evidence').length),
            if (d.b('evidence_withheld')) NoticeBar(l.decWithheld),
            if (d.l('evidence').isEmpty && !d.b('evidence_withheld'))
              Panel(child: Text(l.decNoProof, style: context.text.bodyMedium)),
            for (final e in d.l('evidence'))
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.s),
                child: _Proof(e),
              ),
            SectionHead(l.decTasks),
            if (!d.has('tasks'))
              Panel(
                child: Text(l.decTasksHidden, style: context.text.bodyMedium),
              )
            else if (d.l('tasks').isEmpty)
              Panel(child: Text(l.decNoTasks, style: context.text.bodyMedium))
            else
              for (final t in d.l('tasks'))
                LynRow(
                  icon: LynIcons.check,
                  title: t.str('title'),
                  titleLines: 2,
                  status: t.s('status'),
                  onTap: () => context.push('/r/tasks/${t.str('id')}'),
                ),
            if (d.l('before').isNotEmpty) ...[
              SectionHead(l.decBefore),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final r in d.l('before')) _Round(r)],
                ),
              ),
            ],
            const SizedBox(height: Gap.l),
            Text(l.decOnWeb, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// العنوان والحال، وما ينقص قبل الاعتماد، وأي الخيارات يتقدم ولماذا.
class _Head extends StatelessWidget {
  const _Head(this.d);

  final J d;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final x = d.o('expected');
    final sure = switch (d.str('sure')) {
      'high' => l.decSureHigh,
      'medium' => l.decSureMedium,
      'low' => l.decSureLow,
      _ => null,
    };
    final due = d.str('state') == 'agreed' && x.b('due');
    return Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            serverText(context, d.str('title')),
            style: context.text.titleLarge,
          ),
          const SizedBox(height: Gap.s),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.xs,
            children: [
              StatusPill(
                d.str('state_label'),
                tone: switch (d.str('state')) {
                  'agreed' || 'judged' => Tone.ok,
                  _ => Tone.neutral,
                },
              ),
              if (d.i('round') > 1)
                StatusPill(l.decRound(d.i('round')), tone: Tone.neutral),
              if (due) StatusPill(l.decDue, tone: Tone.warn),
            ],
          ),
          if (d.strings('lacks') case final lacks when lacks.isNotEmpty)
            Said(lacks.join('\n'), head: l.decLacks),
          if (d.has('says')) ...[
            const SizedBox(height: Gap.m),
            Text(
              serverText(context, d.str('says')),
              style: context.text.titleSmall,
            ),
            if (d.has('ahead') && sure != null) Said(sure, small: true),
            for (final b in d.strings('because')) Said(b, small: true),
          ],
          if (d.has('chosen'))
            Said(
              d.has('chosen_why')
                  ? d.str('chosen_why')
                  : d.b('words_hidden')
                  ? l.decHiddenWord
                  : l.decNoWhy,
              head: l.decWhy(_nameOf(d, d.str('chosen'))),
            ),
        ],
      ),
    );
  }
}

String _nameOf(J d, String option) => d
    .l('options')
    .where((o) => o.str('id') == option)
    .map((o) => o.str('name'))
    .firstWhere((_) => true, orElse: () => '');

/// خيار: رصيده على مقياس وسطه «ترك الأمور كما هي»، وما يدرّه ويكلفه، ومعاييره.
class _Option extends StatelessWidget {
  const _Option(this.o, this.d);

  final J o, d;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final cur = d.s('currency_label') ?? d.str('currency');
    final id = o.str('id');
    final chosen = id == d.s('chosen'), ahead = id == d.s('ahead');
    final blockers = o.strings('blockers');
    final known = o.has('score');
    String cash(String k) => '${money(o.str(k))} $cur'.trim();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            serverText(context, o.str('name')),
            style: context.text.titleMedium,
          ),
          if (chosen || ahead) ...[
            const SizedBox(height: Gap.xs),
            Wrap(
              spacing: Gap.s,
              runSpacing: Gap.xs,
              children: [
                if (chosen) StatusPill(l.decChosen, tone: Tone.ok),
                if (ahead) StatusPill(l.decAhead, tone: Tone.info),
              ],
            ),
          ],
          const SizedBox(height: Gap.s),
          if (known) ...[
            Text(
              l.decScore(_num(o.str('score'))),
              style: context.text.titleSmall,
            ),
            ScaleBar(
              value: o.n('score'),
              max: 100,
              mark: 50,
              color: c.hue(o.n('score') < 50 ? Hue.coral : Hue.teal).mark,
            ),
            if (o.has('low') && o.has('high') && o.str('low') != o.str('high'))
              Text(
                l.decBetween(_num(o.str('low')), _num(o.str('high'))),
                style: context.text.bodySmall,
              ),
          ] else if (blockers.isEmpty)
            Text(
              o.has('known_pct')
                  ? l.decKnown(_num(o.str('known_pct')))
                  : l.stockUnknown,
              style: context.text.bodyMedium,
            ),
          if (blockers.isNotEmpty)
            NoticeBar(l.decBlocked(listed(context, blockers)), tone: Tone.bad),
          if (!o.b('nothing')) ...[
            FigureRow(l.decGain, o.has('gain') ? cash('gain') : l.stockUnknown),
            if (o.has('worst')) FigureRow(l.decWorst, cash('worst')),
            FigureRow(
              l.decCashNeed,
              o.has('cash_need') ? cash('cash_need') : l.stockUnknown,
            ),
            Said(o.str('risk'), head: l.decRisk),
            Said(o.s('evidence_label') ?? l.stockUnknown, head: l.decEvidence),
          ],
          if (o.l('marks').isNotEmpty) ...[
            const SizedBox(height: Gap.s),
            Fold(
              label: l.decMarks,
              header: Text(l.decMarks, style: context.text.titleSmall),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final m in o.l('marks'))
                    FigureRow(
                      l.decMark(
                        serverText(context, m.str('label')),
                        _num(m.str('weight')),
                      ),
                      m.has('value') ? _num(m.str('value')) : l.stockUnknown,
                      note: [
                        if (m.b('blocks')) l.decBlocks,
                        serverText(context, m.str('why')),
                      ].where((s) => s.isNotEmpty).join('\n'),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// ما كان متوقعاً وما حدث، بوحدته التي كُتبت.
class _Expected extends StatelessWidget {
  const _Expected(this.x, {required this.hidden});

  final J x;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (!x.has('expected')) {
      return Panel(child: Text(l.decNoMeasure, style: context.text.bodyMedium));
    }
    String value(String k, String none) => x.has(k)
        ? listed(context, ['${money(x.str(k))} ${x.str('unit')}'.trim()])
        : none;
    final tone = switch (x.str('outcome')) {
      'worse' => Tone.bad,
      'better' || 'as_expected' => Tone.ok,
      _ => Tone.neutral,
    };
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            x.has('measure')
                ? serverText(context, x.str('measure'))
                : hidden
                ? l.decHiddenWord
                : l.stockUnknown,
            style: context.text.titleSmall,
          ),
          Text(
            listed(context, [
              if (x.has('higher_is_better'))
                x.b('higher_is_better') ? l.decHigher : l.decLower,
              if (x.has('tolerance_pct'))
                l.decTolerance(_num(x.str('tolerance_pct'))),
            ]),
            style: context.text.bodySmall,
          ),
          FigureRow(l.decWasBefore, value('before', l.stockUnknown)),
          FigureRow(l.decWeExpected, value('expected', ''), strong: true),
          FigureRow(l.decHappened, value('actual', l.decNotRecorded)),
          if (x.has('review_on'))
            Text(
              l.decReviewOn(dayText(context, x.str('review_on'))),
              style: context.text.bodySmall,
            ),
          if (x.has('outcome_label')) ...[
            const SizedBox(height: Gap.s),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusPill(x.str('outcome_label'), tone: tone),
            ),
            if (x.has('off_pct') && x.n('off_pct') != 0)
              Said(
                l.decOff(ltr('${money(x.str('off_pct'), sign: true)}%')),
                small: true,
              ),
            Said(x.str('note')),
            Said(l.decNotCause, small: true),
          ],
        ],
      ),
    );
  }
}

/// دليل: موقفه ونوعه وما يقوله، وبابه إن كان له سجل أو صفحة.
class _Proof extends StatelessWidget {
  const _Proof(this.e);

  final J e;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final f = e.o('figure');
    final target = e.target();
    final uri = Uri.tryParse(e.str('url'));
    final web =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusPill(
              e.str('role_label'),
              tone: switch (e.str('role')) {
                'supports' => Tone.ok,
                'contradicts' => Tone.bad,
                _ => Tone.neutral,
              },
            ),
          ),
          const SizedBox(height: Gap.xs),
          if (e.has('label'))
            Text(
              serverText(context, e.str('label')),
              style: context.text.titleSmall,
            ),
          if (f.has('label'))
            if (f.has('value'))
              FigureRow(
                serverText(context, f.str('label')),
                serverText(context, groupNum(f.str('value'), trim: true)),
              )
            else
              Said(l.decHiddenWord, head: serverText(context, f.str('label'))),
          Said(e.str('statement')),
          Said(
            listed(context, [
              e.str('kind_label'),
              if (e.has('about')) l.decProofOf(e.str('about')),
              if (e.has('seen_on'))
                l.decSeen(dayText(context, e.str('seen_on'))),
            ]),
            small: true,
          ),
          if (e.has('stale')) ...[
            const SizedBox(height: Gap.s),
            NoticeBar(serverText(context, e.str('stale')), tone: Tone.warn),
          ],
          if (target != null || web)
            Wrap(
              spacing: Gap.s,
              children: [
                if (target != null)
                  TextButton(
                    onPressed: () => context.push(target.routePath),
                    child: Text(l.decOpenRecord),
                  ),
                if (web)
                  TextButton(
                    onPressed: () =>
                        launchUrl(uri, mode: LaunchMode.externalApplication),
                    child: Text(ltr(uri.host)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round(this.r);

  final J r;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    String value(String k) =>
        listed(context, ['${money(r.str(k))} ${r.str('unit')}'.trim()]);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            listed(context, [
              l.decRound(r.i('round')),
              r.str('state_label'),
              if (r.has('agreed_on'))
                l.decAgreedOn(dayText(context, r.str('agreed_on'))),
            ]),
            style: context.text.titleSmall,
          ),
          if (r.has('chosen')) Said(r.str('chosen'), head: l.decChosen),
          if (r.has('expected')) FigureRow(l.decWeExpected, value('expected')),
          if (r.has('actual')) FigureRow(l.decHappened, value('actual')),
        ],
      ),
    );
  }
}
