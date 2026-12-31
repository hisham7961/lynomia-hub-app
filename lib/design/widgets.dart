/// مكوّنات LDS الأساسية — لوح، رأس قسم، سطر، حالة، شريط مؤشرات، هيكل تحميل،
/// ورسائل بلمسة. الشاشات تركّب ولا ترسم.
library;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';

import 'icons.dart';
import 'tokens.dart';

/// عرض محتوى مقيد على الأجهزة اللوحية — لا أسطر بعرض الشاشة.
const double kReadable = 760;

/// قائمة شاشة قياسية: حشوة واحدة وعرض مقروء على اللوحي.
class LynList extends StatelessWidget {
  const LynList({
    super.key,
    required this.children,
    this.controller,
    this.padding = const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.xxl),
  });

  final List<Widget> children;
  final ScrollController? controller;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final extra = (MediaQuery.sizeOf(context).width - kReadable) / 2;
    return ListView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: extra > 0
          ? padding + EdgeInsets.symmetric(horizontal: extra)
          : padding,
      children: children,
    );
  }
}

/// بلاطة — سطح ممتلئ على الأرض، بلا حد ولا ظل.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Gap.l),
    this.onTap,
    this.tone,
  });

  /// لوح أسطر: فواصل شعرية بين الأبناء بلا حشوة.
  factory Panel.rows(List<Widget> rows, {Key? key}) => Panel(
    key: key,
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(indent: 14, endIndent: 14),
          rows[i],
        ],
      ],
    ),
  );

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Tone? tone;

  @override
  Widget build(BuildContext context) => Card(
    color: tone == null ? null : context.lyn.bg(tone!),
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// عنوان الشريط بكلمة ثابتة: يصغر إن ضاق مكانه ولا يُقطع.
class BarTitle extends StatelessWidget {
  const BarTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text));
}

/// عرض [text] على سطر واحد بخط [style] وبتكبير النص في الجهاز.
double lineWidth(BuildContext context, String text, TextStyle style) {
  final p = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final w = p.width;
  p.dispose();
  return w;
}

class SectionHead extends StatelessWidget {
  const SectionHead(
    this.title, {
    super.key,
    this.count,
    this.action,
    this.onAction,
  });

