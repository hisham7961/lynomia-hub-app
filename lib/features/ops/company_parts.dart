/// ما تتقاسمه شاشات الشركة (المبيعات، الدفاتر، المخزون، العملاء): صيغة الأرقام،
/// واختيار الشركة والفترة، والمتابعة بقرار إنسان، والقائمة المتصلة.
/// كل رقم نص خادمي بدقته، والأشرطة وحدها هندسة.
library;

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/config/currencies.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../modules/record_view.dart' show groupNum;

/// رقم أو تاريخ يبقى من اليسار وسط نص عربي.
String ltr(String s) => '\u2066$s\u2069';

/// مبلغ مختصر لبطاقة أو محور: دون العشرة آلاف كما هو، وفوقها بالألف والمليون
/// والمليار، و«نحو» إن أُسقط شيء. القاعدة وحالاتها واحدة مع الويب. وفي الجداول
/// والنماذج والتفصيل يبقى الرقم كاملاً ([money]).
///
/// بلا [decimals] تؤخذ منازل العملة، وما لا تُعرف عملته بمنازله كما وصل.
String shortMoney(AppLocalizations l, String raw, {int? decimals, String? of}) {
  final value = Decimal.tryParse(raw);
  if (value == null) return raw;
  final places =
      decimals ??
      currencyPlaces(of) ??
      // لا `scale`: أصفار آخر الكسر تسقط منه.
      (raw.contains('.') ? raw.length - raw.indexOf('.') - 1 : 0);
  final exact = value.round(scale: places);
  final below = exact < Decimal.zero;
  final size = exact.abs();
  String signed(String n) => ltr('${below ? '\u2212' : ''}$n');
  if (size < Decimal.fromInt(10000)) {
    return signed(groupNum(size.toStringAsFixed(places)));
  }
  final thousand = Decimal.fromInt(1000);
  var unit = 1, step = thousand;
  Decimal cut() => size.shift(-3 * unit).round(scale: 2);
  while (unit < 3 && cut() >= thousand) {
    unit++;
    step *= thousand;
  }
  final n = signed(groupNum(cut().toString(), trim: true));
  final said = switch (unit) {
    1 => l.shortThousand(n),
    2 => l.shortMillion(n),
    _ => l.shortBillion(n),
  };
  return cut() * step == size ? said : l.shortAbout(said);
}

String money(String raw, {bool sign = false}) => ltr(
  '${sign && !raw.startsWith('-') && raw.contains(RegExp('[1-9]')) ? '+' : ''}'
  '${groupNum(raw)}',
);

