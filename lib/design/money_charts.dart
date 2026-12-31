/// رسما المال من بيانات الخادم: النهر (من أين جاء وأين ذهب) والسقوط (خطوات من
/// رقم إلى رقم). الخادم يحسب ويحكم، وهنا هندسة وحدها: لا جمع يُكتب ولا حكم.
///
/// قواعد `design/CHARTS.md` في الخادم: الاسم والمبلغ نص بجانب كل جزء، والمجهول
/// متقطع وله اسم، ومقياس واحد من الصفر، والصفر لا يُرسم، واللون ليس وحده.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'range_chart.dart' show dashed;
import 'tokens.dart';

/// جزء من نهر: رافد أو فرع. و[value] خالٍ لما لا يُعرف قدره.
class RiverPart {
  const RiverPart(this.label, this.shown, this.kind, this.value);

  final String label;

  /// المبلغ أو «غير معلوم»، بنصه المعروض.
  final String shown;

  /// `in` · `out` · `net` · `loss` · `unknown`، وما لا يُعرف كالخارج بلا لون.
  final String kind;
  final double? value;
}

Color _partColor(LynColors c, String kind) => switch (kind) {
  'in' || 'up' => c.hue(Hue.azure).mark,
  'out' || 'down' || 'loss' => c.hue(Hue.coral).mark,
  'net' || 'total' => c.hue(Hue.teal).mark,
  _ => c.ink3,
};

class MoneyRiver extends StatelessWidget {
  const MoneyRiver(this.sources, this.branches, {super.key, required this.say});

  final List<RiverPart> sources, branches;

  /// الرسم لقارئ الشاشة، وأجزاؤه نصوص تحته.
  final String say;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    double size(RiverPart p) => math.max(0, p.value ?? 0);
    final whole = sources.fold(0.0, (s, p) => s + size(p));
    if (whole <= 0) return const SizedBox.shrink();
    // ما يسع اسماً في سطرين ومبلغه، بحجم خط صاحب الجهاز.
    final pitch = MediaQuery.textScalerOf(context).scale(62);
    final rows = math.max(sources.length, branches.length);
    final height = math.max(210.0, rows * (pitch + 8));
    double stack(List<RiverPart> of, double k) =>
        of.fold(0, (s, p) => s + math.max(size(p) * k + _gap, pitch));
    var low = 0.0, high = height / whole;
    for (var i = 0; i < 40; i++) {
      final k = (low + high) / 2;
      math.max(stack(sources, k), stack(branches, k)) > height
          ? high = k
          : low = k;
    }
    final k = low;
    List<double> mids(List<RiverPart> of) {
      var y = (height - stack(of, k)) / 2;
      return [
        for (final p in of)
          () {
            final room = math.max(size(p) * k + _gap, pitch);
            y += room;
            return y - room / 2;
          }(),
      ];
    }

