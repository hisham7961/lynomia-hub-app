/// ما تقوله القواعد المعتمدة عن كيان، وما تغيّر من النصوص التي تستند إليها.
/// قراءة فقط، وكل حكم بنصه ورقم نسخته، والتنبيه فوقه دائماً. لا يُعدّ هنا ما
/// ينطبق وما لا ينطبق، ولا تُضاف جملة على ما قاله الخادم.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../ops/company_parts.dart';
import 'law_parts.dart';

/// باب لا يعلنه `overview.access`: يُسأل الخادم عنه، ويظهر حين يجيب.
mixin _Door<W extends StatefulWidget> on State<W> {
  J? answer;

  Future<J> ask();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final d = await ask();
      if (mounted) setState(() => answer = d);
    } on ApiException {
      // ليست له أو ليست مفعّلة أو خادم أقدم: لا باب.
      if (mounted) setState(() => answer = null);
    } on NetworkException {
      // يبقى كما كان، وتُقرأ الصفحة نفسها من جديد بالسحب.
    }
  }

  Widget row(String title, String about, IconData icon, String path) => Padding(
    padding: const EdgeInsets.only(top: Gap.m),
    child: Panel(
      padding: EdgeInsets.zero,
      child: LynRow(
        icon: icon,
        title: title,
        titleLines: 2,
        subtitle: about,
        onTap: () async {
          await context.push(path);
          if (mounted) await load();
        },
      ),
    ),
  );
}

class LawChangesDoor extends StatefulWidget {
  const LawChangesDoor({super.key});

  @override
  State<LawChangesDoor> createState() => _LawChangesDoorState();
}

class _LawChangesDoorState extends State<LawChangesDoor> with _Door {
  @override
  Future<J> ask() => context.hub.law.changes();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return switch (answer) {
      null => const SizedBox.shrink(),
      final d => row(
        l.lawChanges,
        d.i('waiting') > 0
            ? l.lawChangesWait(d.i('waiting'))
            : l.lawChangesNone,
        LynIcons.fileText,
        '/ops/law/changes',
      ),
    };
  }
}

class LawRulesDoor extends StatefulWidget {
  const LawRulesDoor(this.id, {super.key, this.on = ''});

  final String id, on;

  @override
  State<LawRulesDoor> createState() => _LawRulesDoorState();
}

class _LawRulesDoorState extends State<LawRulesDoor> with _Door {
  @override
  Future<J> ask() => context.hub.law.rules(widget.id, widget.on);

  @override
  Widget build(BuildContext context) => answer == null
      ? const SizedBox.shrink()
      : row(
          context.l.lawRules,
          context.l.lawRulesAbout,
          LynIcons.stamp,
          pathOf('${entityPath(widget.id)}/rules', {'on': widget.on}),
        );
}

class LawRulesScreen extends StatefulWidget {
  const LawRulesScreen({super.key, required this.id, this.on});

  final String id;
  final String? on;

  @override
  State<LawRulesScreen> createState() => _LawRulesScreenState();
}

class _LawRulesScreenState extends State<LawRulesScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  late final _picks = Picks({'on': ?widget.on});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.lawRules)),
      body: LoadView<J>(
        key: _view,
        keepRefused: true,
        load: () =>
            _picks.load((q) => context.hub.law.rules(widget.id, q['on'])),
        builder: (context, d, _) => Column(
          children: [
            // ثابت فوق ما يُمرَّر، وبخط كبير لا يأكل الشاشة.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.3,
              ),
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, 0),
                child: NoticeBar(
                  serverText(context, d.str('disclaimer')),
                  icon: LynIcons.info,
                ),
              ),
            ),
            Expanded(
              child: LynList(
                children: [
                  Text(
                    serverText(context, d.str('name')),
                    style: context.text.headlineSmall,
                  ),
                  if (d.s('country') case final code?)
                    Said(l.lawRulesCountry(code), small: true),
                  const SizedBox(height: Gap.m),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LinkChip(
                      l.lawRulesOn(dayText(context, d.str('day'))),
                      icon: LynIcons.calendarDays,
                      onTap: () async {
                        final day = await pickDay(context, d.str('day'));
                        if (day == null || !mounted) return;
                        _picks.set({'on': day});
                        await _view.currentState?.reload();
                      },
                    ),
                  ),
                  const SizedBox(height: Gap.m),
                  if (d.s('unknown') case final why?)
                    NoticeBar(serverText(context, why), tone: Tone.warn)
                  else if (d.l('verdicts').isEmpty)
                    Panel(child: Text(l.lawRulesNone)),
                  if (d.has('covers') || d.has('lacks'))
                    Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Said(d.str('covers'), head: l.lawRulesCovers),
                          Said(d.str('lacks'), head: l.lawRulesLacks),
                        ],
                      ),
                    ),
                  for (final v in d.l('verdicts'))
                    Padding(
                      padding: const EdgeInsets.only(top: Gap.m),
                      child: _Verdict(v),
                    ),
                  if (d.l('questions').isNotEmpty) ...[
                    SectionHead(
                      l.lawRuleQuestions,
                      count: d.l('questions').length,
                    ),
                    Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final q in d.l('questions'))
                            Said(q.str('label'), head: ltr(q.str('rule'))),
                          Said(l.lawRuleQuestionsWeb, small: true),
                        ],
                      ),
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

