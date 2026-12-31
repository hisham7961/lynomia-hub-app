/// نماذج الملف القانوني: هوية الكيان، والحقيقة وما يُفعل بها، ومنح الوصول،
/// وكلفة القضية، ودفعة الأرباح. حقولها كما يصفها الخادم.
library;

import 'package:flutter/material.dart';

import '../../core/api/json.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/step_up_flow.dart';
import '../../core/ui/writing.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../ops/company_parts.dart';
import 'law_parts.dart';

/// كيان جديد ([company] يُقترح ربطه بها)، أو هوية كيان قائم [id].
class EntityForm extends StatefulWidget {
  const EntityForm({super.key, this.id, this.company});

  final String? id, company;

  @override
  State<EntityForm> createState() => _EntityFormState();
}

class _EntityFormState extends State<EntityForm> with ServerFields {
  /// هوية قائم: تغيرت من يوم، أو كُتبت خطأً.
  bool _changed = true;

  Future<J> _load() => widget.id == null
      ? context.hub.law.newEntity(widget.company)
      : context.hub.law.identity(widget.id!);

  void _start(J d) {
    for (final f in d.l('fields')) {
      start(f.str('key'), f.s('value'));
    }
  }

  Future<void> _save(J d) => save(() {
    final law = context.hub.law;
    // الفارغ يُرسل فارغاً: به يُمحى ما كان مكتوباً.
    final body = {
      for (final f in d.l('fields')) f.str('key'): saidOf(f.str('key')),
      if (widget.id != null && d.b('asks_how')) ...{
        'how': _changed ? 'change' : 'correct',
        if (_changed) 'from': saidOf('from') else 'reason': saidOf('reason'),
      },
    };
    if (widget.id case final id?) {
      return sendTwin(
        context,
        'another',
        (more) => law.onEntity(id, 'save', {...body, ...more}),
      );
    }
    return sendTwin(
      context,
      'another',
      (more) =>
          law.start({...body, 'company': d.o('company').s('id'), ...more}),
    );
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return WritingPage(
      key: page,
      title: widget.id == null ? l.lawStart : l.lawIdentity,
      load: _load,
      onShown: _start,
      allowed: (_) => true,
      denied: '',
      action: l.actionSave,
      dirty: dirty,
      saving: saving,
      onSave: _save,
      fields: (context, d) => [
        if (d.has('company')) Said(l.lawForCompany(d.o('company').str('name'))),
        const SizedBox(height: Gap.m),
        for (final f in d.l('fields')) field(f, f.str('key')),
        if (d.b('asks_how')) ...[
          SectionHead(l.lawHow),
          Segmented<bool>(
            items: [(true, l.lawHowChanged), (false, l.lawHowWrong)],
            value: _changed,
            onChanged: (v) => setState(() => _changed = v),
          ),
          const SizedBox(height: Gap.m),
          if (_changed)
            dayField('from', l.lawHowFrom, past: true)
          else
            textField('reason', l.lawHowWhy, lines: true),
        ],
      ],
    );
  }
}

/// حقيقة تُكتب، أو يُفعل بها شيء: تغيرت، كانت خطأ، انتهت، تُسحب، تُحقق منها.
class FactForm extends StatefulWidget {
  const FactForm({
    super.key,
    required this.of,
    required this.id,
    required this.query,
  });

  /// `entities` أو `companies`.
  final String of, id;

  /// `key` لحقيقة جديدة، أو `fact` لقائمة. و`what` و`source` ما تبدأ به.
  final Map<String, String> query;

  @override
  State<FactForm> createState() => _FactFormState();
}

class _FactFormState extends State<FactForm> with ServerFields {
  late String? _do = widget.query['do'];

  Future<J> _load() => context.hub.law.factForm(widget.of, widget.id, {
    ...widget.query,
    'do': _do,
  });

  void _start(J d) {
    for (final f in d.l('fields')) {
      start('value.${f.str('key')}', f.s('value'));
    }
    for (final k in ['from', 'to', 'source', 'note']) {
      start(k, d.s(k));
    }
  }

