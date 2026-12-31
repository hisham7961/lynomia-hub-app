/// رسوم البيانات والمسارات — كل رسم مربوط بقيم خادمية، يُقرأ لقارئ الشاشة
/// نصاً، ويُلمس فيقول قيمته. لا رسم زخرفياً بلا بيانات.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'icons.dart';
import 'tokens.dart';

/// أعمدة يومية: نجاح/فشل متراكبان. لمس العمود (أو السحب) يعرض يومه.
class DailyBars extends StatefulWidget {
  const DailyBars({
    super.key,
    required this.labels,
    required this.ok,
    required this.bad,
    required this.caption,
  });

  final List<String> labels;
  final List<int> ok, bad;

  /// يصوغ وصف اليوم المختار: (اليوم، نجاح، فشل).
  final String Function(String day, int ok, int bad) caption;

  @override
  State<DailyBars> createState() => _DailyBarsState();
}

class _DailyBarsState extends State<DailyBars> {
  int? _sel;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final n = widget.labels.length;
    if (n == 0) return const SizedBox.shrink();
    final sel = (_sel ?? n - 1).clamp(0, n - 1);
    final max = [for (var i = 0; i < n; i++) widget.ok[i] + widget.bad[i]]
        .fold(1, math.max);
    final cap = widget.caption(
      widget.labels[sel],
      widget.ok[sel],
      widget.bad[sel],
    );

    void pick(double dx, double width) {
      final i = (dx / width * n).floor().clamp(0, n - 1);
      if (i != _sel) {
        HapticFeedback.selectionClick();
        setState(() => _sel = i);
      }
    }