bool _arabic(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

/// نص خادمي: كل يوم فيه (`2026-11-01`) يبقى بترتيبه وسط العربية، والنص كله
/// بترتيبه وسط الإنجليزية، وإلا قُرئ «1 إلى 30 يوماً» مقلوباً.
String serverText(BuildContext context, String s) {
  final days = isolateDays(s);
  return s.isEmpty || _arabic(context) ? days : '\u2068$days\u2069';
}

/// أجزاء سطر واحد بفاصلة لغة الواجهة، وكل جزء في اتجاهه. والفارغ يسقط.
String listed(BuildContext context, Iterable<String> parts) {
  final live = parts.where((p) => p.isNotEmpty);
  return _arabic(context)
      ? live.join('، ')
      : live
            // ما بدأ برقم أو رمز (مبلغ وعملته) يبقى من اليسار.
            .map((p) => p.startsWith('\u2066') ? ltr(p) : '\u2068$p\u2069')
            .join(', ');
}

String isoDay(DateTime d) => d.toIso8601String().substring(0, 10);

/// يوم خادمي (`YYYY-MM-DD`) بصيغة تُقرأ.
String dayText(BuildContext context, String iso) {
  final d = DateTime.tryParse(iso);
  return d == null ? iso : context.date(d);
}

/// شهر خادمي (`YYYY-MM`) بصيغة تُقرأ.
String monthText(BuildContext context, String iso) {
  final d = DateTime.tryParse('$iso-01');
  return d == null ? iso : context.month(d);
}

/// جدول الرسم: كل رقم فيه بنصه. يُسحب أفقياً حين لا يسعه العرض، وأول عمود اسم
/// السطر.
class FigureTable extends StatelessWidget {
  const FigureTable(this.heads, this.rows, {super.key, this.strong = const {}});

  final List<String> heads;
  final List<List<String>> rows;

  /// سطور تُبرز: المجموع، أو الأسبوع الذي ينزل فيه.
  final Set<int> strong;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    Widget cell(String s, TextStyle style, {bool first = false}) => Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        first ? 0 : Gap.m,
        Gap.s,
        Gap.xs,
        Gap.s,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 230),
        child: Text(s, style: style),
      ),
    );
    return Scrollbar(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          border: TableBorder(horizontalInside: BorderSide(color: c.line)),
          children: [
            TableRow(
              children: [
                for (final (i, h) in heads.indexed)
                  cell(h, context.text.bodySmall!, first: i == 0),
              ],
            ),
            for (final (n, r) in rows.indexed)
              TableRow(
                decoration: strong.contains(n)
                    ? BoxDecoration(color: c.up)
                    : null,
                children: [
                  for (final (i, v) in r.indexed)
                    cell(
                      v,
                      context.text.bodyMedium!.copyWith(
                        color: c.ink,
                        fontWeight: i == 0 || strong.contains(n)
                            ? FontWeight.w600
                            : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      first: i == 0,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// رابط شاشة بمفاتيحها غير الفارغة.
String pathOf(String path, Map<String, String?> query) {
  final q = {
    for (final e in query.entries)
      if (e.value case final v? when v.isNotEmpty) e.key: v,
  };
  return Uri(path: path, queryParameters: q.isEmpty ? null : q).toString();
}

/// تسمية المفتاح كما أرسلها الخادم.
String labelOf(List<J> options, String key) =>
    options
        .where((o) => o.str('key') == key)
        .map((o) => o.str('label'))
        .firstOrNull ??
    '';

/// اختيار من قائمة. والطويلة (الدول، المصادر) لها بحث.
Future<String?> pickOption(
  BuildContext context,
  String title,
  List<J> options,
) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _OptionSheet(title, options),
);

class _OptionSheet extends StatefulWidget {
  const _OptionSheet(this.title, this.options);

  final String title;
  final List<J> options;

  @override
  State<_OptionSheet> createState() => _OptionSheetState();
}

class _OptionSheetState extends State<_OptionSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.trim().toLowerCase();
    final found = [
      for (final o in widget.options)
        if (o.str('label').toLowerCase().contains(q)) o,
    ];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .7,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
            children: [
              Text(widget.title, style: context.text.titleLarge),
              const SizedBox(height: Gap.m),
              if (widget.options.length > 12)
                TextField(
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    hintText: context.l.pickSearch,
                    prefixIcon: const Icon(LynIcons.search),
                  ),
                ),
              for (final o in found)
                LynRow(
                  title: o.str('label'),
                  titleLines: 3,
                  onTap: () => Navigator.pop(context, o.str('key')),
                ),
              if (found.isEmpty) Said(context.l.pickNone),
            ],
          ),
        ),
      ),
    );
  }
}

/// فترة يحددها القارئ، بمفاتيح الرابط، أو null إن عاد بلا اختيار.
Future<Map<String, String>?> pickRange(
  BuildContext context, {
  String from = '',
  String to = '',
}) async {
  final now = DateTime.now();
  final first = DateTime(now.year - 5);
  final a = DateTime.tryParse(from), b = DateTime.tryParse(to);
  final r = await showDateRangePicker(
    context: context,
    firstDate: first,
    lastDate: now,
    initialDateRange:
        a == null || b == null || a.isBefore(first) || b.isAfter(now)
        ? null
        : DateTimeRange(start: a, end: b),
  );
  return r == null
      ? null
      : {
          'period': 'custom',
          'from': isoDay(r.start),
          'to': isoDay(r.end),
          'span': '',
        };
}

Future<String?> pickDay(BuildContext context, String current) async {
  final now = DateTime.now();
  final first = DateTime(now.year - 5);
  final at = DateTime.tryParse(current);
  final d = await showDatePicker(
    context: context,
    initialDate: at == null || at.isAfter(now) || at.isBefore(first) ? now : at,
    firstDate: first,
    lastDate: now,
  );
  return d == null ? null : isoDay(d);
}