  Future<void> _turn(String what) async {
    setState(() {
      _do = what;
      errors = const {};
    });
    await page.currentState?.reload();
  }

  Future<void> _save(J d) => save(() {
    final what = d.str('do'); // ما وصل نموذجه، لا ما طُلب للتو
    final fact = d.o('fact').s('id');
    final body = {
      'do': what,
      'key': d.str('key'),
      'fact': fact,
      if (d.b('writes')) ...{
        'value': {
          for (final f in d.l('fields'))
            f.str('key'): saidOf('value.${f.str('key')}'),
        },
        for (final k in ['from', 'to', 'source', 'note'])
          if (saidOf(k).isNotEmpty) k: saidOf(k),
      },
      if (what == 'correct' || what == 'withdraw') 'reason': saidOf('reason'),
      if (what == 'end') ...{
        'last_day': saidOf('last_day'),
        if (saidOf('note').isNotEmpty) 'note': saidOf('note'),
      },
    };
    return runWithStepUp(
      context,
      () => context.hub.law.saveFact(widget.of, widget.id, body),
    );
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return WritingPage(
      key: page,
      title: widget.query['fact'] == null ? l.lawAdd : l.lawFact,
      load: _load,
      onShown: _start,
      allowed: (_) => true,
      ready: (d) => !d.has('why_not'),
      denied: '',
      action: l.actionSave,
      dirty: dirty,
      saving: saving,
      onSave: _save,
      fields: _fields,
    );
  }

  List<Widget> _fields(BuildContext context, J d) {
    final l = context.l;
    final what = d.str('do'), does = d.l('does');
    final sources = [
      for (final s in d.l('sources'))
        J({
          'key': s.str('ref'),
          'label': '${s.str('title')} (${s.str('module_label')})',
        }),
    ];
    return [
      Text(serverText(context, d.str('label')), style: context.text.titleLarge),
      Said(d.str('name'), small: true),
      const SizedBox(height: Gap.m),
      if (d.has('fact')) ...[
        Panel(padding: EdgeInsets.zero, child: FactTile(d.o('fact'))),
        if (d.has('by')) Said(l.lawWroteBy(d.str('by')), small: true),
        const SizedBox(height: Gap.m),
      ],
      if (does.isNotEmpty) ...[
        FilterChips<String>(
          items: [for (final x in does) (x.str('key'), x.str('label'))],
          value: what,
          onChanged: saving ? (_) {} : _turn,
        ),
        for (final x in does)
          if (x.str('key') == what) Said(x.str('about')),
        const SizedBox(height: Gap.m),
      ],
      if (d.has('why_not')) NoticeBar(d.str('why_not'), tone: Tone.warn),
      if (d.b('writes')) ...[
        for (final f in d.l('fields')) field(f, 'value.${f.str('key')}'),
        dayField(
          'from',
          l.lawRequired(l.lawFromDay),
          required: true,
          hint: what == 'change' ? l.lawFromChange : l.lawFromHint,
        ),
        dayField('to', l.lawToDay, hint: l.lawToHint),
        if (sources.isNotEmpty)
          choiceField(
            'source',
            l.lawSourceField,
            sources,
            hint: d.b('wants_paper') ? l.lawWantsPaper : null,
          ),
        textField(
          'note',
          l.lawSourceNote,
          lines: true,
          hint: sources.isEmpty && d.b('wants_paper') ? l.lawWantsPaper : null,
        ),
      ],
      if (what == 'end') ...[
        dayField('last_day', l.lawRequired(l.lawLastDay), required: true),
        textField('note', l.closeNote, lines: true),
      ],
      if (what == 'correct' || what == 'withdraw')
        textField('reason', l.approvalReason, lines: true),
      FieldError(errors['fact'] ?? errors['key']),
    ];
  }
}

/// منح الوصول إلى ملف كيان: لمن، ولماذا، وإلى متى.
class GrantForm extends StatefulWidget {
  const GrantForm({super.key, required this.id});