  final String title;
  final int? count;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.xl, bottom: Gap.s),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: context.text.titleMedium),
          ),
        ),
        if (count != null) Text('$count', style: context.text.bodySmall),
        if (onAction != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

/// حالة — نقطة بصبغتها وكلمة بحبرها، فلا يعتمد المعنى على اللون وحده.
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.tone, this.hue});

  final String label;
  final Tone? tone;
  final Hue? hue;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final h = hue ?? (tone == null ? statusHue(label) : toneHue(tone!));
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 10, 4),
      decoration: ShapeDecoration(
        color: c.wash(h),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: c.hue(h).mark,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium!.copyWith(color: c.hue(h).ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// أجزاء «أ · ب · ج» كل في اتجاهه — فلا تخلط العربية أرقام جارتها الإنجليزية.
String isolateParts(String s) => s.contains(' · ')
    ? s.split(' · ').map((p) => '\u2068$p\u2069').join(' · ')
    : s;

/// كل يوم في نص خادمي (`2026-11-01`) يبقى بترتيبه وسط العربية.
String isolateDays(String s) => s.replaceAllMapped(
  RegExp(r'\d{4}-\d{2}-\d{2}'),
  (m) => '\u2066${m[0]}\u2069',
);

/// اسم ملف في سطر: «رخصة 2026.pdf» لا «رخصة pdf.2026».
String fileText(String name) => name.replaceFirstMapped(
  RegExp(r'[\w.\-()]+\.\w{1,8}$'),
  (m) => '\u2066${m[0]}\u2069',
);

/// سطر قائمة — أيقونة أو حرف، عنوان، سياق، حالة، وسهم حيث توجد وجهة.
class LynRow extends StatelessWidget {
  const LynRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.glyph,
    this.leading,
    this.tone = Tone.neutral,
    this.status,
    this.trailing,
    this.onTap,
    this.titleLines = 1,
    this.subtitleLines = 2,
    this.strong = false,
    this.hue,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// رمز خادمي (إيموجي) يُرسم أيقونة خطية.
  final String? glyph;
  final Widget? leading;
  final Tone tone;
  final String? status;
  final Widget? trailing;
  final VoidCallback? onTap;
  final int titleLines;
  final int subtitleLines;
  final bool strong;
  final Hue? hue;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final lead =
        leading ??
        (icon == null && glyph == null
            ? null
            : IconTile(icon: icon, glyph: glyph, tone: tone, hue: hue));
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              if (lead != null) ...[lead, const SizedBox(width: Gap.m)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: titleLines,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall!.copyWith(
                        fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    if (subtitle?.isNotEmpty ?? false)
                      Text(
                        isolateParts(subtitle!),
                        maxLines: subtitleLines,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall,
                      ),
                  ],
                ),
              ),
              if (status?.isNotEmpty ?? false) ...[
                const SizedBox(width: Gap.s),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: StatusPill(status!),
                ),
              ],
              if (trailing != null) ...[
                const SizedBox(width: Gap.s),
                trailing!,
              ],
              if (onTap != null && trailing == null) ...[
                const SizedBox(width: Gap.xs),
                Icon(LynIcons.chevronRight, size: 18, color: c.ink3),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    this.icon,
    this.glyph,
    this.tone = Tone.neutral,
    this.hue,
    this.solid = false,
    this.size = 40,
  });

  final IconData? icon;
  final String? glyph;
  final Tone tone;
  final Hue? hue;

  /// كتلة ممتلئة بالصبغة — للرؤوس لا للصفوف.
  final bool solid;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final h = hue ?? (tone == Tone.neutral ? null : toneHue(tone));
    final t = h == null ? null : c.hue(h);
    final fg = t == null ? c.ink : (solid ? t.on : t.ink);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: t == null ? c.up : (solid ? null : c.wash(h!)),
          gradient: t != null && solid
              ? LinearGradient(colors: [t.blockA, t.blockB])
              : null,
          borderRadius: BorderRadius.circular(size * .32),
        ),
        child: icon != null
            ? Icon(icon, size: size * .5, color: fg)
            : LynGlyph(glyph ?? '', size: size * .5, color: fg),
      ),
    );
  }
}

/// رمز خادمي مرسوم بخط أيقونات لينوميا (COLR أحادي يأخذ لون النص).
class LynGlyph extends StatelessWidget {
  const LynGlyph(this.glyph, {super.key, this.size = 20, this.color});

  final String glyph;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    glyph.replaceAll('\uFE0F', ''),
    textScaler: TextScaler.noScaling,
    style: TextStyle(
      fontFamily: 'LynomiaEmoji',
      fontSize: size,
      height: 1,
      color: color ?? context.lyn.ink,
    ),
  );
}

class LynAvatar extends StatelessWidget {
  const LynAvatar(this.name, {super.key, this.size = 38, this.online});

  final String name;
  final double size;
  final bool? online;

  /// الحرف الأول الحقيقي — الرموز التعبيرية وأل التعريف ليست حرف اسم.
  static String initial(String name) {
    final m = RegExp(r'\p{L}', unicode: true).firstMatch(name);
    return m == null ? '؟' : m.group(0)!;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final t = c.hue(nameHue(name));
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [t.blockA, t.blockB],
              ),
              borderRadius: BorderRadius.circular(size * .36),
            ),
            child: Text(
              initial(name),
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: 'Alexandria',
                fontWeight: FontWeight.w600,
                fontSize: size * .4,
                height: 1.1,
                color: t.on,
              ),
            ),
          ),
          if (online ?? false)
            PositionedDirectional(
              end: -1,
              bottom: -1,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: c.ok,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.card, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// رقم يعدّ إلى قيمته — القيمة نفسها من الخادم، والحركة تُصفَّر بتقليل الحركة.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, this.style});

  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.toDouble()),
    duration: Motion.of(context, Motion.slow),
    curve: Motion.curve,
    builder: (context, v, _) => Text(
      '${v.round()}',
      semanticsLabel: '$value',
      style: (style ?? context.text.headlineSmall)!.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}