/// الشركة (حين تتعدد) والفترة والمقارنة — مما أتاحه الخادم في [d].
class PeriodChips extends StatelessWidget {
  const PeriodChips(
    this.d, {
    super.key,
    required this.onSet,
    this.more = const [],
  });

  final J d;
  final ValueChanged<Map<String, String>> onSet;
  final List<Widget> more;

  Future<void> _pick(
    BuildContext context,
    String key,
    String title,
    List<J> of,
  ) async {
    final f = d.o('filters');
    final v = await pickOption(context, title, of);
    if (v == null || !context.mounted) return;
    if (key != 'period' || v != 'custom') return onSet({key: v});
    final range = await pickRange(
      context,
      from: f.str('from'),
      to: f.str('to'),
    );
    if (range != null) onSet(range);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final f = d.o('filters');
    return Wrap(
      spacing: Gap.s,
      runSpacing: Gap.s,
      children: [
        if (d.l('companies').length > 1)
          LinkChip(
            labelOf(d.l('companies'), f.str('company')),
            icon: LynIcons.building2,
            onTap: () =>
                _pick(context, 'company', l.salesCompany, d.l('companies')),
          ),
        LinkChip(
          f.str('period') == 'custom'
              ? l.salesFromTo(ltr(f.str('from')), ltr(f.str('to')))
              : labelOf(d.l('periods'), f.str('period')),
          icon: LynIcons.calendarDays,
          onTap: () => _pick(context, 'period', l.salesPeriod, d.l('periods')),
        ),
        LinkChip(
          labelOf(d.l('comparisons'), f.str('compare')),
          icon: LynIcons.arrowUpDown,
          onTap: () =>
              _pick(context, 'compare', l.salesCompare, d.l('comparisons')),
        ),
        ...more,
      ],
    );
  }
}

/// الشركة وحدها — لشاشات لا فترة لها. لا يظهر لمن له شركة واحدة.
class CompanyChip extends StatelessWidget {
  const CompanyChip(this.d, {super.key, required this.onPick});

  final J d;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => d.l('companies').length < 2
      ? const SizedBox.shrink()
      : Align(
          alignment: AlignmentDirectional.centerStart,
          child: LinkChip(
            labelOf(d.l('companies'), d.str('company')),
            icon: LynIcons.building2,
            onTap: () async {
              final v = await pickOption(
                context,
                context.l.salesCompany,
                d.l('companies'),
              );
              if (v != null) onPick(v);
            },
          ),
        );
}

/// رقم كبير يصغر ليسع سطره بدل أن ينكسر.
class BigFigure extends StatelessWidget {
  const BigFigure(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, style: style ?? context.text.displaySmall),
  );
}

/// مبلغ بطاقة: مختصر، وقارئ الشاشة يسمعه كاملاً. وبلمسه يظهر كاملاً، إلا بطاقة
/// يفتح لمسها تفصيله ([opens]) فهو فيه كامل.
class MoneyFigure extends StatefulWidget {
  const MoneyFigure(
    this.raw,
    this.currency, {
    super.key,
    this.style,
    this.decimals,
    this.opens = false,
  });

  final String raw, currency;
  final TextStyle? style;
  final int? decimals;
  final bool opens;

  @override
  State<MoneyFigure> createState() => _MoneyFigureState();
}

class _MoneyFigureState extends State<MoneyFigure> {
  bool _whole = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final whole = '${money(w.raw)} ${w.currency}'.trim();
    final short =
        '${shortMoney(context.l, w.raw, decimals: w.decimals, of: w.currency)}'
                ' ${w.currency}'
            .trim();
    final figure = Semantics(
      label: whole,
      excludeSemantics: true,
      child: BigFigure(_whole ? whole : short, style: w.style),
    );
    return w.opens || whole == short
        ? figure
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _whole = !_whole),
            child: figure,
          );
  }
}

/// شريط من بدء السطر بنسبة [part] من عرضه.
class PartBar extends StatelessWidget {
  const PartBar(this.part, this.color, {super.key, this.height = 12});

