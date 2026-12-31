/// ما تتقاسمه شاشات الملف القانوني: الموعد، وسطر المال، والحقيقة، وحقول النماذج.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/step_up_flow.dart';
import '../../core/ui/writing.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../ops/company_parts.dart';
import '../ops/compliance_screens.dart' show whenText;

const kLaw = '⚖';

String entityPath(String id) => '/ops/law/entities/$id';

/// موعد قانوني: ماذا، ومتى، وما المطلوب ممن يملكه. [here] الصفحة المفتوحة، فلا
/// يفتح السطر نفسه.
class LawDateRow extends StatelessWidget {
  const LawDateRow(this.d, {super.key, this.here, this.onBack});

  final J d;
  final String? here;

  /// يُقرأ الحال من جديد بعد العودة من بابه.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final id = d.s('id') ?? d.s('entity_id');
    final path = id == null || id == here
        ? null
        : d.has('id')
        ? '/r/${d.str('module')}/$id'
        : entityPath(id);
    return LynRow(
      icon: LynIcons.calendarDays,
      tone: d.b('late')
          ? Tone.bad
          : d.b('near')
          ? Tone.warn
          : Tone.neutral,
      title: serverText(context, d.str('title')),
      titleLines: 3,
      subtitle: [
        listed(context, [
          serverText(context, d.str('kind')),
          serverText(context, d.str('authority')),
        ]),
        whenText(
          context,
          d.s('day'),
          d.i('days'),
          next: l.lawOn,
          was: l.lawWas,
        ),
        serverText(context, d.str('why')),
        serverText(context, d.str('act')),
      ].where((s) => s.isNotEmpty).join('\n'),
      subtitleLines: 8,
      onTap: path == null
          ? null
          : () async {
              await context.push(path);
              onBack?.call();
            },
    );
  }
}

/// سطر مال: كلفة قضية أو دفعة من الأرباح. ما دُفع وما لم يُدفع لا يُجمعان، وما
/// حُجب مستنده لا يُقال صفراً.
class SpendTile extends StatelessWidget {
  const SpendTile(
    this.x, {
    super.key,
    required this.title,
    this.more = const [],
    this.actions = const [],
  });

  final J x;
  final String title;
  final List<String> more;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final state = x.str('state'), doc = x.o('document');
    String cash(String k) => x.has(k)
        ? '${money(x.str(k))} ${x.str('currency')}'.trim()
        : l.stockUnknown;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FigureRow(
            serverText(context, title),
            state == 'owed' ? cash('owed') : cash('paid'),
            note: [
              listed(context, [
                switch (state) {
                  'paid' => l.lawPaid,
                  'owed' => l.lawOwed,
                  'part' => l.lawPart(cash('owed')),
                  'word' => l.lawWord,
                  'unseen' => l.lawUnseen,
                  'void' => l.lawVoid,
                  _ => l.lawStateUnknown,
                },
                if (x.has('day')) dayText(context, x.str('day')),
                if (doc.has('number')) l.lawPaperNo(ltr(doc.str('number'))),
              ]),
              serverText(context, x.str('why')),
              ...more,
              if (x.has('by')) l.lawWroteBy(x.str('by')),
            ].where((s) => s.isNotEmpty).join('\n'),
          ),
          if (actions.isNotEmpty)
            Wrap(spacing: Gap.s, runSpacing: Gap.xs, children: actions),
        ],
      ),
    );
  }
}

/// حقيقة كما كُتبت: قيمتها ومدتها ومن أين جاءت.
class FactTile extends StatelessWidget {
  const FactTile(this.f, {super.key, this.title, this.onTap});