class Kpi {
  const Kpi(this.label, this.value, {this.note, this.tone, this.onTap});

  final String label;
  final int value;
  final String? note;
  final Tone? tone;
  final VoidCallback? onTap;
}

/// شريط مؤشرات متصل — خلايا على خيط واحد لا بطاقات متناثرة.
class KpiStrip extends StatelessWidget {
  const KpiStrip(this.items, {super.key, this.columns = 2});

  final List<Kpi> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final rows = <List<Kpi>>[
      for (var i = 0; i < items.length; i += columns)
        items.sublist(i, (i + columns).clamp(0, items.length)),
    ];
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) const Divider(),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < rows[r].length; i++) ...[
                    if (i > 0) const VerticalDivider(width: 1),
                    Expanded(child: _cell(context, c, rows[r][i])),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, LynColors c, Kpi k) => InkWell(
    onTap: k.onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Gap.l, Gap.m, Gap.l, Gap.m),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              k.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall,
            ),
            const SizedBox(height: 2),
            CountUp(
              k.value,
              style: context.text.headlineMedium!.copyWith(
                color: k.tone == null ? null : c.fg(k.tone!),
              ),
            ),
            if (k.note != null)
              Text(
                k.note!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall,
              ),
          ],
        ),
      ),
    ),
  );
}

/// شرائح ترشيح أفقية.
class FilterChips<T> extends StatefulWidget {
  const FilterChips({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.padding = EdgeInsets.zero,
  });

  final EdgeInsets padding;
  final List<(T, String)> items;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  State<FilterChips<T>> createState() => _FilterChipsState<T>();
}

class _FilterChipsState<T> extends State<FilterChips<T>> {
  final _selected = GlobalKey();
  late final T _first = widget.value;

  /// المختار من رابط قد يقع خارج العرض: الصف وحده يتحرك إليه عند الفتح.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _selected.currentContext;
      final at = chip == null
          ? null
          : Scrollable.maybeOf(chip, axis: Axis.horizontal)?.position;
      if (at == null) return;
      final box = chip!.findRenderObject()!;
      final to = RenderAbstractViewport.of(box).getOffsetToReveal(box, 1);
      if (to.offset > at.pixels) {
        at.jumpTo(to.offset.clamp(0, at.maxScrollExtent));
      }
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: widget.padding,
    child: Row(
      children: [
        for (final (v, label) in widget.items)
          Padding(
            key: v == _first ? _selected : null,
            padding: const EdgeInsetsDirectional.only(end: Gap.s),
            child: ChoiceChip(
              label: Text(label),
              selected: v == widget.value,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                widget.onChanged(v);
              },
            ),
          ),
      ],
    ),
  );
}