    final inMid = mids(sources), outMid = mids(branches);
    Widget names(List<RiverPart> of, List<double> mid, TextAlign align) =>
        SizedBox(
          height: height,
          child: Stack(
            children: [
              for (final (i, p) in of.indexed)
                Positioned(
                  top: mid[i] - pitch / 2,
                  height: pitch,
                  left: 0,
                  right: 0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Flexible(
                        child: Text(
                          p.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: align,
                          style: context.text.bodySmall!.copyWith(height: 1.2),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: align == TextAlign.start
                            ? AlignmentDirectional.centerStart
                            : AlignmentDirectional.centerEnd,
                        child: Text(p.shown, style: context.text.titleSmall),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
    return Semantics(
      label: say,
      image: true,
      child: ExcludeSemantics(
        child: Row(
          children: [
            Expanded(flex: 10, child: names(sources, inMid, TextAlign.start)),
            const SizedBox(width: 6),
            Expanded(
              flex: 11,
              child: CustomPaint(
                size: Size(double.infinity, height),
                painter: _RiverPainter(
                  sources: sources,
                  branches: branches,
                  inMid: inMid,
                  outMid: outMid,
                  scale: k,
                  whole: whole,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                  color: (kind) => _partColor(c, kind),
                  trunk: c.ink,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(flex: 10, child: names(branches, outMid, TextAlign.end)),
          ],
        ),
      ),
    );
  }
}

/// تخطيط مائل: له قدر ولا يُعرف سببه، أو خسارة ليست دخلاً.
void _hatch(Canvas canvas, Path area, Color color) {
  final b = area.getBounds();
  canvas.save();
  canvas.clipPath(area);
  canvas.drawPath(area, Paint()..color = color.withValues(alpha: .18));
  final p = Paint()
    ..color = color
    ..strokeWidth = 2;
  for (var x = b.left - b.height; x < b.right; x += 7) {
    canvas.drawLine(Offset(x, b.bottom), Offset(x + b.height, b.top), p);
  }
  canvas.restore();
}

class _RiverPainter extends CustomPainter {
  _RiverPainter({
    required this.sources,
    required this.branches,
    required this.inMid,
    required this.outMid,
    required this.scale,
    required this.whole,
    required this.rtl,
    required this.color,
    required this.trunk,
  });

  final List<RiverPart> sources, branches;
  final List<double> inMid, outMid;
  final double scale, whole;
  final bool rtl;
  final Color Function(String kind) color;
  final Color trunk;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final top = (size.height - whole * scale) / 2;
    final a = size.width * .42, b = size.width * .58;

    void side(List<RiverPart> of, List<double> mid, {required bool into}) {
      var port = top;
      for (final (i, p) in of.indexed) {
        final flow = math.max(0.0, p.value ?? 0) * scale;
        final ink = color(p.kind);
        if (p.value == null) {
          // بلا قدر: خط متقطع عند المجرى، لا سُمك له.
          final from = Offset(into ? a : b, math.max(top + 4, port - 4));
          final to = Offset(into ? 0 : size.width, mid[i]);
          final m = (from.dx + to.dx) / 2;
          dashed(
            canvas,
            Path()
              ..moveTo(from.dx, from.dy)
              ..cubicTo(m, from.dy, m, to.dy, to.dx, to.dy),
            Paint()
              ..color = ink
              ..strokeWidth = 2.5
              ..style = PaintingStyle.stroke,
          );
          continue;
        }
        if (flow <= 0) continue; // الصفر اسمه ومبلغه يكفيان
        final thick = math.max(flow, 1.5);
        final (xa, ya, xb, yb) = into
            ? (0.0, mid[i] - thick / 2, a, port)
            : (b, port, size.width, mid[i] - thick / 2);
        final m = (xa + xb) / 2;
        final ribbon = Path()
          ..moveTo(xa, ya)
          ..cubicTo(m, ya, m, yb, xb, yb)
          ..lineTo(xb, yb + thick)
          ..cubicTo(m, yb + thick, m, ya + thick, xa, ya + thick)
          ..close();
        p.kind == 'loss'
            ? _hatch(canvas, ribbon, ink)
            : canvas.drawPath(ribbon, Paint()..color = ink);
        port += flow;
      }
    }

    side(sources, inMid, into: true);
    side(branches, outMid, into: false);
    canvas.drawRect(
      Rect.fromLTRB(a, top, b, top + whole * scale),
      Paint()..color = trunk,
    );
  }

  @override
  bool shouldRepaint(_RiverPainter old) =>
      old.sources != sources || old.rtl != rtl || old.trunk != trunk;
}

/// موضع خطوة على مقياس الرسم: من [from] إلى [to]، أو بلا قدر.
class WalkBar extends StatelessWidget {
  const WalkBar({
    super.key,
    required this.kind,
    required this.from,
    required this.to,
    required this.min,
    required this.max,
    this.tie,
  });

  /// `total` · `up` · `down` · `gap` · `unknown`.
  final String kind;
  final double? from, to;
  final double min, max;

  /// حيث انتهت الخطوة التي قبلها.
  final double? tie;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size(double.infinity, 22),
        painter: _WalkPainter(
          this,
          color: _partColor(c, kind),
          line: c.lineStrong,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }
}

class _WalkPainter extends CustomPainter {
  _WalkPainter(
    this.b, {
    required this.color,
    required this.line,
    required this.rtl,
  });

  final WalkBar b;
  final Color color, line;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final span = b.max - b.min;
    double x(double v) => span <= 0 ? 0 : (v - b.min) / span * size.width;
    final thin = Paint()
      ..color = line
      ..strokeWidth = 1;
    if (b.min < 0) {
      canvas.drawLine(Offset(x(0), 0), Offset(x(0), size.height), thin);
    }
    if (b.tie case final t?) {
      canvas.drawLine(Offset(x(t), 0), Offset(x(t), 4), thin);
    }
    final from = b.from, to = b.to;
    if (from == null || to == null) {
      final y = size.height / 2;
      dashed(
        canvas,
        Path()
          ..moveTo(0, y)
          ..lineTo(size.width, y),
        Paint()
          ..color = color
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );
      return;
    }
    if (from == to) return; // الصفر لا يُرسم
    final lo = math.min(x(from), x(to)), hi = math.max(x(from), x(to));
    final bar = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(lo, 4, math.max(hi, lo + 1.5), size.height - 4),
          const Radius.circular(3),
        ),
      );
    b.kind == 'gap'
        ? _hatch(canvas, bar, color)
        : canvas.drawPath(bar, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WalkPainter old) =>
      old.b != b || old.color != color || old.rtl != rtl;
}
