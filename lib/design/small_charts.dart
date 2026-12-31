/// تقويم أيام، ورسوم صغيرة متكررة بمقياس واحد. القدر هنا هندسة، وما يُقال نص
/// الخادم وحده، واليوم المجهول لا يُرسم صفراً.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// اختيار عنصر من رسم: بلمسه أو السحب عليه، ولقارئ الشاشة كمنزلق يقول كل خطوة
/// ما عندها.
class _Picker extends StatelessWidget {
  const _Picker({
    required this.label,
    required this.count,
    required this.at,
    required this.say,
    required this.onPick,
    required this.hit,
    required this.child,
  });

  final String label;
  final int count, at;
  final String Function(int i) say;
  final ValueChanged<int> onPick;

  /// العنصر تحت الإصبع، أو null لما لا عنصر فيه.
  final int? Function(Offset at) hit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    void pick(Offset p) {
      final i = hit(p);
      if (i == null || i == at) return;
      HapticFeedback.selectionClick();
      onPick(i);
    }

    final next = at + 1 < count, prev = at > 0;
    return Semantics(
      container: true,
      slider: true,
      label: label,
      value: say(at),
      increasedValue: next ? say(at + 1) : null,
      decreasedValue: prev ? say(at - 1) : null,
      onIncrease: next ? () => onPick(at + 1) : null,
      onDecrease: prev ? () => onPick(at - 1) : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => pick(d.localPosition),
          onHorizontalDragUpdate: (d) => pick(d.localPosition),
          child: child,
        ),
      ),
    );
  }
}

/// أيام متتالية: كل أسبوع عمود، والأقدم من بدء السطر. والقدر عمق لون واحد من
/// الصفر، والسالب بلون آخر، والمجهول إطار بلا ملء.
class DayGrid extends StatelessWidget {
  const DayGrid({
    super.key,
    required this.days,
    required this.values,
    required this.at,
    required this.onPick,
    required this.label,
    required this.say,
  }) : assert(days.length == values.length);