  final double part;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: FractionallySizedBox(
      widthFactor: part.clamp(.005, 1),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadiusDirectional.horizontal(
            end: Radius.circular(3),
          ),
        ),
      ),
    ),
  );
}

/// قيمة وعلامة على مقياس واحد يبدأ من الصفر: أيام التغطية وموعد الوصول، أو أيام
/// الصمت والفجوة المعتادة.
class ScaleBar extends StatelessWidget {
  const ScaleBar({
    super.key,
    required this.value,
    required this.max,
    required this.color,
    this.mark,
  });

  final double value;
  final double max;
  final double? mark;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    double at(double v) => max <= 0 ? 0 : (v / max).clamp(0, 1).toDouble();
    return ExcludeSemantics(
      child: SizedBox(
        height: 20,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              Container(
                height: 10,
                decoration: BoxDecoration(
                  color: c.up,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              if (value > 0)
                Container(
                  width: (box.maxWidth * at(value)).clamp(4, box.maxWidth),
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              if (mark case final m?)
                PositionedDirectional(
                  start: (box.maxWidth - 3) * at(m),
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: c.ink,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: c.card, width: .5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// سطر حساب: ما هو، وكم. الرقم لا يُقص؛ التسمية تلتف.
class FigureRow extends StatelessWidget {
  const FigureRow(
    this.label,
    this.value, {
    super.key,
    this.note,
    this.strong = false,
  });

  final String label;
  final String value;
  final String? note;
  final bool strong;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: strong
                      ? context.text.titleSmall
                      : context.text.bodyMedium,
                ),
                if (note != null) Text(note!, style: context.text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: Gap.m),
          Text(
            value,
            style: context.text.titleSmall!.copyWith(
              fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}

/// رقم مجهول: عنوانه، وسببه كما قاله الخادم. لا صفر.
class UnknownPanel extends StatelessWidget {
  const UnknownPanel(this.title, this.reason, {super.key});

  final String title;
  final String? reason;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.text.titleMedium),
        if (reason?.isNotEmpty ?? false) ...[
          const SizedBox(height: Gap.s),
          Text(serverText(context, reason!), style: context.text.bodyMedium),
        ],
      ],
    ),
  );
}

/// اسم وحاله: متجاوران حيث يتسع السطر، وإلا فالحال تحت الاسم كاملاً بلا قص.
class NameWithState extends StatelessWidget {
  const NameWithState(this.name, this.state, {super.key, required this.tone});

  final String name, state;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final title = Text(
      serverText(context, name),
      style: context.text.titleSmall,
    );
    final pill = StatusPill(state, tone: tone);
    final tight =
        MediaQuery.textScalerOf(context).scale(360) >
        MediaQuery.sizeOf(context).width;
    return tight
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              const SizedBox(height: Gap.xs),
              pill,
              const SizedBox(height: Gap.xs),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: title),
              const SizedBox(width: Gap.s),
              pill,
            ],
          );
  }
}

/// تفصيل يُفتح في مكانه تحت سطره، فلا تُترك القائمة لأجله. و[label] ما يقوله
/// قارئ الشاشة عنه.
class Fold extends StatefulWidget {
  const Fold({
    super.key,
    required this.label,
    required this.header,
    required this.child,
  });

  final String label;
  final Widget header, child;

  @override
  State<Fold> createState() => _FoldState();
}

class _FoldState extends State<Fold> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return LynResize(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            hint: widget.label,
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              borderRadius: BorderRadius.circular(Corner.small),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    Expanded(child: widget.header),
                    const SizedBox(width: Gap.s),
                    RotatedBox(
                      quarterTurns: _open ? 2 : 0,
                      child: Icon(
                        LynIcons.chevronDown,
                        size: 18,
                        color: c.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.only(top: Gap.xs),
              child: widget.child,
            ),
        ],
      ),
    );
  }
}

/// من أين جاءت الأرقام: تعريفها، وملاحظات الخادم، وحتى متى اكتمل الاستيراد.
class SourcePanel extends StatelessWidget {
  const SourcePanel(this.lines, {super.key, this.through});

