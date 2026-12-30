/// أشكال اتجاه «المسارات»: محطات على خط، ختم، ورقة، مصابيح، خط زمن، مقياس،
/// ومبدّل شرائح. كل شكل مربوط بقيم الخادم ويُقرأ لقارئ الشاشة نصاً.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'icons.dart';
import 'tokens.dart';
import 'widgets.dart';

/// رأس بكتلة صبغة: عنوان الشاشة وما فيه من معنى، لا زينة.
class HueHero extends StatelessWidget {
  const HueHero({
    super.key,
    required this.hue,
    required this.child,
    this.padding = const EdgeInsets.all(Gap.xl),
  });

  final Hue hue;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = context.lyn.hue(hue);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [t.blockA, t.blockB],
        ),
        borderRadius: BorderRadius.circular(Corner.tile),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: t.on),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: t.on),
          child: child,
        ),
      ),
    );
  }
}

/// نص يرث لون كتلته (صبغة أو إشارة) مع نمطه.
class HueText extends StatelessWidget {
  const HueText(this.text, this.style, {super.key, this.lines});

  final String text;
  final TextStyle? style;
  final int? lines;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: lines,
    overflow: lines == null ? null : TextOverflow.ellipsis,
    style: style?.copyWith(color: DefaultTextStyle.of(context).style.color),
  );
}

/// محطات على خط: ما مضى ممتلئ، والآن بالإشارة، وما بقي مفرّغ.
class Stations extends StatelessWidget {
  const Stations(
    this.labels, {
    super.key,
    required this.current,
    this.hue = Hue.aqua,
    this.dates = const {},
  });