  final J f;
  final String? title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final source = f.o('source');
    final lines = [
      for (final d in f.l('details'))
        '${serverText(context, d.str('label'))}: '
            '${serverText(context, d.str('text'))}',
      f.has('to')
          ? f.has('from')
                ? l.salesFromTo(
                    dayText(context, f.str('from')),
                    dayText(context, f.str('to')),
                  )
                : l.lawUntil(dayText(context, f.str('to')))
          : f.has('from')
          ? l.lawFrom(dayText(context, f.str('from')))
          : '',
      if (source.has('title'))
        l.lawSource(serverText(context, source.str('title')))
      else if (f.b('source_hidden'))
        l.lawSourceHidden
      else if (f.b('unsourced'))
        l.lawUnsourced,
      serverText(context, f.str('note')),
    ].where((s) => s.isNotEmpty);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              serverText(context, title ?? f.str('text')),
              style: context.text.titleSmall,
            ),
            Text(lines.join('\n'), style: context.text.bodySmall),
            Text(
              serverText(context, f.str('grade_label')),
              style: context.text.bodySmall!.copyWith(
                color: context.lyn.fg(
                  f.str('grade') == 'verified' ? Tone.ok : Tone.neutral,
                ),
              ),
            ),
            if (source.has('id'))
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => context.push(
                    '/r/${source.str('module')}/${source.str('id')}',
                  ),
                  child: Text(l.lawOpenSource),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// الفرق بين ما في الملف وما في صفحة الشركة.
class DifferenceList extends StatelessWidget {
  const DifferenceList(this.rows, {super.key});

  final List<J> rows;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // جانبان تحت بعضهما: عمود خارج الشاشة لا يُحكم على ما فيه.
    Widget side(J x, String head, String key) {
      final v = x.s(key);
      return Text(
        '$head: ${v == null
            ? l.lawNotWritten
            : x.str('key').endsWith('_on')
            ? dayText(context, v)
            : serverText(context, v)}',
        style: x.b('differs')
            ? context.text.titleSmall
            : context.text.bodyMedium,
      );
    }

    return Panel.rows([
      for (final x in rows)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.l,
            vertical: Gap.m,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              x.b('differs')
                  ? NameWithState(x.str('label'), l.lawDiffers, tone: Tone.warn)
                  : Text(
                      serverText(context, x.str('label')),
                      style: context.text.bodySmall,
                    ),
              side(x, l.lawHere, 'here'),
              side(x, l.lawThere, 'there'),
            ],
          ),
        ),
    ]);
  }
}

/// يُرسل، وإن قال الخادم إن مثله مكتوب (رفض على [field]) يُسأل الإنسان مرة ثم
/// يُرسل بما قال. و null إن عاد عنه.
Future<J?> sendTwin(
  BuildContext context,
  String field,
  Future<J> Function(Map<String, String> more) op,
) async {
  try {
    return await runWithStepUp(context, () => op(const {}));
  } on ApiException catch (e) {
    final twin = e.code == ApiErrorCode.validationFailed
        ? e.fieldErrors[field]?.firstOrNull
        : null;
    if (twin == null || !context.mounted) rethrow;
    final l = context.l;
    if (!await lynConfirm(
          context,
          title: l.lawTwinTitle,
          body: serverText(context, twin),
          action: l.lawTwinGo,
          cancel: l.actionCancel,
        ) ||
        !context.mounted) {
      return null;
    }
    return runWithStepUp(context, () => op({field: '1'}));
  }
}

