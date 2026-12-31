/// رسم المدى: ما حصل متصل، والمتوقع متقطع، ومداه مظلل، وخط يُقاس عليه (موازنة
/// أو حد). الزمن من بدء السطر كما تُقرأ الصفحة، والفراغ يقطع الخط ولا يصير صفراً.
///
/// الأعداد هنا مواضع على الشاشة. وما يُكتب نصوص الخادم وحدها، حتى طرفا المحور.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'tokens.dart';

class RangePoint {
  const RangePoint(
    this.label, {
    this.at,
    this.actual,
    this.expected,
    this.low,
    this.high,
    this.line,
  });

  final String label;

  /// يوم النقطة إن لم تتساو المسافات بين النقاط.
  final DateTime? at;
  final String? actual, expected, low, high, line;
}

/// متقطع: توقع أو خطة أو مجهول، فلا يُرسم متصلاً ما لم يحصل.
void dashed(Canvas canvas, Path path, Paint paint, [double on = 6, off = 5]) {
  for (final m in path.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += on + off) {
      canvas.drawPath(m.extractPath(d, math.min(d + on, m.length)), paint);
    }
  }
}

class RangeChart extends StatelessWidget {
  const RangeChart(
    this.points, {
    super.key,
    required this.say,
    required this.done,
    required this.ahead,
    required this.range,
    required this.line,
    required this.format,
    this.height = 190,
  });

  final List<RangePoint> points;

  /// جملة الرسم لقارئ الشاشة، والأرقام في جدوله تحته.
  final String say;

  /// أسماء ما في المفتاح: ما حصل، والمتوقع، ومداه، وما يُقاس عليه.
  final String done, ahead, range, line;

  /// مبلغ الخادم بصيغة العرض.
  final String Function(String raw) format;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final shown = [
      for (final p in points)
        for (final v in [p.actual, p.expected, p.low, p.high, p.line])
          if (v != null && double.tryParse(v) != null) v,
    ];
    if (points.length < 2 || shown.isEmpty) return const SizedBox.shrink();
    double of(String v) => double.parse(v);
    var top = shown.first, bottom = shown.first;
    for (final v in shown) {
      if (of(v) > of(top)) top = v;
      if (of(v) < of(bottom)) bottom = v;
    }
    // المقياس من الصفر: ما فوقه يبدأ منه، وما تحته ينزل عنه.
    final hi = math.max(0.0, of(top)), lo = math.min(0.0, of(bottom));
    final band = points.where((p) => p.low != null && p.high != null).length;
    bool any(String? Function(RangePoint) f) => points.any((p) => f(p) != null);
    final small = context.text.bodySmall!;
    final now = points.lastIndexWhere((p) => p.actual != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: say,
          image: true,
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(format(hi > 0 ? top : '0'), style: small),
                const SizedBox(height: 2),
                CustomPaint(
                  size: Size(double.infinity, height),
                  painter: _RangePainter(
                    points,
                    lo: lo,
                    hi: hi == lo ? lo + 1 : hi,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                    solid: c.ink,
                    wash: c.wash(Hue.azure),
                    next: c.hue(Hue.azure).ink,
                    mark: c.hue(Hue.coral).ink,
                    grid: c.lineStrong,
                  ),
                ),
                const SizedBox(height: 2),
                if (lo < 0) Text(format(bottom), style: small),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: Text(points.first.label, style: small)),
                    if (now > points.length * .25 && now < points.length * .75)
                      Flexible(child: Text(points[now].label, style: small)),
                    Flexible(child: Text(points.last.label, style: small)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.s),
        Wrap(
          spacing: Gap.m,
          runSpacing: Gap.xs,
          children: [
            if (any((p) => p.actual)) ChartKey(done, c.ink),
            if (any((p) => p.expected))
              ChartKey(ahead, c.hue(Hue.azure).ink, dash: true),
            if (band > 1) ChartKey(range, c.wash(Hue.azure), area: true),
            if (any((p) => p.line))
              ChartKey(line, c.hue(Hue.coral).ink, dash: true),
          ],
        ),
      ],
    );
  }
}

/// سطر من مفتاح الرسم: علامته كما رُسمت، ومعناها.
class ChartKey extends StatelessWidget {
  const ChartKey(
    this.text,
    this.color, {
    super.key,
    this.dash = false,
    this.area = false,
  });

  final String text;
  final Color color;
  final bool dash, area;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: CustomPaint(
              size: Size(area ? 14 : 20, 12),
              painter: _KeyPainter(color, dash: dash, area: area),
            ),
          ),
        ),
        TextSpan(text: text),
      ],
    ),
    style: context.text.bodySmall,
  );
}

class _KeyPainter extends CustomPainter {
  const _KeyPainter(this.color, {required this.dash, required this.area});

  final Color color;
  final bool dash, area;

  @override
  void paint(Canvas canvas, Size size) {
    if (area) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(3)),
        Paint()..color = color,
      );
      return;
    }
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = dash ? StrokeCap.butt : StrokeCap.round;
    final y = size.height / 2;
    final path = Path()
      ..moveTo(0, y)
      ..lineTo(size.width, y);
    dash ? dashed(canvas, path, p, 5, 4) : canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_KeyPainter old) => old.color != color;
}

class _RangePainter extends CustomPainter {
  const _RangePainter(
    this.points, {
    required this.lo,
    required this.hi,
    required this.rtl,
    required this.solid,
    required this.wash,
    required this.next,
    required this.mark,
    required this.grid,
  });

  final List<RangePoint> points;
  final double lo, hi;
  final bool rtl;
  final Color solid, wash, next, mark, grid;

  @override
  void paint(Canvas canvas, Size size) {
    final n = points.length;
    final dated = points.every((p) => p.at != null);
    int when(int i) => dated ? points[i].at!.millisecondsSinceEpoch : i;
    final span = math.max(1, when(n - 1) - when(0));
    double x(int i) {
      final part = (when(i) - when(0)) / span;
      return size.width * (rtl ? 1 - part : part);
    }

    double y(double v) => size.height * (1 - (v - lo) / (hi - lo));

    /// خط يُقطع حيث لا رقم.
    Path run(String? Function(RangePoint) f) {
      final path = Path();
      var pen = false;
      for (var i = 0; i < n; i++) {
        final v = double.tryParse(f(points[i]) ?? '');
        if (v == null) {
          pen = false;
        } else {
          pen ? path.lineTo(x(i), y(v)) : path.moveTo(x(i), y(v));
          pen = true;
        }
      }
      return path;
    }

    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..strokeWidth = w
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    final thin = stroke(grid, 1);
    for (final v in {lo, 0.0, hi}) {
      canvas.drawLine(Offset(0, y(v)), Offset(size.width, y(v)), thin);
    }
    final band = [
      for (var i = 0; i < n; i++)
        if (points[i].low != null && points[i].high != null) i,
    ];
    if (band.length > 1) {
      canvas.drawPath(
        Path()..addPolygon([
          for (final i in band)
            Offset(x(i), y(double.tryParse(points[i].high!) ?? 0)),
          for (final i in band.reversed)
            Offset(x(i), y(double.tryParse(points[i].low!) ?? 0)),
        ], true),
        Paint()..color = wash,
      );
    }
    dashed(canvas, run((p) => p.line), stroke(mark, 1.5), 3, 4);
    dashed(canvas, run((p) => p.expected), stroke(next, 2.5));
    canvas.drawPath(run((p) => p.actual), stroke(solid, 2.5));
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.points != points || old.solid != solid || old.rtl != rtl;
}
