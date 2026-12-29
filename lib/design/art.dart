/// رسوم الحالات — مفردة واحدة: «الخيط» وعُقده. أصلية مرسومة هنا، والشكل نفسه
/// في `resources/views/lds/art.blade.php` بالويب. تُرسم مرة واحدة عند الظهور.
library;

import 'package:flutter/material.dart';

import 'tokens.dart';

enum ArtKind { empty, clear, search, locked, broken, offline }

class LynArt extends StatelessWidget {
  const LynArt(this.kind, {super.key, this.width = 176});

  final ArtKind kind;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.of(context, const Duration(milliseconds: 900)),
        curve: Motion.curve,
        builder: (context, t, _) => CustomPaint(
          size: Size(width, width * .6),
          painter: _ArtPainter(kind, t, c),
        ),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.kind, this.t, this.c);

  final ArtKind kind;
  final double t;
  final LynColors c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 160);
    Paint pen(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final base = pen(c.lineStrong), accent = pen(c.brand);
    final soft = Paint()..color = c.brandSoft;

    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), base);
    // الخيط يُرسم مع الزمن — من بدايته لنهايته
    void draw(Path p, [Paint? paint]) {
      for (final m in p.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * t), paint ?? accent);
      }
    }

    void node(double x, double y) =>
        canvas.drawCircle(Offset(x, y), 5 * t, Paint()..color = c.hot);

    switch (kind) {
      case ArtKind.clear:
        line(8, 76, 42, 76);
        line(118, 76, 152, 76);
        draw(
          Path()
            ..moveTo(42, 76)
            ..cubicTo(58, 76, 56, 32, 80, 32)
            ..cubicTo(104, 32, 102, 76, 118, 76),
        );
        canvas.drawCircle(const Offset(80, 32), 17, soft);
        draw(
          Path()
            ..moveTo(72, 32)
            ..lineTo(78, 38)
            ..lineTo(89, 26),
        );
        node(42, 76);
        node(118, 76);
      case ArtKind.search:
        for (final (a, b, d) in const [
          (14.0, 30.0, 54.0), (14.0, 48.0, 42.0), (14.0, 66.0, 50.0), //
          (118.0, 30.0, 146.0), (126.0, 48.0, 146.0), (116.0, 66.0, 146.0),
        ]) {
          line(a, b, d, b);
        }
        canvas.drawCircle(const Offset(82, 44), 24, soft);
        draw(
          Path()..addOval(
            Rect.fromCircle(center: const Offset(82, 44), radius: 24),
          ),
        );
        draw(
          Path()
            ..moveTo(99, 62)
            ..lineTo(116, 80),
        );
        node(82, 44);
      case ArtKind.locked:
        line(8, 60, 52, 60);
        line(108, 60, 152, 60);
        draw(
          Path()
            ..moveTo(64, 44)
            ..lineTo(64, 32)
            ..arcToPoint(
              const Offset(96, 32),
              radius: const Radius.circular(16),
            )
            ..lineTo(96, 44),
        );
        final box = RRect.fromRectAndRadius(
          const Rect.fromLTWH(52, 44, 56, 38),
          const Radius.circular(9),
        );
        canvas
          ..drawRRect(box, soft)
          ..drawRRect(box, base);
        line(80, 66, 80, 73);
        node(80, 60);
      case ArtKind.broken:
        draw(
          Path()
            ..moveTo(8, 52)
            ..lineTo(50, 52)
            ..cubicTo(58, 52, 60, 42, 66, 42),
        );
        draw(
          Path()
            ..moveTo(152, 52)
            ..lineTo(110, 52)
            ..cubicTo(102, 52, 100, 62, 94, 62),
        );
        line(74, 26, 78, 36);
        line(88, 24, 85, 35);
        line(74, 80, 77, 70);
        line(88, 78, 84, 68);
        node(66, 42);
        node(94, 62);
      case ArtKind.offline:
        canvas
          ..drawArc(
            Rect.fromCircle(center: const Offset(80, 86), radius: 65),
            3.93,
            1.57,
            false,
            base,
          )
          ..drawArc(
            Rect.fromCircle(center: const Offset(80, 86), radius: 42),
            3.93,
            1.57,
            false,
            base,
          );
        draw(
          Path()..addArc(
            Rect.fromCircle(center: const Offset(80, 86), radius: 20),
            3.93,
            1.57,
          ),
        );
        line(30, 14, 130, 86);
        node(80, 86);
      case ArtKind.empty:
        RRect r(double x, double y, double w, double h) =>
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h),
              const Radius.circular(7),
            );
        canvas
          ..drawRRect(r(14, 20, 38, 24), base)
          ..drawRRect(r(108, 52, 38, 24), base);
        draw(
          Path()
            ..moveTo(52, 32)
            ..lineTo(66, 32)
            ..cubicTo(80, 32, 80, 64, 94, 64)
            ..lineTo(108, 64),
        );
        node(52, 32);
        node(108, 64);
    }
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.t != t || old.kind != kind || old.c != c;
}

/// شعار Lynomia — عقدتان على خيط (بديل شعار Flutter الافتراضي).
class LynMark extends StatelessWidget {
  const LynMark({super.key, this.size = 56, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Semantics(
      label: 'Lynomia',
      image: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.of(context, const Duration(milliseconds: 1100)),
        curve: Curves.easeInOutCubic,
        builder: (context, t, _) => CustomPaint(
          size: Size.square(size),
          painter: _MarkPainter(t, onDark ? Colors.white : c.brand, c.hot),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.t, this.line, this.hot);

  final double t;
  final Color line, hot;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 48;
    canvas.scale(s);
    // حرف L خيطاً واحداً ينعطف إلى عقدته
    final p = Path()
      ..moveTo(14, 8)
      ..lineTo(14, 28)
      ..cubicTo(14, 36, 18, 40, 26, 40)
      ..lineTo(36, 40);
    for (final m in p.computeMetrics()) {
      canvas.drawPath(
        m.extractPath(0, m.length * t),
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round,
      );
    }
    final k = ((t - .7) / .3).clamp(0.0, 1.0);
    canvas.drawCircle(const Offset(36, 24), 5.5 * k, Paint()..color = hot);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.t != t || old.line != line;
}