  final String id;

  @override
  State<GrantForm> createState() => _GrantFormState();
}

class _GrantFormState extends State<GrantForm> with ServerFields {
  final _areas = <String>{};

  Future<void> _save(J d) => save(() {
    final body = {
      for (final k in ['user', 'purpose', 'from', 'until']) k: saidOf(k),
      'areas': [
        for (final a in d.l('areas'))
          if (_areas.contains(a.str('key'))) a.str('key'),
      ],
    };
    return runWithStepUp(
      context,
      () => context.hub.law.onEntity(widget.id, 'give', body),
    );
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return WritingPage(
      key: page,
      title: l.lawGive,
      load: () => context.hub.law.access(widget.id),
      allowed: (d) => d.l('receivers').isNotEmpty,
      denied: l.lawGiveNobody,
      action: l.lawGive,
      dirty: dirty,
      saving: saving,
      onSave: _save,
      fields: (context, d) => [
        Text(
          serverText(context, d.str('name')),
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.m),
        choiceField('user', l.lawGiveTo, [
          for (final p in d.l('receivers'))
            J({'key': p.str('id'), 'label': p.str('name')}),
        ], required: true),
        textField('purpose', l.lawGiveWhy, lines: true, hint: l.lawGiveWhyMin),
        dayField('from', l.lawFromDay, hint: l.lawGiveFromHint),
        dayField('until', l.lawGiveUntil, hint: l.lawGiveUntilHint),
        Said(l.lawGiveReads, small: true),
        for (final a in d.l('areas'))
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(serverText(context, a.str('label'))),
            value: _areas.contains(a.str('key')),
            onChanged: (on) => setState(() {
              dirty = true;
              on == true
                  ? _areas.add(a.str('key'))
                  : _areas.remove(a.str('key'));
            }),
          ),
        FieldError(errors['areas']),
      ],
    );
  }
}

/// مستند مالي، أو مبلغ يُكتب بلا مستند: أيهما يحمل ما دُفع.
class _PaperOrWord extends StatelessWidget {
  const _PaperOrWord({required this.paper, required this.onChanged});

  final bool paper;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.l),
    child: Segmented<bool>(
      items: [(true, context.l.lawByPaper), (false, context.l.lawByWord)],
      value: paper,
      onChanged: onChanged,
    ),
  );
}

List<J> _papers(J d) => [
  for (final p in d.l('documents'))
    J({'key': p.str('id'), 'label': p.str('title')}),
];

/// كلفة على القضية. و[replaces] كلفة كُتبت بلا مستند ووصل مستندها.
class CaseCostForm extends StatefulWidget {
  const CaseCostForm({super.key, required this.id, this.replaces});

  final String id;
  final String? replaces;

  @override
  State<CaseCostForm> createState() => _CaseCostFormState();
}

class _CaseCostFormState extends State<CaseCostForm> with ServerFields {
  bool? _paper;

  void _start(J d) {
    final old = d
        .o('costs')
        .l('lines')
        .where((x) => x.str('id') == widget.replaces)
        .firstOrNull;
    if (old != null) {
      start('kind', old.s('kind'));
      start('note', old.s('note'));
    }
    // لم يبق مستند يُختار: يُكتب بلا مستند.
    _paper = d.l('documents').isNotEmpty && (_paper ?? true);
  }

  bool get _byPaper => widget.replaces != null || (_paper ?? false);