/// حقول نموذج يصفه الخادم: قيمها كما بدأها، وما كتبه الإنسان يغلبها ويبقى ولو
/// قُرئ النموذج من جديد.
mixin ServerFields<W extends StatefulWidget> on State<W> {
  final _texts = <String, TextEditingController>{};
  final _said = <String, String>{};
  final _touched = <String>{};
  Map<String, String> errors = const {};
  bool dirty = false, saving = false;
  final page = GlobalKey<WritingPageState>();

  @override
  void dispose() {
    for (final c in _texts.values) {
      c.dispose();
    }
    super.dispose();
  }

  String saidOf(String key) => _said[key] ?? '';

  /// ما بدأ به الخادم، حيث لم يكتب الإنسان بعد.
  void start(String key, String? value) {
    if (_touched.contains(key)) return;
    _said[key] = value ?? '';
    final c = _texts[key];
    if (c != null && c.text != _said[key]) c.text = _said[key]!;
  }

  void say(String key, String value) => setState(() {
    _said[key] = value;
    _touched.add(key);
    dirty = true;
    errors = {...errors}..remove(key);
  });

  /// الحفظ مرة واحدة، وما رُدّ بجانب حقله، وما كُتب يبقى.
  Future<void> save(Future<J?> Function() op) async {
    if (saving) return;
    setState(() {
      saving = true;
      errors = const {};
    });
    try {
      final r = await op();
      if (r == null || !mounted) return;
      dirty = false;
      if (r.has('said')) lynToast(context, serverText(context, r.str('said')));
      closePage(context, r.s('id'));
    } on ApiException catch (e) {
      if (!mounted) return;
      final refused = refusedOf(context, e);
      setState(() => errors = refused);
      lynToast(context, describeError(context, e), error: true);
      if (refused.isEmpty) await page.currentState?.reload();
    } on NetworkException catch (e) {
      // إعادة الحفظ نفسه تحمل مفتاحه: لا سجلان.
      if (mounted) lynToast(context, describeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget textField(
    String key,
    String label, {
    int max = 500,
    bool lines = false,
    bool number = false,
    String? hint,
  }) {
    final c = _texts.putIfAbsent(
      key,
      () => TextEditingController(text: saidOf(key)),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.l),
      child: TextField(
        key: ValueKey('law-$key'),
        controller: c,
        minLines: lines ? 3 : 1,
        maxLines: lines ? null : 1,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        textDirection: number ? TextDirection.ltr : null,
        inputFormatters: [if (number) latinDigits, ServerLimit(max)],
        buildCounter: limitCounter(c, max, near: true),
        onChanged: (v) => say(key, v),
        decoration: InputDecoration(
          labelText: label,
          helperText: hint,
          helperMaxLines: 4,
          alignLabelWithHint: lines,
          errorText: errors[key],
          errorMaxLines: 4,
        ),
      ),
    );
  }

  Widget choiceField(
    String key,
    String label,
    List<J> options, {
    bool required = false,
    String? hint,
  }) {
    final v = saidOf(key);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.l),
      child: InkWell(
        key: ValueKey('law-$key'),
        onTap: () async {
          final to = await pickOption(context, label, options);
          if (to != null && mounted) say(key, to);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            helperText: hint,
            helperMaxLines: 4,
            errorText: errors[key],
            errorMaxLines: 4,
            suffixIcon: v.isEmpty || required
                ? const Icon(LynIcons.chevronDown)
                : IconButton(
                    tooltip: context.l.fieldClear,
                    icon: const Icon(LynIcons.close, size: 18),
                    onPressed: () => say(key, ''),
                  ),
          ),
          child: Text(
            v.isEmpty
                ? context.l.lawChoose
                : switch (labelOf(options, v)) {
                    '' => v,
                    final s => serverText(context, s),
                  },
          ),
        ),
      ),
    );
  }

  Widget dayField(
    String key,
    String label, {
    bool required = false,
    bool past = false,
    String? hint,
  }) {
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.l),
      child: DayField(
        key: ValueKey('law-$key'),
        label,
        value: DateTime.tryParse(saidOf(key)),
        first: DateTime(1900),
        last: past ? now : DateTime(now.year + 60),
        clearable: !required,
        hint: hint,
        error: errors[key],
        onChanged: (d) => say(key, d == null ? '' : isoDay(d)),
      ),
    );
  }

  /// حقل كما وصفه الخادم. و[at] مفتاحه هنا وفي أخطائه.
  Widget field(J f, String at) {
    final label = f.b('required')
        ? context.l.lawRequired(f.str('label'))
        : f.str('label');
    return switch (f.str('type')) {
      'choice' => choiceField(
        at,
        label,
        f.l('options'),
        required: f.b('required'),
      ),
      'date' => dayField(at, label, required: f.b('required')),
      final t => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          textField(
            at,
            label,
            number: const {
              'amount',
              'percent',
              'whole',
              'four',
              'day',
            }.contains(t),
            lines: f.str('key') == 'notes',
            max: f.str('key') == 'notes' ? 5000 : 500,
          ),
          if (f.strings('suggestions').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.l),
              child: Wrap(
                spacing: Gap.s,
                runSpacing: Gap.xs,
                children: [
                  for (final s in f.strings('suggestions'))
                    ActionChip(
                      label: Text(s),
                      onPressed: () {
                        _texts[at]?.text = s;
                        say(at, s);
                      },
                    ),
                ],
              ),
            ),
        ],
      ),
    };
  }
}
