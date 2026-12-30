/// وجوه القوائم — كل عائلة سجلات تُقرأ بتركيبها: ملف شخصي للناس، ورقة للعقد،
/// دفتر للمال، محطات للعمل، مدرج للانتهاء… والوجه يرسم ما أعاده الخادم فقط.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'faces.g.dart';
import 'record_view.dart';

/// تخطيط الوجه: عرض البطاقة الأدنى (0 = سطر كامل)، ودور التجميع، ودور الفرز
/// الذي يخدمه — الفرز يُطلب من الخادم.
class FaceLayout {
  const FaceLayout({this.min = 0, this.group, this.sort, this.desc = false});

  final double min;
  final String? group, sort;
  final bool desc;
}

FaceLayout layoutOf(Face f) => switch (f) {
  Face.people => const FaceLayout(min: 300),
  Face.sign || Face.art || Face.shelf => const FaceLayout(min: 164),
  Face.bank || Face.price || Face.dial => const FaceLayout(min: 260),
  Face.paper || Face.book => const FaceLayout(min: 320),
  Face.route || Face.lane || Face.tag => const FaceLayout(min: 320),
  Face.queue || Face.matrix || Face.rule => const FaceLayout(min: 320),
  Face.agenda ||
  Face.clock => const FaceLayout(group: 'at', sort: 'at', desc: true),
  Face.swim => const FaceLayout(group: 'from', sort: 'from', desc: true),
  Face.ledger => const FaceLayout(group: 'at', sort: 'at', desc: true),
  Face.runway => const FaceLayout(sort: 'to'),
  Face.tree => const FaceLayout(sort: 'code'),
  _ => const FaceLayout(),
};

/// عنوان مجموعة السطر: الشهر للدفتر، واليوم للأجندة.
String? groupLabel(BuildContext context, Face face, RecordView v) {
  final role = layoutOf(face).group;
  if (role == null) return null;
  final d = v.date(role);
  if (d == null) return context.l.faceNoDate;
  return face == Face.ledger || face == Face.swim
      ? context.month(d)
      : context.day(d);
}

class FaceItem extends StatelessWidget {
  const FaceItem(this.v, {super.key, required this.onTap});

  final RecordView v;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => switch (v.face) {
    Face.people => _person(context),
    Face.sign => _sign(context),
    Face.paper || Face.book => _paper(context),
    Face.ledger => _ledger(context),
    Face.bank || Face.price => _price(context),
    Face.dial => _dial(context),
    Face.agenda || Face.clock => _agenda(context),
    Face.swim => _span(context),
    Face.work => _work(context),
    Face.route => _route(context),
    Face.lane => _lane(context),
    Face.queue => _queue(context),
    Face.matrix => _matrix(context),
    Face.runway => _runway(context),
    Face.rack || Face.key || Face.sim => _rack(context),
    Face.tag => _tag(context),
    Face.shelf => _shelf(context),
    Face.art => _art(context),
    Face.tree || Face.floor => _tree(context),
    Face.ladder => _ladder(context),
    Face.flow => _flow(context),
    Face.rule => _rule(context),
    null => RecordRow(v, onTap: onTap),
  };

  TextTheme _t(BuildContext c) => c.text;

  Widget _title(BuildContext context, {TextStyle? style, int lines = 2}) =>
      Text(
        isolateDays(v.title),
        maxLines: lines,
        overflow: TextOverflow.ellipsis,
        style: style ?? _t(context).titleMedium,
      );

  Widget _status() =>
      v.status == null ? const SizedBox.shrink() : StatusPill(v.status!);

  Widget _facts(BuildContext context, List<String> roles, {int lines = 1}) {
    final s = [for (final r in roles) ?v.text(context, r)];
    return s.isEmpty
        ? const SizedBox.shrink()
        : Text(
            s.join(' · '),
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
            style: _t(context).bodySmall,
          );
  }

  Widget _tile(Widget child, {EdgeInsets? padding}) => Panel(
    onTap: onTap,
    padding: padding ?? const EdgeInsets.all(Gap.l),
    child: child,
  );