  final List<String> lines;
  final DateTime? through;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(l.figuresSource),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final s in lines.where((s) => s.isNotEmpty))
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.s),
                  child: Text(
                    serverText(context, s),
                    style: context.text.bodySmall,
                  ),
                ),
              Text(
                through == null
                    ? l.figuresNotThrough
                    : l.salesThrough(
                        '${context.date(through!)} ${context.clock(through!)}',
                      ),
                style: context.text.bodySmall!.copyWith(color: context.lyn.ink),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// المتابعة: مهمة قائمة، أو اقتراح يعتمده إنسان أو يرفضه بسبب، أو مهمة يفتحها
/// بنفسه. الكتابة مرة واحدة: الزر يُقفل حتى يعود الرد، والإعادة بمفتاحها.
class FollowUp extends StatefulWidget {
  const FollowUp(
    this.f, {
    super.key,
    required this.about,
    required this.create,
    required this.reject,
    required this.reload,
    required this.ownTitle,
    required this.proposedNote,
    required this.rejected,
    this.exists,
  });

  final J f;

  /// ما تخصه هذه المتابعة (الشركة، والموضوع إن تعدد): ما كُتب له لا يُعرض لغيره.
  final String about;
  final Future<J> Function(Map<String, String?> input) create;
  final Future<J> Function(String reason) reject;
  final Future<void> Function() reload;
  final String ownTitle;
  final String proposedNote;
  final String rejected;

  /// ما يُقال حين يجد الخادم مهمة مفتوحة قبل هذه.
  final String? exists;

  @override
  State<FollowUp> createState() => _FollowUpState();
}

class _FollowUpState extends State<FollowUp> with ActsOnce {
  @override
  Future<void> reread() => widget.reload();

  /// [about] لما فُتحت له الورقة: رد شركة أخرى قد يصل وهي مفتوحة.
  Future<void> _create(FollowUp about) => once(() async {
    final l = context.l;
    final input = await askTask(context, about.f.o('draft'), [
      for (final u in about.f.l('assignees')) (u.str('id'), u.str('name')),
    ]);
    if (input == null || !mounted) return false;
    J? r;
    final ok = await lynRun(context, () async => r = await about.create(input));
    if (ok && mounted) {
      lynToast(
        context,
        // رد محفوظ بلا `created` لا يقول أجديدة هي: تُقال المهمة وحدها.
        !r!.has('created')
            ? l.figuresTaskKept
            : r!.b('created')
            ? l.salesTaskCreated
            : about.exists ?? l.figuresTaskExists,
      );
    }
    return true;
  });

  /// سبب كُتب ولم يصل: يعود إلى خانة ما كُتب له.
  final _why = <String, String>{};

  Future<void> _reject(FollowUp about) => once(() async {
    final l = context.l;
    final why = await lynPrompt(
      context,
      title: l.salesReject,
      label: l.salesRejectWhy,
      action: l.salesReject,
      initial: _why[about.about],
      maxLines: 3,
      maxLength: 290,
    );
    if (why == null || !mounted) return false;
    _why[about.about] = why;
    if (await lynRun(context, () => about.reject(why), done: about.rejected)) {
      _why.remove(about.about);
    }
    return true;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = widget.f.o('task'), d = widget.f.o('draft');
    final proposed = widget.f.b('proposed');
    Widget task() => LynRow(
      title: t.str('title'),
      titleLines: 2,
      trailing: StatusPill(t.str('status')),
      onTap: () => context.push('/r/tasks/${t.str('id')}'),
    );
    final last = t.has('id') && !t.b('open');
    final Widget body;
    final String title;
    if (t.b('open')) {
      title = l.salesTaskOpen;
      body = task();
    } else if (widget.f.b('taken')) {
      title = l.salesTaskOpen;
      body = Text(l.salesTaskTaken, style: context.text.bodyMedium);
    } else if (widget.f.has('draft')) {
      title = proposed ? l.salesProposed : widget.ownTitle;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(d.str('title'), style: context.text.titleMedium),
          const SizedBox(height: Gap.s),
          Text(
            proposed ? widget.proposedNote : l.figuresOneTask,
            style: context.text.bodySmall,
          ),
          const SizedBox(height: Gap.l),
          FilledButton(
            onPressed: busy ? null : () => _create(widget),
            child: Text(proposed ? l.salesReview : l.salesCreateTask),
          ),
          if (proposed)
            TextButton(
              onPressed: busy ? null : () => _reject(widget),
              child: Text(l.salesReject),
            ),
        ],
      );
    } else if (last) {
      title = l.figuresLastTask;
      body = task();
    } else {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(title),
        Panel(child: body),
      ],
    );
  }
}