/// هيكل تحميل بشكل المحتوى القادم — لمعة هادئة تتوقف بتقليل الحركة.
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.rows = 7});

  final int rows;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context)
        ? _c.stop()
        : _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c.line,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return Semantics(
      liveRegion: true,
      child: FadeTransition(
        opacity: Tween(begin: .45, end: 1.0).animate(_c),
        child: LynList(
          children: [
            Panel.rows([
              for (var i = 0; i < widget.rows; i++)
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      bar(38, 38),
                      const SizedBox(width: Gap.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            bar(140 + (i % 3) * 34, 13),
                            const SizedBox(height: 8),
                            bar(90 + (i % 2) * 30, 10),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// لافتة سياق داخل الصفحة (دون اتصال · بائت · تنبيه).
class NoticeBar extends StatelessWidget {
  const NoticeBar(
    this.text, {
    super.key,
    this.tone = Tone.warn,
    this.icon,
    this.action,
    this.onAction,
  });

  final String text;
  final Tone tone;
  final IconData? icon;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Container(
      margin: const EdgeInsets.only(bottom: Gap.m),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Gap.s),
      decoration: BoxDecoration(
        color: c.bg(tone),
        borderRadius: BorderRadius.circular(Radii.m),
      ),
      child: Row(
        children: [
          Icon(icon ?? LynIcons.info, size: 18, color: c.fg(tone)),
          const SizedBox(width: Gap.s),
          Expanded(
            child: Text(
              text,
              style: context.text.bodySmall!.copyWith(color: c.ink),
            ),
          ),
          if (onAction != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

/// رسالة نتيجة بلمسة محسوسة: نجاح خفيف، خطأ ثقيل.
void lynToast(
  BuildContext context,
  String message, {
  bool error = false,
  SnackBarAction? action,
}) {
  error ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
  final c = context.lyn;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        action: action,
        content: Row(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: .3, end: 1),
              duration: Motion.of(context, const Duration(milliseconds: 380)),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Icon(
                error ? LynIcons.circleAlert : LynIcons.circleCheck,
                size: 20,
                color: c.hot,
              ),
            ),
            const SizedBox(width: Gap.m),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

/// حد الخادم بعدّه هو: كل محرف، والحركة محرف. وحقل الواجهة يعد الحرف بحركته
/// واحداً، فيَعِد بأكثر مما يُقبل.
class ServerLimit extends TextInputFormatter {
  const ServerLimit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue was,
    TextEditingValue now,
  ) {
    if (now.text.runes.length <= max) return now;
    if (was.text.runes.length == max && was.selection.isCollapsed) return was;
    final kept = StringBuffer();
    var n = 0;
    for (final c in now.text.characters) {
      if ((n += c.runes.length) > max) break;
      kept.write(c);
    }
    final text = '$kept';
    int at(int x) => x.clamp(0, text.length);
    return TextEditingValue(
      text: text,
      selection: now.selection.isValid
          ? now.selection.copyWith(
              baseOffset: at(now.selection.start),
              extentOffset: at(now.selection.end),
            )
          : TextSelection.collapsed(offset: text.length),
    );
  }
}

/// عداد [ServerLimit]. و[near] لحقل طويل: يظهر حين يقترب الحد وحده.
InputCounterWidgetBuilder limitCounter(
  TextEditingController of,
  int max, {
  bool near = false,
}) => (context, {required currentLength, required isFocused, maxLength}) {
  final n = of.text.runes.length;
  return near && n < max * .8
      ? null
      : Text(
          '$n / $max',
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.bodySmall,
        );
};

/// تأكيد بفعل مسمّى — الزر يقول ما سيحدث.
Future<bool> lynConfirm(
  BuildContext context, {
  required String title,
  String? body,
  required String action,
  required String cancel,
  bool danger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancel),
          ),
          FilledButton(
            style: danger
                ? FilledButton.styleFrom(
                    backgroundColor: ctx.lyn.bad,
                    foregroundColor: Theme.of(ctx).colorScheme.onError,
                  )
                : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// إدخال نص واحد في لوح سفلي — يعيد null عند الإلغاء.
Future<String?> lynPrompt(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  String? initial,
  int maxLines = 1,
  int? maxLength,
  int minLength = 1,
  String? helper,
  bool required = true,
  TextInputType? keyboard,
}) {
  final controller = TextEditingController(text: initial);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        Gap.l,
        0,
        Gap.l,
        MediaQuery.viewInsetsOf(ctx).bottom + Gap.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: ctx.text.titleLarge),
          const SizedBox(height: Gap.l),
          TextField(
            controller: controller,
            autofocus: true,
            maxLines: maxLines,
            inputFormatters: [if (maxLength != null) ServerLimit(maxLength)],
            buildCounter: maxLength == null
                ? null
                : limitCounter(controller, maxLength),
            keyboardType: keyboard,
            decoration: InputDecoration(
              labelText: label,
              helperText: helper,
              helperMaxLines: 3,
            ),
          ),
          const SizedBox(height: Gap.l),
          ListenableBuilder(
            listenable: controller,
            builder: (_, _) => FilledButton(
              onPressed:
                  required && controller.text.trim().runes.length < minLength
                  ? null
                  : () => Navigator.pop(ctx, controller.text.trim()),
              child: Text(action),
            ),
          ),
        ],
      ),
    ),
  );
}

/// تغير الحجم بحركة — وبلا حركة يتغير فوراً دون متحرك أصلاً.
class LynResize extends StatelessWidget {
  const LynResize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: Motion.base,
          curve: Motion.curve,
          alignment: AlignmentDirectional.topStart,
          child: child,
        );
}