    return Semantics(
      label: [
        for (var i = 0; i < n; i++)
          widget.caption(widget.labels[i], widget.ok[i], widget.bad[i]),
      ].join('؛ '),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(cap, style: context.text.bodySmall),
            const SizedBox(height: Gap.s),
            LayoutBuilder(
              builder: (context, box) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => pick(d.localPosition.dx, box.maxWidth),
                onHorizontalDragUpdate: (d) =>
                    pick(d.localPosition.dx, box.maxWidth),
                child: SizedBox(
                  height: 84,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Motion.of(context, Motion.slow),
                    curve: Motion.curve,
                    // الزمن من اليسار إلى اليمين في كل لغة، كما بالويب.
                    builder: (context, t, _) => Row(
                      textDirection: TextDirection.ltr,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < n; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: _bar(c, i, sel, max, t),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(LynColors c, int i, int sel, int max, double t) {
    final h = 80.0 * t;
    final ok = widget.ok[i] / max * h, bad = widget.bad[i] / max * h;
    final dim = i == sel ? 1.0 : .55;
    final okColor = c.hue(Hue.teal).mark;
    final badColor = c.hue(Hue.coral).mark;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (bad > 0)
          Container(
            height: math.max(bad, 3),
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(
              color: badColor.withValues(alpha: dim),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        Container(
          height: math.max(ok, 2),
          decoration: BoxDecoration(
            color: (widget.ok[i] == 0 ? c.body : okColor).withValues(
              alpha: dim,
            ),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }
}

/// أعمدة قدر لكل فترة: من الصفر، والسالب تحته، والصفر لا عمود له. لمس العمود (أو
/// السحب) يقول ما عنده بنص الخادم، والأخير معروض أولاً.
class LevelBars extends StatefulWidget {
  const LevelBars(this.items, {super.key});

  /// (قدره للهندسة، ونصه المعروض).
  final List<(double, String)> items;

  @override
  State<LevelBars> createState() => _LevelBarsState();
}

class _LevelBarsState extends State<LevelBars> {
  int? _sel;

  static const _height = 72.0;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn, items = widget.items, n = items.length;
    if (n == 0) return const SizedBox.shrink();
    final sel = (_sel ?? n - 1).clamp(0, n - 1);
    final values = [for (final x in items) x.$1];
    final top = values.fold(0.0, math.max), low = values.fold(0.0, math.min);
    final k = top == low ? 0.0 : _height / (top - low);
    void pick(double dx, double width) {
      final i = (dx / width * n).floor().clamp(0, n - 1);
      if (i == sel) return;
      HapticFeedback.selectionClick();
      setState(() => _sel = i);
    }

    return Semantics(
      label: [for (final x in items) x.$2].join('؛ '),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(items[sel].$2, style: context.text.bodySmall),
            const SizedBox(height: Gap.s),
            LayoutBuilder(
              builder: (context, box) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => pick(d.localPosition.dx, box.maxWidth),
                onHorizontalDragUpdate: (d) =>
                    pick(d.localPosition.dx, box.maxWidth),
                child: SizedBox(
                  height: _height,
                  // الزمن من اليسار إلى اليمين في كل لغة، كما بالويب.
                  child: Row(
                    textDirection: TextDirection.ltr,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, v) in values.indexed)
                        Expanded(
                          child: Stack(
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                top: math.min(top * k, _height - 1),
                                height: 1,
                                child: ColoredBox(color: c.lineStrong),
                              ),
                              if (v != 0)
                                Positioned(
                                  left: 2,
                                  right: 2,
                                  top: (top - math.max(v, 0)) * k,
                                  height: math.max(v.abs() * k, 1.5),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color:
                                          (v < 0
                                                  ? c.hue(Hue.coral)
                                                  : c.hue(Hue.teal))
                                              .mark
                                              .withValues(
                                                alpha: i == sel ? 1 : .55,
                                              ),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// خط اتجاه صغير مع هدف اختياري.
class SparkLine extends StatelessWidget {
  const SparkLine(
    this.values, {
    super.key,
    this.target,
    this.tone = Tone.brand,
    this.height = 44,
    required this.say,
  });

  /// ما يقوله لمن لا يراه.
  final String say;

  final List<double> values;
  final double? target;
  final Tone tone;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: say,
    image: true,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.of(context, Motion.slow),
      curve: Motion.curve,
      builder: (context, t, _) => CustomPaint(
        size: Size(double.infinity, height),
        painter: _SparkPainter(
          values,
          target,
          context.lyn.fg(tone),
          context.lyn.lineStrong,
          t,
        ),
      ),
    ),
  );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.v, this.target, this.color, this.hot, this.t);

  final List<double> v;
  final double? target;
  final Color color, hot;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (v.length < 2) return;
    final all = [...v, ?target];
    final lo = all.reduce(math.min), hi = all.reduce(math.max);
    final span = hi - lo == 0 ? 1 : hi - lo;
    double y(double x) => size.height - 4 - (x - lo) / span * (size.height - 8);
    double x(int i) => i / (v.length - 1) * (size.width - 8) + 4;

    if (target != null) {
      final paint = Paint()
        ..color = hot
        ..strokeWidth = 1.5;
      for (var dx = 0.0; dx < size.width; dx += 8) {
        canvas.drawLine(
          Offset(dx, y(target!)),
          Offset(dx + 4, y(target!)),
          paint,
        );
      }
    }
    final p = Path()..moveTo(x(0), y(v.first));
    for (var i = 1; i < v.length; i++) {
      p.lineTo(x(i), y(v[i]));
    }
    for (final m in p.computeMetrics()) {
      canvas.drawPath(
        m.extractPath(0, m.length * t),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.25
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.drawCircle(
      Offset(x(v.length - 1), y(v.last)),
      3.5 * t,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.t != t || old.v != v;
}

/// توزيع على شريط واحد مع مفتاحه — أدق قراءة من حلقة على شاشة صغيرة.
class SplitBar extends StatelessWidget {
  const SplitBar(this.parts, {super.key});

  final List<(String, int)> parts;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final live = parts.where((p) => p.$2 > 0).toList();
    if (live.isEmpty) return const SizedBox.shrink();
    Color color(int i) => c.hue(statusHue(live[i].$1)).mark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Motion.of(context, Motion.slow),
            curve: Motion.curve,
            builder: (context, t, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                child: FractionallySizedBox(
                  widthFactor: t,
                  child: Row(
                    children: [
                      for (var i = 0; i < live.length; i++)
                        Expanded(
                          flex: live[i].$2,
                          child: Container(
                            height: 14,
                            margin: EdgeInsetsDirectional.only(
                              end: i == live.length - 1 ? 0 : 2,
                            ),
                            color: color(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.m),
        Wrap(
          spacing: Gap.l,
          runSpacing: Gap.xs,
          children: [
            for (var i = 0; i < live.length; i++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color(i),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${live[i].$1}  ${live[i].$2}',
                    style: context.text.bodySmall,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// عقدة على خيط.
class ThreadNode {
  const ThreadNode({
    required this.title,
    this.note,
    this.icon,
    this.tone = Tone.neutral,
    this.current = false,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? note;
  final IconData? icon;
  final Tone tone;

  /// «الدور هنا» — زعفران، ونبضة هادئة.
  final bool current;
  final Widget? trailing;
  final VoidCallback? onTap;
}

/// الخيط العمودي: خريطة مسار، خط زمني، أو مسار موافقة — مفردة واحدة.
class ThreadView extends StatelessWidget {
  const ThreadView(this.nodes, {super.key});

  final List<ThreadNode> nodes;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Column(
      children: [
        for (var i = 0; i < nodes.length; i++)
          IntrinsicHeight(
            child: InkWell(
              onTap: nodes[i].onTap,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 44,
                    child: Column(
                      children: [
                        _dot(context, c, nodes[i]),
                        if (i < nodes.length - 1)
                          Expanded(child: Container(width: 2, color: c.body)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: 5,
                        bottom: i < nodes.length - 1 ? Gap.l : Gap.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(nodes[i].title, style: context.text.titleSmall),
                          if (nodes[i].note?.isNotEmpty ?? false)
                            Text(nodes[i].note!, style: context.text.bodySmall),
                        ],
                      ),
                    ),
                  ),
                  if (nodes[i].trailing != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: nodes[i].trailing,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _dot(BuildContext context, LynColors c, ThreadNode n) {
    final color = n.current
        ? c.hot
        : (n.tone == Tone.neutral ? c.up : c.bg(n.tone));
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: n.current
              ? c.hot
              : (n.tone == Tone.neutral ? c.body : c.fg(n.tone)),
          width: 1.5,
        ),
      ),
      child: Icon(
        n.icon ?? LynIcons.circle,
        size: n.icon == null ? 8 : 15,
        color: n.current
            ? c.onHot
            : (n.tone == Tone.neutral ? c.ink : c.fg(n.tone)),
      ),
    );
  }
}

/// نبض آخر التشغيلات: خانة لكل تشغيل، والفاشل أطول فيُرى بلا لون.
class RunPulse extends StatelessWidget {
  const RunPulse(this.statuses, {super.key, required this.label});

  /// الأحدث أولاً: `ok | partial | failed`.
  final List<String> statuses;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Semantics(
      label: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final s in statuses.reversed)
            Container(
              width: 5,
              height: s == 'ok' ? 10 : (s == 'partial' ? 15 : 20),
              margin: const EdgeInsetsDirectional.only(end: 3),
              decoration: BoxDecoration(
                color: switch (s) {
                  'ok' => c.hue(Hue.teal).mark,
                  'partial' => c.hue(Hue.amber).mark,
                  _ => c.bad,
                },
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

/// قوس درجة ٠–١٠٠ مع القيمة في مركزه.
class ScoreArc extends StatelessWidget {
  const ScoreArc(this.score, {super.key, required this.label, this.size = 132});

  final int score;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final tone = score >= 85
        ? Tone.ok
        : score >= 60
        ? Tone.warn
        : Tone.bad;
    return Semantics(
      label: '$label $score/100',
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: score / 100),
          duration: Motion.of(context, const Duration(milliseconds: 800)),
          curve: Motion.curve,
          builder: (context, t, _) => SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: _ArcPainter(t, c.fg(tone), c.body),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(t * 100).round()}',
                      style: context.text.displaySmall,
                    ),
                    Text(label, style: context.text.labelSmall),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.t, this.color, this.track);

  final double t;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(7);
    const start = math.pi * .75, sweep = math.pi * 1.5;
    Paint pen(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, pen(track));
    if (t > 0) canvas.drawArc(rect, start, sweep * t, false, pen(color));
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.t != t || old.color != color;
}