/// مهمة يكتبها إنسان من [draft] (`title` · `due` · `body`): عنوانها ومن لها
/// وموعدها، أو null إن عاد.
Future<Map<String, String?>?> askTask(
  BuildContext context,
  J draft,
  List<(String, String)> people,
) => showModalBottomSheet<Map<String, String?>>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _TaskSheet(draft, people),
);

class _TaskSheet extends StatefulWidget {
  const _TaskSheet(this.draft, this.people);

  final J draft;
  final List<(String, String)> people;

  @override
  State<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<_TaskSheet> {
  late final J _d = widget.draft;
  late final _title = TextEditingController(text: _d.str('title'));
  late DateTime _due = DateTime.tryParse(_d.str('due')) ?? DateTime.now();
  late String _who = widget.people.any((p) => p.$1 == _d.str('assignee_id'))
      ? _d.str('assignee_id')
      : '';
  bool _sent = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _send() {
    if (_sent) return; // لمستان متتاليتان لا تُغلقان ما تحت الورقة
    _sent = true;
    Navigator.pop(context, {
      'title': _title.text.trim(),
      'assignee_id': _who.isEmpty ? null : _who,
      'due': isoDay(_due),
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Gap.l,
        0,
        Gap.l,
        MediaQuery.viewInsetsOf(context).bottom + Gap.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            inputFormatters: const [ServerLimit(200)],
            buildCounter: limitCounter(_title, 200),
            maxLines: null,
            decoration: InputDecoration(labelText: l.salesTaskTitle),
          ),
          const SizedBox(height: Gap.s),
          DropdownButtonFormField<String>(
            initialValue: _who,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.salesTaskWho),
            items: [
              DropdownMenuItem(value: '', child: Text(l.salesTaskNobody)),
              for (final (id, name) in widget.people)
                DropdownMenuItem(value: id, child: Text(name)),
            ],
            onChanged: (v) => _who = v ?? '',
          ),
          const SizedBox(height: Gap.m),
          OutlinedButton.icon(
            onPressed: () async {
              final now = DateTime.now();
              final d = await showDatePicker(
                context: context,
                initialDate: _due.isBefore(now) ? now : _due,
                firstDate: now,
                lastDate: DateTime(now.year + 2),
              );
              if (d != null) setState(() => _due = d);
            },
            icon: const Icon(LynIcons.calendarDays, size: 18),
            label: Text(l.salesTaskDue(context.date(_due))),
          ),
          const SizedBox(height: Gap.m),
          Text(_d.str('body'), style: context.text.bodySmall),
          const SizedBox(height: Gap.l),
          ListenableBuilder(
            listenable: _title,
            builder: (_, _) => FilledButton(
              onPressed: _title.text.trim().isEmpty ? null : _send,
              child: Text(l.salesCreateTask),
            ),
          ),
        ],
      ),
    );
  }
}