  // ملف شخصي: صورة كبيرة بلون صاحبها، دوره، قسمه، ومدة خدمته.
  Widget _person(BuildContext context) {
    final since = v.date('since');
    return _tile(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LynAvatar(v.title, size: 72),
          const SizedBox(width: Gap.l),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _title(context, style: _t(context).titleLarge),
                _facts(context, ['sub', 'mail']),
                const SizedBox(height: Gap.s),
                Wrap(
                  spacing: Gap.s,
                  runSpacing: Gap.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (v.text(context, 'grp') case final String g)
                      LinkChip(g, hue: Hue.orchid),
                    _status(),
                  ],
                ),
                if (since != null || v.raw('place') != null) ...[
                  const SizedBox(height: Gap.s),
                  _facts(context, ['place', 'since']),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // لافتة منشأة: رقعة لونها واسمها، وتحتها ما يُستعمل منها.
  Widget _sign(BuildContext context) => _tile(
    padding: EdgeInsets.zero,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 92,
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.all(Gap.m),
          alignment: AlignmentDirectional.bottomStart,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                context.lyn.hue(nameHue(v.title)).blockA,
                context.lyn.hue(nameHue(v.title)).blockB,
              ],
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            v.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _t(context).titleMedium!
                .copyWith(color: context.lyn.hue(nameHue(v.title)).on),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _facts(context, ['sub'], lines: 2),
              _facts(context, ['kind', 'place'], lines: 2),
              if (v.raw('tel') case final Object tel) ...[
                const SizedBox(height: Gap.s),
                LinkChip(
                  '$tel',
                  icon: LynIcons.phone,
                  onTap: () => launchUrl(Uri(scheme: 'tel', path: '$tel')),
                ),
              ],
              if (v.status != null) ...[
                const SizedBox(height: Gap.s),
                _status(),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  // ورقة: نوعها فوق، عنوانها، طرفها، ومدتها خط أسفلها.
  Widget _paper(BuildContext context) {
    final from = v.date('from'), to = v.date('to');
    final amount = v.money('amt');
    return Paper(
      onTap: onTap,
      hue: v.hue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 26),
            child: _facts(context, ['kind', 'no', 'ver']),
          ),
          const SizedBox(height: Gap.xs),
          _title(context, style: _t(context).titleLarge),
          _facts(context, ['by']),
          if (amount != null) ...[
            const SizedBox(height: Gap.m),
            Text(amount, style: _t(context).headlineSmall),
          ],
          const SizedBox(height: Gap.m),
          if (from != null && to != null)
            _dates(context, from, to)
          else if (to != null)
            _due(context, to),
          if (v.status != null) ...[
            const SizedBox(height: Gap.m),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _status(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dates(BuildContext context, DateTime from, DateTime to) =>
      spanLine(context, v, from, to);

  static int _daysTo(DateTime d) =>
      DateUtils.dateOnly(d)
          .difference(DateUtils.dateOnly(DateTime.now()))
          .inDays;

  Widget _due(BuildContext context, DateTime to) {
    final d = _daysTo(to);
    return Text(
      context.days(d),
      style: _t(context).labelMedium!.copyWith(
        color: d < 0
            ? context.lyn.bad
            : d <= 14
            ? context.lyn.warn
            : null,
      ),
    );
  }

  // قيد دفتر: المبلغ على حافته، وتحته ما سُدد منه.
  Widget _ledger(BuildContext context) {
    final total = v.number('amt') ?? 0, paid = v.number('paid');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.text(context, 'by') ?? v.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _t(context).titleSmall,
                      ),
                      Text(
                        [
                          if (v.text(context, 'by') != null) v.title,
                          ?v.text(context, 'kind'),
                          if (v.date('at') case final DateTime d)
                            context.day(d),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _t(context).bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Gap.m),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (v.money('amt') case final String m)
                      Text(m, style: _t(context).titleMedium),
                    if (v.status != null) _status(),
                  ],
                ),
              ],
            ),
            if (paid != null && paid > 0 && total > 0) ...[
              const SizedBox(height: Gap.s),
              Meter(paid / total, hue: Hue.azure, height: 5),
            ],
          ],
        ),
      ),
    );
  }

  // بطاقة رقم: السعر أو الرصيد هو العنوان.
  Widget _price(BuildContext context) {
    final low =
        v.number('min') != null &&
        v.number('amt') != null &&
        v.number('amt')! < v.number('min')!;
    return _tile(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(context, lines: 1),
          _facts(context, ['by', 'kind', 'ref']),
          const SizedBox(height: Gap.l),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: Gap.s,
            children: [
              Text(
                v.money('amt') ?? '—',
                style: _t(context).headlineMedium!
                    .copyWith(color: low ? context.lyn.bad : null),
              ),
              if (v.text(context, 'cycle') case final String c)
                Text('/ $c', style: _t(context).bodySmall),
              if (v.money('was') case final String w)
                Text(
                  w,
                  style: _t(context).bodySmall!
                      .copyWith(decoration: TextDecoration.lineThrough),
                ),
            ],
          ),
          if (v.text(context, 'text') case final String t) ...[
            const SizedBox(height: Gap.m),
            Text(
              t,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: _t(context).bodySmall,
            ),
          ],
          if (v.status != null) ...[
            const SizedBox(height: Gap.m),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _status(),
            ),
          ],
        ],
      ),
    );
  }

  // هدف: كم بلغ، على مقياس من بدايته لغايته.
  Widget _dial(BuildContext context) {
    final cur = v.number('cur'), goal = v.number('goal');
    final base = v.number('base') ?? 0;
    final part = v.number('pct') != null
        ? v.number('pct')! / 100
        : cur != null && goal != null && goal != base
        ? (cur - base) / (goal - base)
        : null;
    return _tile(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(context),
          _facts(context, ['kind', 'sub', 'who']),
          const SizedBox(height: Gap.l),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                part == null
                    ? v.money('amt') ?? v.text(context, 'cur') ?? '—'
                    : '${(part * 100).round()}%',
                style: _t(context).headlineMedium,
              ),
              const Spacer(),
              if (part != null && goal != null)
                Text(
                  '${v.text(context, 'cur')} ${context.l.faceOf(v.text(context, 'goal')!)}'
                  ' ${v.text(context, 'unit') ?? ''}',
                  style: _t(context).bodySmall,
                ),
            ],
          ),
          if (part != null) ...[
            const SizedBox(height: Gap.s),
            Meter(part.clamp(0, 1), hue: v.hue, height: 10),
          ],
          if (v.date('from') != null && v.date('to') != null) ...[
            const SizedBox(height: Gap.m),
            _dates(context, v.date('from')!, v.date('to')!),
          ],
          if (v.status != null) ...[
            const SizedBox(height: Gap.m),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _status(),
            ),
          ],
        ],
      ),
    );
  }

  // موعد: الساعة عموداً، وخط اليوم بجانبه.
  Widget _agenda(BuildContext context) {
    final at = v.date('at');
    final timed = v.field('at')?.type == 'dt' && at != null;
    final time = timed
        ? context.clock(at)
        : v.text(context, 'in') ?? v.text(context, 'n') ?? '';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.m),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 64,
                child: Text(time, style: _t(context).labelLarge),
              ),
              Container(
                width: 4,
                margin: const EdgeInsetsDirectional.only(end: Gap.m),
                decoration: BoxDecoration(
                  color: context.lyn.hue(v.hue).mark,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _title(context, style: _t(context).titleSmall),
                    _facts(context, ['kind', 'ref', 'who', 'out']),
                    if (v.text(context, 'text') case final String t)
                      Text(
                        t,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: _t(context).bodySmall,
                      ),
                    if (v.number('pct') != null) ...[
                      const SizedBox(height: Gap.s),
                      Meter(v.number('pct')! / 100, hue: v.hue, height: 5),
                    ],
                  ],
                ),
              ),
              if (v.status != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: Gap.s),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: _status(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // فترة: من وإلى على خط، ومن صاحبها.
  Widget _span(BuildContext context) {
    final from = v.date('from'), to = v.date('to');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(Gap.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _title(context, style: _t(context).titleSmall, lines: 1),
                      _facts(context, ['who', 'kind', 'ref']),
                    ],
                  ),
                ),
                _status(),
              ],
            ),
            if (from != null && to != null) ...[
              const SizedBox(height: Gap.m),
              _dates(context, from, to),
            ],
          ],
        ),
      ),
    );
  }

  // مهمة: محطتها دائرة، وموعدها على الحافة.
  Widget _work(BuildContext context) {
    final step = v.stage?.options?.indexOf(v.status ?? '') ?? -1;
    final total = v.stage?.options?.length ?? 0;
    final done = toneOf(v.status ?? '') == Tone.ok;
    final hue = context.lyn.hue(done ? Hue.teal : statusHue(v.status ?? ''));
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: 14),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 30,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: done
                        ? 1
                        : total < 2 || step < 0
                        ? 0
                        : (step + 1) / total,
                    strokeWidth: 4,
                    color: hue.mark,
                    backgroundColor: context.lyn.body,
                  ),
                  if (done) Icon(LynIcons.check, size: 16, color: hue.ink),
                ],
              ),
            ),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title(context, style: _t(context).titleSmall),
                  Text(
                    [
                      ?v.status,
                      ?v.text(context, 'pri'),
                      ?v.text(context, 'ref'),
                      ?v.text(context, 'who'),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(context).bodySmall,
                  ),
                  if (v.digital)
                    Row(
                      children: [
                        ExcludeSemantics(
                          child: LynGlyph(
                            '🤖',
                            size: 14,
                            color: context.lyn.hue(Hue.violet).ink,
                          ),
                        ),
                        const SizedBox(width: Gap.xs),
                        Flexible(
                          child: Text(
                            context.l.wfDigital,
                            style: _t(context).labelMedium!.copyWith(
                              color: context.lyn.hue(Hue.violet).ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (v.date('to') case final DateTime to when !done)
              _due(context, to),
          ],
        ),
      ),
    );
  }

  Widget _stations(BuildContext context) {
    final o = v.stage?.options ?? const <String>[];
    final i = o.indexOf(v.status ?? '');
    if (o.length < 2 || i < 0) return _status();
    final c = context.lyn;
    final mark = c.hue(v.hue).mark;
    return Semantics(
      label: v.status,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var n = 0; n < o.length; n++) ...[
                if (n > 0)
                  Expanded(
                    child: Container(
                      height: 3,
                      color: n <= i ? mark : c.lineStrong,
                    ),
                  ),
                Container(
                  width: n == i ? 16 : 9,
                  height: n == i ? 16 : 9,
                  decoration: BoxDecoration(
                    color: n < i ? mark : c.card,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: n <= i ? mark : c.lineStrong,
                      width: n == i ? 5 : 2,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: Gap.xs),
          Text(v.status!, style: _t(context).labelMedium),
        ],
      ),
    );
  }

  // مشروع: خط مراحله هو صورته، وتحته نسبة إنجازه ومدته.
  Widget _route(BuildContext context) => _tile(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            LynAvatar(v.title, size: 48),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title(context),
                  _facts(context, ['ref', 'who', 'pri']),
                ],
              ),
            ),
            if (v.text(context, 'pct') case final String p)
              Text('$p%', style: _t(context).titleLarge),
          ],
        ),
        const SizedBox(height: Gap.l),
        _stations(context),
        if (v.date('from') != null && v.date('to') != null) ...[
          const SizedBox(height: Gap.l),
          _dates(context, v.date('from')!, v.date('to')!),
        ],
      ],
    ),
  );

  // علاقة تتحرك: أين وصلت وما موعدها التالي وقيمتها.
  Widget _lane(BuildContext context) => _tile(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title(context),
                  _facts(context, ['sub', 'who', 'mark']),
                ],
              ),
            ),
            if (v.yes('star'))
              Icon(LynIcons.star, color: context.lyn.hue(Hue.amber).mark),
            if (v.money('amt') case final String m)
              Text(m, style: _t(context).titleMedium),
          ],
        ),
        const SizedBox(height: Gap.m),
        _stations(context),
        if (v.date('next') case final DateTime d) ...[
          const SizedBox(height: Gap.s),
          Row(
            children: [
              Icon(LynIcons.calendarDays, size: 16, color: context.lyn.inkSoft),
              const SizedBox(width: Gap.s),
              Expanded(
                child: Text(context.date(d), style: _t(context).bodySmall),
              ),
              _due(context, d),
            ],
          ),
        ],
      ],
    ),
  );

  // طلب وارد: صاحبه يتكلم أولاً، ثم نصه، ثم حاله.
  Widget _queue(BuildContext context) {
    final by = v.text(context, 'by');
    return _tile(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (by != null) ...[
            Row(
              children: [
                LynAvatar(by, size: 28),
                const SizedBox(width: Gap.s),
                Expanded(
                  child: Text(
                    [by, ?v.text(context, 'via')].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(context).labelMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.s),
          ],
          _title(context),
          if (v.text(context, 'text') case final String t)
            Text(
              t,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _t(context).bodySmall,
            ),
          const SizedBox(height: Gap.m),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _status(),
              if (v.text(context, 'pri') case final String p) StatusPill(p),
              if (v.text(context, 'kind') case final String k)
                Text(k, style: _t(context).bodySmall),
              if (v.date('to') case final DateTime d) _due(context, d),
            ],
          ),
        ],
      ),
    );
  }

  // مخاطرة/فكرة: موضعها على شبكة محورين.
  Widget _matrix(BuildContext context) {
    final x = v.step('x'), y = v.step('y');
    return _tile(
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _title(context),
                _facts(context, ['kind', 'ref', 'who']),
                const SizedBox(height: Gap.s),
                Text(
                  [
                    for (final r in ['y', 'x'])
                      if (v.text(context, r) case final String t)
                        '${v.field(r)!.label}: $t',
                  ].join('  ·  '),
                  style: _t(context).labelMedium,
                ),
                const SizedBox(height: Gap.s),
                _status(),
              ],
            ),
          ),
          if (x != null && y != null)
            _Matrix(x: x, y: y, hue: context.lyn.hue(v.hue)),
        ],
      ),
    );
  }

  // مدرج: ما بقي حتى النهاية رقم كبير، والمسافة خط.
  Widget _runway(BuildContext context) {
    final to = v.date('to'), from = v.date('from');
    final d = to == null ? null : _daysTo(to);
    final c = context.lyn;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(Gap.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _title(context, lines: 1),
                      _facts(context, ['by', 'ref', 'who']),
                    ],
                  ),
                ),
                const SizedBox(width: Gap.m),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (d != null)
                      Text(
                        context.days(d),
                        style: _t(context).titleMedium!.copyWith(
                          color: d < 0
                              ? c.bad
                              : d <= 30
                              ? c.warn
                              : c.ink,
                        ),
                      ),
                    if (to != null)
                      Text(context.date(to), style: _t(context).bodySmall),
                  ],
                ),
              ],
            ),
            if (d != null) ...[
              const SizedBox(height: Gap.m),
              Meter(
                from != null && to!.isAfter(from)
                    ? (DateTime.now().difference(from).inHours /
                              to.difference(from).inHours)
                          .clamp(0, 1)
                    : (1 - d / 365).clamp(0, 1),
                hue: d < 0
                    ? Hue.coral
                    : d <= 30
                    ? Hue.amber
                    : Hue.teal,
                height: 6,
              ),
            ],
            if (v.field('auto') != null && v.yes('auto')) ...[
              const SizedBox(height: Gap.s),
              Row(
                children: [
                  const Lamp(on: true, size: 10),
                  const SizedBox(width: Gap.s),
                  Text(v.field('auto')!.label, style: _t(context).bodySmall),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // وحدة رف: مصباح حالها، عنوانها التقني، ومواصفاتها.
  Widget _rack(BuildContext context) {
    final host = v.text(context, 'host');
    final tone = toneOf(v.status ?? '');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: 14),
        child: Row(
          children: [
            Lamp(
              on: statusHue(v.status) == Hue.teal || v.yes('two'),
              hue: tone == Tone.bad ? Hue.coral : Hue.teal,
              size: 14,
            ),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title(context, style: _t(context).titleSmall, lines: 1),
                  if (host != null)
                    Text(
                      host,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: _t(context).labelMedium,
                    ),
                  _facts(context, [
                    'kind',
                    'sub',
                    'by',
                    'place',
                    'a',
                    'b',
                    'c',
                  ]),
                ],
              ),
            ),
            const SizedBox(width: Gap.s),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (v.status != null)
                  Text(v.status!, style: _t(context).labelMedium),
                if (v.date('to') case final DateTime d) _due(context, d),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // وسم أصل: رمزه مطبوع كما على الجهاز.
  Widget _tag(BuildContext context) => _tile(
    Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: context.lyn.ground,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: Gap.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (v.text(context, 'code') case final String c)
                Text(
                  c,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: _t(context).labelLarge!
                      .copyWith(color: context.lyn.hue(Hue.amber).ink),
                ),
              if (v.text(context, 'code') != v.title) _title(context),
              _facts(context, ['kind', 'sub', 'who', 'ref']),
              if (v.status != null) ...[
                const SizedBox(height: Gap.s),
                _status(),
              ],
            ],
          ),
        ),
        const IconTile(icon: LynIcons.package, hue: Hue.amber, size: 52),
      ],
    ),
  );

  // رف: الكمية كومة، وحد إعادة الطلب خط عليها.
  Widget _shelf(BuildContext context) {
    final n = v.number('n') ?? 0, min = v.number('min') ?? 0;
    final low = v.raw('n') != null && v.raw('min') != null && n <= min;
    return _tile(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${v.text(context, 'n') ?? '—'} ${v.text(context, 'unit') ?? ''}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _t(context).headlineSmall!
                .copyWith(color: low ? context.lyn.bad : null),
          ),
          const SizedBox(height: Gap.s),
          Meter(
            min <= 0 ? (n > 0 ? 1 : 0) : (n / (min * 4)).clamp(0, 1),
            hue: low ? Hue.coral : Hue.amber,
            height: 10,
          ),
          const SizedBox(height: Gap.m),
          _title(context, style: _t(context).titleSmall),
          _facts(context, ['code', 'grp']),
          if (low)
            Text(
              context.l.faceLow,
              style: _t(context).labelMedium!.copyWith(color: context.lyn.bad),
            ),
        ],
      ),
    );
  }

  // عمل فني: مساحته لونه ونوعه، والاسم تحته كلوحة معرض.
  Widget _art(BuildContext context) => _tile(
    padding: const EdgeInsets.all(6),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 120,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.lyn.wash(nameHue(v.title)),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            v.module == 'apps' ? LynIcons.smartphone : LynIcons.image,
            size: 40,
            color: context.lyn.hue(nameHue(v.title)).ink,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(Gap.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title(context, style: _t(context).titleSmall),
              _facts(context, ['kind', 'ver', 'who']),
              const SizedBox(height: Gap.xs),
              _status(),
              if (v.date('to') case final DateTime d) _due(context, d),
            ],
          ),
        ),
      ],
    ),
  );

  // شجرة: الرمز يحدد العمق.
  Widget _tree(BuildContext context) {
    final code = v.text(context, 'code') ?? v.text(context, 'desk');
    final deep = '.'.allMatches(code ?? '').length;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          Gap.l + deep * 18,
          Gap.m,
          Gap.l,
          Gap.m,
        ),
        child: Row(
          children: [
            if (code != null) ...[
              Container(
                constraints: const BoxConstraints(maxWidth: 110),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: context.lyn.wash(v.hue),
                  borderRadius: BorderRadius.circular(Corner.mark),
                ),
                child: Text(
                  code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: _t(context).labelMedium,
                ),
              ),
              const SizedBox(width: Gap.m),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title(context, style: _t(context).titleSmall, lines: 1),
                  _facts(context, ['grp', 'zone', 'sub', 'who', 'ref']),
                ],
              ),
            ),
            _status(),
          ],
        ),
      ),
    );
  }

  // مهارة: درجتها على سلم خياراتها.
  Widget _ladder(BuildContext context) {
    final lvl = v.step('lvl'), req = v.step('req');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(Gap.l),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title(context, style: _t(context).titleSmall),
                  _facts(context, ['who', 'lvl', 'kind']),
                ],
              ),
            ),
            if (lvl != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < lvl.$2; i++)
                    Container(
                      width: 9,
                      height: 10 + i * 6,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: i <= lvl.$1
                            ? context.lyn.hue(v.hue).mark
                            : context.lyn.body,
                        borderRadius: BorderRadius.circular(3),
                        border: req != null && i == req.$1
                            ? Border.all(color: context.lyn.ink, width: 2)
                            : null,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // حركة: من ← إلى وما بينهما.
  Widget _flow(BuildContext context) {
    Widget end(String? s) => Expanded(
      child: Text(
        s ?? '—',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: _t(context).titleSmall,
      ),
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(Gap.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                end(v.text(context, 'a')),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.m),
                  child: Icon(
                    LynIcons.arrowRight,
                    color: context.lyn.hue(v.hue).mark,
                  ),
                ),
                end(v.text(context, 'b')),
              ],
            ),
            const SizedBox(height: Gap.xs),
            Text(
              [
                v.title,
                ?v.text(context, 'n'),
                ?v.text(context, 'kind'),
                ?v.text(context, 'at'),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(context).bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  // قاعدة: جملة شرط وجواب.
  Widget _rule(BuildContext context) {
    Widget line(String word, List<String> roles, Hue hue) {
      final parts = [for (final r in roles) ?v.text(context, r)];
      if (parts.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: Gap.s),
        child: Wrap(
          spacing: Gap.s,
          runSpacing: Gap.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(word, style: _t(context).labelMedium),
            for (final p in parts) LinkChip(p, hue: hue),
          ],
        ),
      );
    }

    return _tile(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _title(context)),
              _status(),
            ],
          ),
          line(context.l.faceWhen, [
            'trigger',
            'mod',
            'field',
            'op',
            'val',
          ], Hue.teal),
          line(context.l.faceThen, ['then', 'then2', 'then3'], Hue.violet),
        ],
      ),
    );
  }
}