  final List<String> labels;
  final int current;
  final Hue hue;
  final Map<int, String> dates;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final line = c.hue(hue).mark;
    if (labels.isEmpty) return const SizedBox.shrink();
    final at = current.clamp(0, labels.length - 1);
    return Semantics(
      label: '${labels[at]}، ${at + 1}/${labels.length}',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            // عدد صحيح من المحطات في العرض، والتمرير يقف على حدودها: لا تسمية
            // تُقص عند حافة، والأولى والأخيرة تظهران كاملتين.
            final least = MediaQuery.textScalerOf(context).scale(78);
            final fit = (box.maxWidth / least).floor().clamp(1, labels.length);
            final w = box.maxWidth / fit;
            return _StationScroll(
              // تغير العرض (دوران) يعيد الوقوف على المحطة الحالية.
              key: ValueKey((w, at)),
              step: w,
              first: (at - fit ~/ 2).clamp(0, labels.length - fit),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < labels.length; i++)
                    SizedBox(
                      width: w,
                      child: Column(
                        children: [
                          SizedBox(
                            height: 26,
                            child: Row(
                              children: [
                                Expanded(
                                  child: i == 0
                                      ? const SizedBox()
                                      : Container(
                                          height: 4,
                                          color: i <= at ? line : c.body,
                                        ),
                                ),
                                _station(c, line, i, at),
                                Expanded(
                                  child: i == labels.length - 1
                                      ? const SizedBox()
                                      : Container(
                                          height: 4,
                                          color: i < at ? line : c.body,
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              labels[i],
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.labelSmall!.copyWith(
                                color: i == at ? c.ink : c.ink3,
                                fontWeight: i == at
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (dates[i] != null)
                            Text(dates[i]!, style: context.text.labelSmall),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _station(LynColors c, Color line, int i, int at) => i == at
      ? Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: c.hot,
            shape: BoxShape.circle,
            border: Border.all(color: c.ink, width: 3),
          ),
        )
      : Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: i < at ? line : c.card,
            shape: BoxShape.circle,
            border: Border.all(color: i < at ? line : c.lineStrong, width: 2.5),
          ),
        );
}

/// تمرير أفقي يبدأ والمحطة الحالية في مرأى العين، ويقف على حدود محطة.
class _StationScroll extends StatefulWidget {
  const _StationScroll({
    super.key,
    required this.step,
    required this.first,
    required this.child,
  });

  final double step;
  final int first;
  final Widget child;

  @override
  State<_StationScroll> createState() => _StationScrollState();
}

class _StationScrollState extends State<_StationScroll> {
  late final _c = ScrollController(
    initialScrollOffset: widget.step * widget.first,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _c,
    scrollDirection: Axis.horizontal,
    physics: _StepPhysics(widget.step, parent: const ClampingScrollPhysics()),
    child: widget.child,
  );
}

class _StepPhysics extends ScrollPhysics {
  const _StepPhysics(this.step, {super.parent});

  final double step;

  @override
  _StepPhysics applyTo(ScrollPhysics? ancestor) =>
      _StepPhysics(step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics at, double velocity) {
    if (at.outOfRange) return super.createBallisticSimulation(at, velocity);
    final tolerance = toleranceFor(at);
    final page = at.pixels / step;
    final target =
        (velocity > tolerance.velocity
            ? page.ceil()
            : velocity < -tolerance.velocity
            ? page.floor()
            : page.round()) *
        step;
    final to = target.clamp(at.minScrollExtent, at.maxScrollExtent);
    return (to - at.pixels).abs() < tolerance.distance
        ? null
        : ScrollSpringSimulation(
            spring,
            at.pixels,
            to,
            velocity,
            tolerance: tolerance,
          );
  }

  @override
  bool get allowImplicitScrolling => false;
}

/// ختم قرار: يهبط مرة ثم يستقر مائلاً. بتقليل الحركة يظهر مستقراً.
class Stamp extends StatelessWidget {
  const Stamp(this.label, {super.key, this.tone = Tone.ok, this.note});

  final String label;
  final String? note;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final color = context.lyn.fg(tone);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.of(context, Motion.slow),
      curve: Curves.easeOutBack,
      builder: (_, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.rotate(
          angle: -.12 * t,
          child: Transform.scale(scale: 1.7 - .7 * t, child: child),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 3),
          borderRadius: BorderRadius.circular(Corner.small),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 1.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: context.text.headlineSmall!.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (note != null)
                Text(
                  note!,
                  style: context.text.labelSmall!.copyWith(color: color),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ورقة بزاوية مطوية — للعقود والعروض والوثائق.
class Paper extends StatelessWidget {
  const Paper({
    super.key,
    required this.child,
    this.onTap,
    this.hue = Hue.amber,
    this.padding = const EdgeInsets.fromLTRB(Gap.l, Gap.l, Gap.l, Gap.l),
  });

  final Widget child;
  final VoidCallback? onTap;
  final Hue hue;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CustomPaint(
      foregroundPainter: _FoldPainter(c.wash(hue), c.hue(hue).mark, rtl),
      child: ClipPath(
        clipper: _FoldClipper(rtl),
        child: Material(
          color: c.card,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

const double _fold = 26;

Path _paperPath(Size s, bool rtl) {
  // الطية في الزاوية العليا البعيدة عن بداية القراءة.
  const r = Radius.circular(Corner.small);
  final p = Path();
  if (rtl) {
    p
      ..moveTo(_fold, 0)
      ..lineTo(s.width - r.x, 0)
      ..arcToPoint(Offset(s.width, r.y), radius: r)
      ..lineTo(s.width, s.height - r.y)
      ..arcToPoint(Offset(s.width - r.x, s.height), radius: r)
      ..lineTo(r.x, s.height)
      ..arcToPoint(Offset(0, s.height - r.y), radius: r)
      ..lineTo(0, _fold);
  } else {
    p
      ..moveTo(r.x, 0)
      ..lineTo(s.width - _fold, 0)
      ..lineTo(s.width, _fold)
      ..lineTo(s.width, s.height - r.y)
      ..arcToPoint(Offset(s.width - r.x, s.height), radius: r)
      ..lineTo(r.x, s.height)
      ..arcToPoint(Offset(0, s.height - r.y), radius: r)
      ..lineTo(0, r.y)
      ..arcToPoint(Offset(r.x, 0), radius: r);
  }
  return p..close();
}

class _FoldClipper extends CustomClipper<Path> {
  const _FoldClipper(this.rtl);
  final bool rtl;
  @override
  Path getClip(Size size) => _paperPath(size, rtl);
  @override
  bool shouldReclip(_FoldClipper old) => old.rtl != rtl;
}

class _FoldPainter extends CustomPainter {
  _FoldPainter(this.fill, this.edge, this.rtl);
  final Color fill, edge;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size s) {
    final p = rtl
        ? (Path()
            ..moveTo(_fold, 0)
            ..lineTo(_fold, _fold)
            ..lineTo(0, _fold))
        : (Path()
            ..moveTo(s.width - _fold, 0)
            ..lineTo(s.width - _fold, _fold)
            ..lineTo(s.width, _fold));
    canvas
      ..drawPath(Path.from(p)..close(), Paint()..color = fill)
      ..drawPath(
        p,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(_FoldPainter old) => old.fill != fill || old.rtl != rtl;
}

/// مصباح حالة: ممتلئ يعمل، ومفرّغ ساكن. معه كلمته دائماً.
class Lamp extends StatelessWidget {
  const Lamp({
    super.key,
    required this.on,
    this.hue = Hue.teal,
    this.size = 12,
  });

  final bool on;
  final Hue hue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final mark = c.hue(hue).mark;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? mark : Colors.transparent,
          border: Border.all(color: on ? mark : c.lineStrong, width: 2),
          boxShadow: on && c.dark
              ? [BoxShadow(color: mark.withValues(alpha: .5), blurRadius: 8)]
              : null,
        ),
      ),
    );
  }
}

/// مدة بين تاريخين على خط، وعليه «الآن». الزمن من اليسار إلى اليمين دائماً.
class DateLine extends StatelessWidget {
  const DateLine({
    super.key,
    required this.from,
    required this.to,
    required this.fromLabel,
    required this.toLabel,
    this.note,
    this.hue = Hue.azure,
    this.now,
    this.late = true,
  });

  /// انقضاؤها تأخر يُلوَّن — أم مجرد مدة انتهت؟
  final bool late;
  final DateTime from, to;
  final String fromLabel, toLabel;
  final String? note;
  final Hue hue;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final total = math.max(1, to.difference(from).inMinutes);
    final t = ((now ?? DateTime.now()).difference(from).inMinutes / total)
        .clamp(0.0, 1.0);
    final over = t >= 1 && late;
    final mark = over ? c.hue(Hue.coral).mark : c.hue(hue).mark;
    return Semantics(
      label: [fromLabel, toLabel, ?note].join('، '),
      child: ExcludeSemantics(
        child: Column(
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: t),
                duration: Motion.of(context, Motion.slow),
                curve: Motion.curve,
                builder: (context, v, _) => LayoutBuilder(
                  builder: (context, box) => SizedBox(
                    height: 22,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: c.body,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Container(
                          height: 8,
                          width: box.maxWidth * v,
                          decoration: BoxDecoration(
                            color: mark,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Positioned(
                          left: (box.maxWidth - 18) * v,
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: over ? mark : c.hot,
                              shape: BoxShape.circle,
                              border: Border.all(color: c.ink, width: 3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            LayoutBuilder(
              builder: (context, box) {
                final small = context.text.labelSmall!;
                final ink = context.text.labelMedium!.copyWith(
                  color: over ? c.bad : c.ink,
                );
                final from = Text(fromLabel, style: small);
                final to = Text(toLabel, style: small);
                final said = note == null
                    ? null
                    : Text(note!, textAlign: TextAlign.center, style: ink);
                // ما لا يسعه السطر ينزل وحده تحته: «بعد 42…» عدد آخر.
                final fits =
                    said != null &&
                    lineWidth(context, fromLabel, small) +
                            lineWidth(context, note!, ink) +
                            lineWidth(context, toLabel, small) +
                            Gap.l <=
                        box.maxWidth;
                if (fits) {
                  return Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      from,
                      Expanded(child: said),
                      to,
                    ],
                  );
                }
                return Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        textDirection: TextDirection.ltr,
                        alignment: WrapAlignment.spaceBetween,
                        spacing: Gap.s,
                        children: [from, to],
                      ),
                    ),
                    ?said,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// مقياس أفقي ممتلئ حتى نسبته، بحد يفصل الملء عن المسار.
class Meter extends StatelessWidget {
  const Meter(this.value, {super.key, this.hue = Hue.aqua, this.height = 8});

  /// ٠–١.
  final double value;
  final Hue hue;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
        duration: Motion.of(context, Motion.slow),
        curve: Motion.curve,
        builder: (context, v, _) => Container(
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.body,
            borderRadius: BorderRadius.circular(height),
          ),
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: v,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.hue(hue).mark,
                borderRadius: BorderRadius.circular(height),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

/// مبدّل شرائح: خيارات قليلة في كبسولة واحدة، والمختار بالعظم.
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.icons = const {},
  });

  final List<(T, String)> items;
  final T value;
  final ValueChanged<T> onChanged;

  /// مع أيقونة: الكلمة تصير تلميحاً (للمبدّلات الصغيرة).
  final Map<T, IconData> icons;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(color: c.up, shape: const StadiumBorder()),
      child: Row(
        mainAxisSize: icons.isEmpty ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final (v, label) in items)
            icons.isEmpty
                ? Expanded(child: _seg(context, c, v, label))
                : _seg(context, c, v, label),
        ],
      ),
    );
  }

  Widget _seg(BuildContext context, LynColors c, T v, String label) {
    final on = v == value;
    final icon = icons[v];
    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (on) return;
          HapticFeedback.selectionClick();
          onChanged(v);
        },
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.fast),
          constraints: const BoxConstraints(minHeight: 40, minWidth: 44),
          alignment: icon == null ? Alignment.center : null,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: ShapeDecoration(
            color: on ? c.brand : c.up,
            shape: const StadiumBorder(),
          ),
          child: icon != null
              ? Icon(icon, size: 18, color: on ? c.onBrand : c.inkSoft)
              // ما ضاق مكانه يصغر ولا يُقص: «Obligations» كلمة لا «Obligat…».
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: context.text.labelMedium!.copyWith(
                      color: on ? c.onBrand : c.inkSoft,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// حقيقة: رقم أو قيمة كبيرة واسمها تحتها.
class Fact extends StatelessWidget {
  const Fact(this.value, this.label, {super.key, this.color, this.big = false});

  final String value, label;
  final Color? color;
  final bool big;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (big ? context.text.displaySmall : context.text.titleLarge)!
              .copyWith(
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.labelSmall!.copyWith(
            color: color?.withValues(alpha: .85),
          ),
        ),
      ],
    ),
  );
}

/// صف حقائق متساوٍ.
class Facts extends StatelessWidget {
  const Facts(this.items, {super.key});

  final List<Widget> items;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) const SizedBox(width: Gap.m),
        Expanded(child: items[i]),
      ],
    ],
  );
}

/// كتلة إشارة واحدة في الشاشة: ما ينتظرك الآن.
class SignalBlock extends StatelessWidget {
  const SignalBlock({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Material(
      color: c.hot,
      borderRadius: BorderRadius.circular(Corner.tile),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Gap.l + 4),
          child: IconTheme.merge(
            data: IconThemeData(color: c.onHot),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: c.onHot),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// شريحة علاقة: أيقونة واسم يفتح سجله.
class LinkChip extends StatelessWidget {
  const LinkChip(this.label, {super.key, this.icon, this.onTap, this.hue});

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Hue? hue;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final ink = hue == null ? c.ink : c.hue(hue!).ink;
    return Material(
      color: hue == null ? c.up : c.wash(hue!),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: onTap == null ? 30 : 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: ink),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMedium!.copyWith(color: ink),
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  Icon(LynIcons.chevronRight, size: 14, color: ink),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// شبكة تتسع مع العرض: عمود على الهاتف وأكثر على اللوحي.
class AutoGrid extends StatelessWidget {
  const AutoGrid({
    super.key,
    required this.children,
    this.min = 320,
    this.gap = Gap.m,
  });

  final List<Widget> children;
  final double min, gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = math.max(1, ((box.maxWidth + gap) / (min + gap)).floor());
      final w = (box.maxWidth - gap * (n - 1)) / n - .01;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final w0 in children) SizedBox(width: w, child: w0)],
      );
    },
  );
}

/// عمودان على اللوحي وعمود واحد على الهاتف — الأول ما يُعمل والثاني ما يُقرأ.
class TwoPane extends StatelessWidget {
  const TwoPane({super.key, required this.first, required this.second});

  final List<Widget> first, second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < 760) {
        return LynList(children: [...first, ...second]);
      }
      Widget col(List<Widget> c) =>
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: c);
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.s, Gap.xl, Gap.xxl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: col(first)),
            const SizedBox(width: Gap.xxl),
            Expanded(flex: 5, child: col(second)),
          ],
        ),
      );
    },
  );
}