/// فعل واحد حتى يعود رده، ثم يُقرأ الحال من جديد. و[once] تعيد القراءة متى
/// أُرسل شيء، قُبل أو رُدّ: المردود قد يكون لأن غيره سبق إليه.
mixin ActsOnce<W extends StatefulWidget> on State<W> {
  bool busy = false;

  /// ما كان معروضاً قد حُسم. ولا يُنفى إلا حين يعود صاحبه عن تأكيد هويته.
  bool acted = true;

  Future<void> reread();

  /// يُقرأ [view] بعد الفعل: وما حُسم لا يبقى معروضاً إن لم يُقرأ.
  Future<void> shown(LoadViewState<Object?>? view) async =>
      view?.reload(acted: acted);

  /// يُفتح [path] ثم يُقرأ ما هنا: وما حُفظ هناك كفعل هنا.
  Future<void> visit(String path) async {
    final saved = await context.push(path);
    if (mounted) await changed(acted: saved != null);
  }

  /// تغيّر هنا أو في جزء من الشاشة ([acted])، أو يُقرأ ما قد يكون جدّ: وما لم
  /// يُفعل شيء لا تُقفل له الأزرار.
  Future<void> changed({bool acted = true}) async {
    this.acted = acted;
    await (busy || !acted ? reread() : once(() async => true));
  }

  Future<void> once(Future<bool> Function() op) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (await op() && mounted) await reread();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// فعل بلا حقول: يُرسل ويُقال ما جرى.
  Future<void> act(Future<Object?> Function() op, {String? done}) =>
      once(() async {
        await tell(op, done: done);
        return true;
      });

  /// يُقال [done]، أو ما قاله الخادم نفسه (`said`): جملته أدق مما يُكتب هنا.
  Future<bool> tell(Future<Object?> Function() op, {String? done}) async {
    Object? r;
    Future<void> send() async {
      acted = true;
      try {
        r = await op();
      } on ApiException catch (e) {
        acted = e.code != ApiErrorCode.stepUpRequired;
        rethrow;
      }
    }

    if (!await lynRun(context, send, done: done)) return false;
    if (r case {'said': final String said} when done == null && mounted) {
      lynToast(context, serverText(context, said));
    }
    return true;
  }

  /// ما كُتب ولم يصل يعود إلى خانته.
  final Map<String, String> _written = {};

  /// فعل بسبب مكتوب. و[key] ما يخصه السبب: سبب سطر لا يظهر لسطر غيره.
  Future<void> actWhy(
    String key,
    Future<Object?> Function(String why) op, {
    required String title,
    required String label,
    required String action,
    String? helper,
    String? done,
    int maxLength = 500,
    int minLength = 5,
    bool required = true,
  }) => once(() async {
    final why = await lynPrompt(
      context,
      title: title,
      label: label,
      action: action,
      helper: helper,
      initial: _written[key],
      maxLines: 3,
      maxLength: maxLength,
      minLength: minLength,
      required: required,
    );
    if (why == null || !mounted) return false;
    _written[key] = why;
    if (await tell(() => op(why), done: done)) _written.remove(key);
    return true;
  });
}

/// ما رُدّ من كل حقل بنصه، أو فارغ حين لا يكون الرفض من الحقول.
Map<String, String> refusedOf(BuildContext context, ApiException e) => {
  if (e.code == ApiErrorCode.validationFailed)
    for (final f in e.fieldErrors.entries)
      if (f.value.isNotEmpty) f.key: serverText(context, f.value.first),
};

/// قيمة بنوعها كما قاله الخادم. والغائبة مجهولة، لا صفر.
String factText(BuildContext context, J f) {
  final v = f.s('value');
  if (v == null) return context.l.stockUnknown;
  return switch (f.str('type')) {
    'money' => listed(context, ['${money(v)} ${f.str('currency')}'.trim()]),
    'percent' => ltr('$v%'),
    'number' => money(v),
    'day' => dayText(context, v),
    _ => serverText(context, v),
  };
}

/// نص تحت عنوانه داخل لوح: قاعدة، أو سبب، أو ما يُعمل.
class Said extends StatelessWidget {
  const Said(this.text, {super.key, this.head, this.small = false});

  final String text;
  final String? head;
  final bool small;

  @override
  Widget build(BuildContext context) => text.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: Gap.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (head != null) Text(head!, style: context.text.bodySmall),
              Text(
                serverText(context, text),
                style: small ? context.text.bodySmall : context.text.bodyMedium,
              ),
            ],
          ),
        );
}