  Future<void> _save(J d) => save(() {
    final paper = _byPaper;
    final body = {
      'do': 'add',
      'replaces': widget.replaces,
      for (final k in [
        'kind',
        'note',
        if (paper) 'document' else ...['amount', 'currency', 'spent_on'],
      ])
        k: saidOf(k),
    };
    return sendTwin(
      context,
      'apart',
      (more) => context.hub.law.cost(widget.id, {...body, ...more}),
    );
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return WritingPage(
      key: page,
      title: widget.replaces == null ? l.lawCostAdd : l.lawCostPaper,
      load: () => context.hub.law.lawsuit(widget.id),
      onShown: _start,
      allowed: (d) =>
          d.b('may_write') &&
          (widget.replaces == null || d.l('documents').isNotEmpty),
      denied: widget.replaces == null ? l.lawCostDenied : l.lawNoPapers,
      action: l.actionSave,
      dirty: dirty,
      saving: saving,
      onSave: _save,
      fields: (context, d) => [
        choiceField('kind', l.lawCostKind, [
          for (final k in d.strings('kinds')) J({'key': k, 'label': k}),
        ], required: true),
        if (widget.replaces == null && d.l('documents').isNotEmpty)
          _PaperOrWord(
            paper: _byPaper,
            onChanged: (v) => setState(() => _paper = v),
          ),
        if (_byPaper)
          choiceField('document', l.lawPaper, _papers(d), required: true)
        else ...[
          textField('amount', l.lawAmount, number: true, max: 20),
          choiceField('currency', l.lawCurrency, [
            for (final k in d.strings('currencies')) J({'key': k, 'label': k}),
          ], required: true),
          dayField('spent_on', l.lawPaidOn, required: true, past: true),
        ],
        textField('note', l.closeNote, max: 300, lines: true),
        FieldError(errors['do'] ?? errors['replaces']),
      ],
    );
  }
}

/// دفعة لمالك من أرباح محضر معتمد.
class DividendPayForm extends StatefulWidget {
  const DividendPayForm({super.key, required this.id, this.owner});

  final String id;
  final String? owner;

  @override
  State<DividendPayForm> createState() => _DividendPayFormState();
}

class _DividendPayFormState extends State<DividendPayForm> with ServerFields {
  bool? _paper;

  void _start(J d) {
    start('owner', widget.owner);
    // لم يبق مستند يُختار: يُكتب بلا مستند.
    _paper = d.l('documents').isNotEmpty && (_paper ?? true);
  }

  Future<void> _save(J d) => save(() {
    final paper = _paper ?? false;
    final body = {
      for (final k in [
        'owner',
        if (paper) 'document' else ...['amount', 'paid_on', 'reference'],
      ])
        k: saidOf(k),
    };
    return runWithStepUp(
      context,
      () => context.hub.law.decide(widget.id, 'pay', body),
    );
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return WritingPage(
      key: page,
      title: l.lawPay,
      load: () => context.hub.law.minute(widget.id),
      onShown: _start,
      allowed: (d) => d.o('may').b('pay'),
      denied: l.lawPayDenied,
      action: l.lawPay,
      dirty: dirty,
      saving: saving,
      onSave: _save,
      fields: (context, d) {
        final div = d.o('dividend');
        return [
          choiceField(
            'owner',
            l.lawPayTo,
            ownerOptions(context, div),
            required: true,
          ),
          if (d.l('documents').isNotEmpty)
            _PaperOrWord(
              paper: _paper ?? false,
              onChanged: (v) => setState(() => _paper = v),
            ),
          if (_paper ?? false)
            choiceField('document', l.lawPaper, _papers(d), required: true)
          else ...[
            textField(
              'amount',
              l.lawAmountIn(div.str('currency')),
              number: true,
              max: 20,
            ),
            dayField('paid_on', l.lawPaidOn, required: true, past: true),
            textField('reference', l.lawPayRef, max: 120),
          ],
          FieldError(errors['do']),
        ];
      },
    );
  }
}

/// ملّاك يوم القرار بأسمائهم، وما يفرّق اسمين متشابهين، وما بقي لكل منهم.
List<J> ownerOptions(BuildContext context, J dividend) => [
  for (final o in dividend.l('owners'))
    J({
      'key': o.str('id'),
      'label': listed(context, [
        o.str('name'),
        o.str('mark'),
        o.has('left')
            ? context.l.lawLeft(
                '${money(o.str('left'))} ${dividend.str('currency')}',
              )
            : '',
      ]),
    }),
];