/// سطر سجل عام — وضع «سطور» لكل الوحدات.
class RecordRow extends StatelessWidget {
  const RecordRow(this.v, {super.key, required this.onTap});

  final RecordView v;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      LynRow(title: v.title, status: v.status, onTap: onTap);
}

class _Matrix extends StatelessWidget {
  const _Matrix({required this.x, required this.y, required this.hue});

  final (int, int) x, y;
  final HueTokens hue;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Column(
      children: [
        for (var r = y.$2 - 1; r >= 0; r--)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < x.$2; i++)
                Container(
                  width: 16,
                  height: 16,
                  margin: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    color: i == x.$1 && r == y.$1 ? hue.mark : context.lyn.body,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
            ],
          ),
      ],
    ),
  );
}

/// مدة السجل على خط. عمل لم يُنجز بعد موعده متأخر، أما إجازة أو عقد مضى
/// فمدة انتهت؛ وتاريخان معكوسان في البيانات يُكتبان ولا يُرسمان.
Widget spanLine(
  BuildContext context,
  RecordView v,
  DateTime from,
  DateTime to,
) {
  if (to.isBefore(from)) {
    return Text(
      '${v.field('from')!.label}: ${context.date(from)} · '
      '${v.field('to')!.label}: ${context.date(to)}',
      style: context.text.bodySmall,
    );
  }
  final days = DateUtils.dateOnly(to)
      .difference(DateUtils.dateOnly(DateTime.now()))
      .inDays;
  final work = v.face == Face.route || v.face == Face.work;
  return DateLine(
    from: from,
    to: to,
    fromLabel: context.date(from),
    toLabel: context.date(to),
    note: days < 0 && !work ? context.l.dateEnded(-days) : context.days(days),
    late: work,
    hue: v.hue,
  );
}