/// باب في شاشة لا يقول ردها أهو له: يُسأل الخادم عنه، ويظهر حين يجيب. ويُسأل
/// من جديد كلما قُرئت الشاشة. والمنع وحده «لا»، أما الانقطاع فيبقى ما كان.
mixin QuietDoor<W extends StatefulWidget> on State<W> {
  J? answer;
  late Object _of = of;
  int _gen = 0;

  /// المقروء الذي يقف الباب فيه.
  Object get of;

  Future<J> ask();

  @override
  void initState() {
    super.initState();
    _of = of;
    load();
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(_of, of)) return;
    _of = of;
    load();
  }

  Future<void> load() async {
    final gen = ++_gen;
    try {
      final d = await ask();
      if (mounted && gen == _gen) setState(() => answer = d);
    } on ApiException catch (e) {
      if (mounted && gen == _gen && isWithdrawn(e)) {
        setState(() => answer = null);
      }
    } on NetworkException {
      // لا جواب: يُسأل مع القراءة التالية.
    }
  }
}

/// اختيارات الشاشة: ما طُلب، وما بُني عليه المعروض. فاختيار رُدّ أو انقطع لا
/// يصف ما على الشاشة، ولا يعلق بما يُختار بعده.
class Picks {
  Picks(Map<String, String> first) : _asked = {...first}, shown = {...first};

  Map<String, String> _asked, shown;
  bool _failed = false;

  /// رقم الطلب: الاختيار نفسه قد يُطلب مرتين، والمعروض رد آخرهما.
  int _gen = 0;

  void set(Map<String, String> change) {
    _asked = {..._failed ? shown : _asked, ...change};
    _failed = false;
  }

  Future<J> Function(Map<String, String> q)? _op;

  /// رُفض ما طُلب: أيبقى المعروض؟ المعروض نفسه إن رُفض لا يبقى. وإن رُفض غيره
  /// سُئل الخادم عن المعروض الآن، وعاد هو المطلوب في القراءة التالية.
  Future<bool> stands() async {
    Map<String, String> said(Map<String, String> q) => {
      for (final e in q.entries)
        if (e.value.isNotEmpty) e.key: e.value,
    };
    final gen = _gen;
    if (mapEquals(said(_asked), said(shown))) return false;
    try {
      await _op!(shown);
    } on Object catch (e) {
      if (isWithdrawn(e)) return false;
    }
    if (gen == _gen) {
      _asked = shown;
      _failed = false;
    }
    return true;
  }

  Future<J> load(Future<J> Function(Map<String, String> q) op) async {
    _op = op;
    final q = _asked, gen = ++_gen;
    _failed = false;
    try {
      final d = await op(q);
      if (gen == _gen) shown = q;
      return d;
    } on Object {
      if (gen == _gen) _failed = true;
      rethrow;
    }
  }
}

/// قائمة متصلة: الصفحة الأولى مع الشاشة، وما بعدها يُلحق بها. وما بعدها صفحات
/// المعروض، لا صفحات اختيار لم يصل رده.
mixin PagedItems<W extends StatefulWidget> on State<W> {
  late final Picks picks = Picks(firstPicks);
  final List<J> _more = [];

  /// [_gen] القائمة المعروضة، و[_asking] التي تُطلب صفحتها الآن.
  int _page = 1, _gen = 0, _loads = 0;
  int? _asking;

  Map<String, String> get firstPicks;

  Future<J> fetchPage(Map<String, String> q);

  Future<J> loadFirst() async {
    final load = ++_loads;
    final d = await picks.load((q) => fetchPage({...q, 'page': '1'}));
    if (load == _loads) {
      _gen++;
      _more.clear();
      _page = 1;
    }
    return d;
  }

  List<J> itemsOf(J d) => [...d.l('items'), ..._more];

  Future<void> _next() async {
    if (_asking == _gen) return;
    final gen = _asking = _gen;
    await lynRun(context, () async {
      final d = await fetchPage({...picks.shown, 'page': '${_page + 1}'});
      if (!mounted || gen != _gen) return;
      setState(() {
        _page++;
        _more.addAll(d.l('items'));
      });
    });
    if (_asking == gen) _asking = null;
  }

  Widget moreButton(J d) => _page < d.i('pages')
      ? TextButton(onPressed: _next, child: Text(context.l.loadMore))
      : const SizedBox.shrink();
}

/// وسائط رابط كما أرسلها الخادم.
Map<String, String> paramsOf(J of, String key) => {
  for (final e in of.o(key).m.entries)
    if (e.value != null) e.key: '${e.value}',
};