/// حكم قاعدة واحدة: نصها ونسختها، والجواب كما سمّاه الخادم، وما بُني عليه.
class _Verdict extends StatelessWidget {
  const _Verdict(this.v);

  final J v;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NameWithState(
            v.str('title'),
            v.str('answer_label'),
            tone: switch (v.str('answer')) {
              'yes' => Tone.info,
              'unknown' => Tone.warn,
              _ => Tone.neutral,
            },
          ),
          Said(
            l.lawRuleVersion(ltr(v.str('rule')), v.i('version')),
            small: true,
          ),
          Said(v.str('statement')),
          if (v.s('review') case final why?) ...[
            const SizedBox(height: Gap.s),
            NoticeBar(
              l.lawRuleReview(serverText(context, why)),
              tone: Tone.warn,
            ),
          ],
          for (final x in v.l('says'))
            Said(x.str('text'), head: serverText(context, x.str('label'))),
          if (v.l('missing').isNotEmpty)
            Said(
              [
                for (final x in v.l('missing'))
                  '${x.str('label')}: ${x.str('text')}',
              ].join('\n'),
              head: l.lawRuleMissing,
            ),
          if (v.b('unverified')) Said(l.lawRuleUnverified, small: true),
          if (v.has('from') || v.has('until'))
            Said(
              listed(context, [
                if (v.s('from') case final day?)
                  l.lawRuleFrom(dayText(context, day)),
                if (v.s('until') case final day?)
                  l.lawRuleUntil(dayText(context, day)),
              ]),
              small: true,
            ),
          if (v.l('sources').isNotEmpty)
            Said(
              [
                for (final x in v.l('sources'))
                  listed(context, [
                    x.str('title'),
                    x.str('article'),
                    if (x.s('site') case final site?) ltr(site),
                  ]),
              ].join('\n'),
              head: l.lawRuleSources,
            ),
        ],
      ),
    );
  }
}

/// تغيّرات النصوص الرسمية التي لم يُنظر فيها، والقواعد التي تستند إليها.
class LawChangesScreen extends StatelessWidget {
  const LawChangesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: BarTitle(l.lawChanges)),
      body: LoadView<J>(
        load: context.hub.law.changes,
        builder: (context, d, _) {
          final items = d.l('items');
          return LynList(
            children: [
              Text(l.lawChangesWeb, style: context.text.bodyMedium),
              if (d.i('waiting') > items.length)
                Said(
                  l.lawChangesShown(items.length, d.i('waiting')),
                  small: true,
                ),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.m),
                  child: Panel(child: Text(l.lawChangesNone)),
                ),
              for (final x in items)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.m),
                  child: _Change(x),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Change extends StatelessWidget {
  const _Change(this.x);

  final J x;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final seen = x.at('seen_at'), since = x.at('since');
    Widget lines(String title, String key) {
      final kept = x.l(key), all = x.i('${key}_count');
      return Padding(
        padding: const EdgeInsets.only(top: Gap.s),
        child: Fold(
          label: title,
          header: Text(title, style: context.text.titleSmall),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final s in kept)
                Said(s.str('text'), head: l.lawChangeLine(s.str('line'))),
              if (all > kept.length)
                Said(l.lawChangeKept(kept.length, all), small: true),
            ],
          ),
        ),
      );
    }

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NameWithState(
            x.str('title'),
            x.str('kind_label'),
            tone: x.str('kind') == 'back' ? Tone.info : Tone.warn,
          ),
          Said(
            listed(context, [
              if (x.s('country') case final code?) l.lawRulesCountry(code),
              if (x.s('site') case final site?) ltr(site),
              if (seen != null) l.lawChangeSeen(context.date(seen)),
              if (since != null) l.lawChangeSince(context.date(since)),
            ]),
            small: true,
          ),
          if (x.i('removed_count') > 0)
            lines(l.lawChangeGone(x.i('removed_count')), 'removed'),
          if (x.i('added_count') > 0)
            lines(l.lawChangeNew(x.i('added_count')), 'added'),
          const SizedBox(height: Gap.s),
          if (x.l('rules').isEmpty)
            Said(l.lawChangeNoRules, small: true)
          else ...[
            Said(l.lawChangeRules, small: true),
            for (final r in x.l('rules'))
              Padding(
                padding: const EdgeInsets.only(top: Gap.s),
                child: Wrap(
                  spacing: Gap.s,
                  runSpacing: Gap.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      listed(context, [ltr(r.str('rule')), r.str('title')]),
                      style: context.text.bodyMedium!.copyWith(
                        color: context.lyn.ink,
                      ),
                    ),
                    if (r.b('waits'))
                      StatusPill(l.lawRuleWaits, tone: Tone.warn),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