  final List<DateTime> days;
  final List<double?> values;
  final int at;
  final ValueChanged<int> onPick;
  final String label;
  final String Function(int i) say;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    final c = context.lyn;
    final m = MaterialLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final first = m.firstDayOfWeekIndex; // 0 الأحد
    int row(DateTime d) => (d.weekday % 7 - first) % 7;
    // الفرق بالأيام من التاريخ وحده: ساعة التوقيت الصيفي لا تسقط يوماً.
    int since(DateTime d) => DateTime.utc(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime.utc(days[0].year, days[0].month, days[0].day)).inDays;
    final lead = row(days.first);
    final cells = [for (final d in days) ((since(d) + lead) ~/ 7, row(d))];
    final weeks = cells.last.$1 + 1;
    final small = context.text.labelSmall!;
    final gutter = MediaQuery.textScalerOf(context).scale(18);
    return LayoutBuilder(
      builder: (context, box) {
        final cell = math.min((box.maxWidth - gutter) / weeks, 34.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: SizedBox(
                width: gutter,
                child: Column(
                  children: [
                    for (var i = 0; i < 7; i++)
                      SizedBox(
                        height: cell,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FittedBox(
                            child: Text(
                              m.narrowWeekdays[(first + i) % 7],
                              style: small,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            _Picker(
              label: label,
              count: days.length,
              at: at,
              say: say,
              onPick: onPick,
              hit: (p) {
                final x = p.dx ~/ cell;
                final hit = (rtl ? weeks - 1 - x : x, p.dy ~/ cell);
                final i = cells.indexOf(hit);
                return i < 0 ? null : i;
              },
              child: CustomPaint(
                size: Size(cell * weeks, cell * 7),
                painter: _DayPainter(cells, values, at, weeks, rtl, c),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// لون يوم: عمق صبغة واحدة على قدر [part] من أكبر يوم.
Color dayColor(LynColors c, double part, {bool below = false}) =>
    Color.alphaBlend(
      c
          .hue(below ? Hue.coral : Hue.teal)
          .mark
          .withValues(alpha: .18 + .82 * part.clamp(0, 1)),
      c.card,
    );

void _day(Canvas canvas, Rect r, double? v, double most, LynColors c) {
  final box = RRect.fromRectAndRadius(r, const Radius.circular(4));
  if (v != null && v != 0) {
    canvas.drawRRect(
      box,
      Paint()..color = dayColor(c, v.abs() / most, below: v < 0),
    );
    return;
  }
  if (v == 0) {
    canvas.drawRRect(box, Paint()..color = c.body);
    return;
  }
  final line = Paint()
    ..color = c.lineStrong
    ..style = PaintingStyle.stroke;
  canvas
    ..drawRRect(box.deflate(.5), line)
    ..save()
    ..clipRRect(box)
    ..drawLine(r.bottomLeft, r.topRight, line)
    ..restore();
}

class _DayPainter extends CustomPainter {
  const _DayPainter(
    this.cells,
    this.values,
    this.at,
    this.weeks,
    this.rtl,
    this.c,
  );

  final List<(int, int)> cells;
  final List<double?> values;
  final int at, weeks;
  final bool rtl;
  final LynColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / weeks;
    final most = values.fold(0.0, (a, v) => math.max(a, (v ?? 0).abs()));
    for (final (i, (week, day)) in cells.indexed) {
      final r = Rect.fromLTWH(
        (rtl ? weeks - 1 - week : week) * cell,
        day * cell,
        cell,
        cell,
      ).deflate(1.5);
      _day(canvas, r, values[i], most, c);
      if (i == at) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.inflate(.5), const Radius.circular(5)),
          Paint()
            ..color = c.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.at != at || old.values != values || old.c != c || old.rtl != rtl;
}

/// مفتاح التقويم: يوم كما رُسم، ومعناه.
class DayKey extends StatelessWidget {
  const DayKey(this.text, this.part, {super.key});

  final String text;

  /// قدره من أكبر يوم (والسالب تحت الصفر)، أو null للمجهول.
  final double? part;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(
        size: const Size(14, 14),
        painter: _KeyPainter(part, context.lyn),
      ),
      const SizedBox(width: 6),
      Flexible(child: Text(text, style: context.text.bodySmall)),
    ],
  );
}

class _KeyPainter extends CustomPainter {
  const _KeyPainter(this.part, this.c);

  final double? part;
  final LynColors c;

  @override
  void paint(Canvas canvas, Size size) =>
      _day(canvas, Offset.zero & size, part, 1, c);

  @override
  bool shouldRepaint(_KeyPainter old) => old.part != part || old.c != c;
}

/// أعمدة فترات لواحد من عدة، بمقياس يشاركه غيره ([low] إلى [high])، وفترة
/// مختارة واحدة فيها كلها. الفترة المجهولة فراغ عند خط الصفر، لا عمود.
class SharedBars extends StatelessWidget {
  const SharedBars({
    super.key,
    required this.values,
    required this.low,
    required this.high,
    required this.at,
    required this.onPick,
    required this.label,
    required this.say,
    this.height = 56,
  });

  final List<double?> values;
  final double low, high, height;
  final int at;
  final ValueChanged<int> onPick;
  final String label;
  final String Function(int i) say;

  @override
  Widget build(BuildContext context) {
    final n = values.length;
    if (n == 0) return const SizedBox.shrink();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) => _Picker(
        label: label,
        count: n,
        at: at,
        say: say,
        onPick: onPick,
        hit: (p) {
          final i = (p.dx / box.maxWidth * n).floor().clamp(0, n - 1);
          return rtl ? n - 1 - i : i;
        },
        child: CustomPaint(
          size: Size(box.maxWidth, height),
          painter: _BarsPainter(values, low, high, at, rtl, context.lyn),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.values,
    this.low,
    this.high,
    this.at,
    this.rtl,
    this.c,
  );

  final List<double?> values;
  final double low, high;
  final int at;
  final bool rtl;
  final LynColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final n = values.length, w = size.width / n;
    final span = high - low == 0 ? 1.0 : high - low;
    double y(double v) => size.height * (1 - (v - low) / span);
    final zero = y(0);
    final line = Paint()
      ..color = c.lineStrong
      ..strokeWidth = 1;
    for (final (i, v) in values.indexed) {
      final x = (rtl ? n - 1 - i : i) * w;
      if (i == at) {
        canvas.drawRect(
          Rect.fromLTWH(x, 0, w, size.height),
          Paint()..color = c.up,
        );
      }
      if (v == null) {
        // علامة المجهول: شرطة مقطوعة فوق خط الصفر.
        canvas.drawLine(
          Offset(x + w * .3, zero - 6),
          Offset(x + w * .7, zero - 6),
          line,
        );
        continue;
      }
      if (v == 0) continue;
      final top = math.min(y(v), zero);
      final tall = math.max((y(v) - zero).abs(), 1.5);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x + 1.5, v > 0 ? zero - tall : top, w - 3, tall),
          topLeft: v > 0 ? const Radius.circular(3) : Radius.zero,
          topRight: v > 0 ? const Radius.circular(3) : Radius.zero,
          bottomLeft: v < 0 ? const Radius.circular(3) : Radius.zero,
          bottomRight: v < 0 ? const Radius.circular(3) : Radius.zero,
        ),
        Paint()..color = c.hue(v < 0 ? Hue.coral : Hue.teal).mark,
      );
    }
    canvas.drawLine(Offset(0, zero), Offset(size.width, zero), line);
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.at != at || old.values != values || old.c != c || old.rtl != rtl;
}
