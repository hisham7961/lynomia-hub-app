/// مراكز التشغيل: النشاط خط زمن، الفريق بطاقات بأقسامه، المؤشرات عدادات،
/// التكاملات شبكة حية، والأمن درجة وفحوص ومفاتيح تجميد.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/viz.dart';
import '../../design/widgets.dart';
import 'company_parts.dart' show serverText;

// ───────────────────────── النشاط

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final List<J> _more = [];
  String? _next;

  Future<J> _load() async {
    final d = await context.hub.ops.activity();
    _more.clear();
    _next = d.s('next_before');
    return d;
  }

  Future<void> _older() => lynRun(context, () async {
    final d = await context.hub.ops.activity(before: _next);
    if (!mounted) return;
    setState(() {
      _more.addAll(d.l('items'));
      _next = d.s('next_before');
    });
  });

  static (IconData, Tone) _look(String a) {
    bool has(String w) => a.contains(w);
    if (has('مريب') || has('فشل')) return (LynIcons.triangleAlert, Tone.bad);
    if (has('حذف')) return (LynIcons.trash2, Tone.bad);
    if (has('دخول')) return (LynIcons.logIn, Tone.neutral);
    if (has('إنشاء') || has('إضافة')) return (LynIcons.plus, Tone.ok);
    if (has('تعديل') || has('تحديث')) return (LynIcons.pencil, Tone.info);
    if (has('اعتماد')) return (LynIcons.stamp, Tone.ok);
    return (LynIcons.activity, Tone.neutral);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.activityTitle)),
      body: LoadView<J>(
        load: _load,
        emptyWhen: (d) => d.l('items').isEmpty,
        builder: (context, d, _) {
          final days = <String, List<J>>{};
          for (final e in [...d.l('items'), ..._more]) {
            final at = e.at('created_at');
            (days[at == null ? '' : context.day(at)] ??= []).add(e);
          }
          return LynList(
            children: [
              for (final day in days.entries) ...[
                SectionHead(day.key, count: day.value.length),
                Panel(
                  child: ThreadView([
                    for (final e in day.value)
                      ThreadNode(
                        icon: _look(e.str('action')).$1,
                        tone: _look(e.str('action')).$2,
                        title: [
                          e.str('action'),
                          if (e.s('name') != e.s('user')) e.str('name'),
                        ].where((s) => s.isNotEmpty).join(': '),
                        note: [
                          e.str('user'),
                          e.str('module_label'),
                        ].where((s) => s.isNotEmpty).join(' · '),
                        trailing: Text(
                          e.at('created_at') == null
                              ? ''
                              : context.clock(e.at('created_at')!),
                          style: context.text.labelSmall,
                        ),
                        onTap: e.s('module') == null || e.s('record_id') == null
                            ? null
                            : () => context.push(
                                '/r/${e.str('module')}/${e.str('record_id')}',
                              ),
                      ),
                  ]),
                ),
              ],
              if (_next != null)
                TextButton(onPressed: _older, child: Text(l.loadMore)),
            ],
          );
        },
      ),
    );
  }
}

// ───────────────────────── الفريق

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.teamTitle)),
      body: LoadView<J>(
        load: context.hub.ops.team,
        emptyWhen: (d) => d.l('departments').isEmpty,
        builder: (context, d, _) {
          final alerts = d.l('alerts');
          return LynList(
            children: [
              if (alerts.isNotEmpty) ...[
                SignalBlock(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HueText(
                        '${l.teamAlerts} · ${alerts.length}',
                        context.text.titleMedium,
                      ),
                      const SizedBox(height: Gap.s),
                      for (final a in alerts.take(4))
                        InkWell(
                          onTap: a.s('employee_id') == null
                              ? null
                              : () => context.push(
                                  '/r/hr/${a.str('employee_id')}',
                                ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                HueText(
                                  '${a.str('who')} — ${a.str('title')}',
                                  context.text.titleSmall,
                                ),
                                HueText(
                                  a.str('why'),
                                  context.text.bodySmall,
                                  lines: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              for (final dep in d.l('departments')) ...[
                SectionHead(dep.str('name'), count: dep.l('members').length),
                AutoGrid(
                  min: 160,
                  children: [for (final m in dep.l('members')) _Member(m)],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Member extends StatelessWidget {
  const _Member(this.m);

  final J m;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: () => context.push('/r/hr/${m.str('id')}'),
    child: Column(
      children: [
        Badge(
          isLabelVisible: m.b('needs_attention'),
          backgroundColor: context.lyn.hot,
          label: Icon(LynIcons.info, size: 11, color: context.lyn.onHot),
          child: LynAvatar(m.str('name'), size: 60),
        ),
        const SizedBox(height: Gap.s),
        Text(
          m.str('name'),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
        if (m.s('title') != null)
          Text(
            m.str('title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall,
          ),
        if (m.s('status') != null) ...[
          const SizedBox(height: Gap.s),
          StatusPill(m.str('status')),
        ],
      ],
    ),
  );
}

// ───────────────────────── المؤشرات

class KpisScreen extends StatelessWidget {
  const KpisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.kpisTitle)),
      body: LoadView<J>(
        load: context.hub.ops.kpis,
        emptyWhen: (d) => d.l('items').isEmpty,
        emptyMessage: l.kpisEmpty,
        emptyArt: ArtKind.empty,
        builder: (context, d, _) {
          final s = d.o('summary');
          return LynList(
            children: [
              Panel(
                padding: const EdgeInsets.all(20),
                child: Facts([
                  Fact('${s.i('on')}', l.kpiOnTrack, big: true),
                  Fact('${s.i('warn')}', l.kpiWarn, big: true),
                  Fact(
                    '${s.i('off')}',
                    l.kpiOff,
                    big: true,
                    color: s.i('off') > 0 ? context.lyn.bad : null,
                  ),
                ]),
              ),
              const SizedBox(height: Gap.m),
              AutoGrid(children: [for (final k in d.l('items')) _KpiDial(k)]),
            ],
          );
        },
      ),
    );
  }
}

class _KpiDial extends StatelessWidget {
  const _KpiDial(this.k);

  final J k;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tone = toneKey(switch (k.str('health')) {
      'on' => 'ok',
      final h => h,
    });
    final points = k.l('trend');
    final trend = [for (final p in points) p.n('value')];
    String point(J p) => [
      NumberFormat.decimalPattern('en').format(p.n('value')),
      if (p.at('at') case final at?) context.date(at),
    ].join('، ');
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(k.str('name'), style: context.text.titleSmall),
              ),
              StatusPill(k.str('health_label'), tone: tone),
            ],
          ),
          const SizedBox(height: Gap.s),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: Gap.s,
            children: [
              Text(
                k.s('shown') ?? l.kpiNoData,
                style: context.text.headlineMedium,
              ),
              if (k.has('target') && k.s('target_shown') != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    l.kpiTarget(k.str('target_shown')),
                    style: context.text.labelSmall,
                  ),
                ),
            ],
          ),
          if (trend.length > 1) ...[
            const SizedBox(height: Gap.s),
            SparkLine(
              trend,
              say: l.kpiTrendSay(point(points.first), point(points.last)),
              tone: tone,
              target: k.has('target') ? k.n('target') : null,
            ),
          ],
          if (k.has('rule'))
            _KpiRule(k)
          else if (k.s('explain') != null)
            Padding(
              padding: const EdgeInsets.only(top: Gap.s),
              child: Text(k.str('explain'), style: context.text.bodySmall),
            ),
          if (k.s('owner') != null)
            Text(l.kpiOwner(k.str('owner')), style: context.text.labelSmall),
        ],
      ),
    );
  }
}

/// من أين جاء الرقم: قاعدته بكلماتها، ونسختها ومنذ متى، ومصدرها لمن يفتحه.
class _KpiRule extends StatelessWidget {
  const _KpiRule(this.k);

  final J k;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final rule = k.o('rule');
    final since = rule.at('since');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Gap.s),
        for (final s in rule.l('sources'))
          Text(
            serverText(context, s.str('reads')),
            style: context.text.bodySmall,
          ),
        if (rule.l('sources').isEmpty && k.s('explain') != null)
          Text(
            serverText(context, k.str('explain')),
            style: context.text.bodySmall,
          ),
        Text(
          since == null
              ? l.kpiRuleFirst
              : l.kpiRule(rule.i('version'), context.date(since)),
          style: context.text.labelSmall,
        ),
        for (final s in rule.l('sources'))
          Padding(
            padding: const EdgeInsets.only(top: Gap.xs),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: s.b('visible') && s.has('module')
                  ? LinkChip(
                      s.str('label'),
                      onTap: () => context.push('/m/${s.str('module')}'),
                    )
                  : Text(
                      l.kpiSourceShut(s.str('label')),
                      style: context.text.labelSmall,
                    ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── التكاملات

class IntegrationsScreen extends StatelessWidget {
  const IntegrationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.integrationsTitle)),
      body: LoadView<J>(
        load: context.hub.ops.integrations,
        emptyWhen: (d) => d.l('items').isEmpty,
        builder: (context, d, _) {
          final items = [...d.l('items')]
            ..sort((a, b) => _rank(a).compareTo(_rank(b)));
          return LynList(
            children: [
              Panel(child: _Network(items)),
              const SizedBox(height: Gap.m),
              AutoGrid(children: [for (final i in items) _Link(i)]),
            ],
          );
        },
      ),
    );
  }

  static int _rank(J i) => switch (i.str('tone')) {
    'bad' => 0,
    'ok' => 1,
    _ => 2,
  };
}

/// الشبكة: المنصة في الوسط وكل وصلة على خط؛ المتصل خط ممتلئ والمعطل متقطع.
class _Network extends StatelessWidget {
  const _Network(this.items);

  final List<J> items;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Semantics(
      label: [
        for (final i in items) '${i.str('name')}: ${i.str('health_label')}',
      ].join('، '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 250,
          child: LayoutBuilder(
            builder: (context, box) {
              final center = Offset(box.maxWidth / 2, 125);
              final rx = box.maxWidth / 2 - 24, ry = 100.0;
              final pts = [
                for (var i = 0; i < items.length; i++)
                  center +
                      Offset(
                        rx * math.cos(2 * math.pi * i / items.length - .5),
                        ry * math.sin(2 * math.pi * i / items.length - .5),
                      ),
              ];
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _WiresPainter(center, pts, [
                        for (final i in items)
                          (
                            c.hue(toneHue(toneKey(i.str('tone')))).mark,
                            i.str('tone') == 'ok',
                          ),
                      ]),
                    ),
                  ),
                  Positioned(
                    left: center.dx - 32,
                    top: center.dy - 32,
                    child: Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.brand,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LynIcons.workflow,
                        color: c.onBrand,
                        size: 28,
                      ),
                    ),
                  ),
                  for (var i = 0; i < items.length; i++)
                    Positioned(
                      left: pts[i].dx - 20,
                      top: pts[i].dy - 20,
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.up,
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 3,
                            color: c
                                .hue(toneHue(toneKey(items[i].str('tone'))))
                                .mark,
                          ),
                        ),
                        child: Text(
                          LynAvatar.initial(items[i].str('name')),
                          style: context.text.titleSmall,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WiresPainter extends CustomPainter {
  _WiresPainter(this.center, this.pts, this.look);

  final Offset center;
  final List<Offset> pts;
  final List<(Color, bool)> look;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < pts.length; i++) {
      final (color, solid) = look[i];
      final pen = Paint()
        ..color = color
        ..strokeWidth = solid ? 4 : 2
        ..strokeCap = StrokeCap.round;
      final d = pts[i] - center;
      if (solid) {
        canvas.drawLine(center, pts[i], pen);
        continue;
      }
      final n = d.distance ~/ 10;
      for (var k = 0; k < n; k++) {
        canvas.drawLine(
          center + d * (k / n),
          center + d * ((k + .45) / n),
          pen,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_WiresPainter old) => true;
}

class _Link extends StatelessWidget {
  const _Link(this.i);

  final J i;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tone = toneKey(i.str('tone'));
    final dir = i.str('direction');
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                icon: switch (dir) {
                  'in' => LynIcons.download,
                  'out' => LynIcons.upload,
                  _ => LynIcons.refreshCw,
                },
                tone: tone,
              ),
              const SizedBox(width: Gap.m),
              Expanded(
                child: Text(i.str('name'), style: context.text.titleSmall),
              ),
            ],
          ),
          const SizedBox(height: Gap.s),
          StatusPill(i.str('health_label'), tone: tone),
          const SizedBox(height: Gap.s),
          Text(i.str('about'), style: context.text.bodySmall),
          if (i.l('stats').isNotEmpty) ...[
            const SizedBox(height: Gap.m),
            Wrap(
              spacing: Gap.xl,
              runSpacing: Gap.s,
              children: [
                for (final s in i.l('stats'))
                  Fact(s.str('value'), s.str('label')),
              ],
            ),
          ],
          if (i.at('last_ok_at') != null)
            Padding(
              padding: const EdgeInsets.only(top: Gap.s),
              child: Text(
                l.integrationLastOk(context.ago(i.at('last_ok_at'))),
                style: context.text.labelSmall,
              ),
            ),
          if (i.at('last_fail_at') != null)
            Text(
              l.integrationLastFail(context.ago(i.at('last_fail_at'))),
              style: context.text.labelSmall!.copyWith(color: context.lyn.bad),
            ),
          if (i.s('last_error') != null)
            Text(
              i.str('last_error'),
              style: context.text.bodySmall!.copyWith(color: context.lyn.bad),
            ),
        ],
      ),
    );
  }
}

// ───────────────────────── الأمن

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.securityTitle)),
      body: LoadView<J>(
        load: context.hub.ops.security,
        builder: (context, d, reload) {
          final s = d.o('summary');
          final checks = [...d.l('checks')]
            ..sort((a, b) => _rank(a).compareTo(_rank(b)));
          return LynList(
            children: [
              Panel(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    ScoreArc(
                      s.i('score'),
                      label: l.securityScoreShort,
                      size: 124,
                    ),
                    const SizedBox(width: Gap.xl),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (k, tone, label) in [
                            ('bad', Tone.bad, l.securityBad),
                            ('wn', Tone.warn, l.securityWarn),
                            ('ok', Tone.ok, l.securityOk),
                          ])
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  Lamp(on: s.i(k) > 0, hue: toneHue(tone)),
                                  const SizedBox(width: Gap.s),
                                  Expanded(
                                    child: Text(
                                      label,
                                      style: context.text.bodySmall,
                                    ),
                                  ),
                                  Text(
                                    '${s.i(k)}',
                                    style: context.text.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (d.l('freezes').isNotEmpty) ...[
                SectionHead(l.securityFreezes),
                Panel.rows([
                  for (final f in d.l('freezes')) _Freeze(f, reload: reload),
                ]),
              ],
              SectionHead(l.securityChecks, count: checks.length),
              Panel.rows([for (final k in checks) _Check(k)]),
              SectionHead(l.securitySessions, count: d.l('sessions').length),
              Panel.rows([
                for (final x in d.l('sessions')) _Session(x, reload: reload),
              ]),
            ],
          );
        },
      ),
    );
  }

  static int _rank(J c) => switch (c.str('tone')) {
    'bad' => 0,
    'wn' => 1,
    _ => 2,
  };
}

class _Freeze extends StatelessWidget {
  const _Freeze(this.f, {required this.reload});

  final J f;
  final Future<void> Function() reload;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final on = f.b('on');
    return LynRow(
      icon: on ? LynIcons.snowflake : LynIcons.lockOpen,
      hue: on ? Hue.sky : null,
      title: f.str('label'),
      subtitle: on ? l.securityFrozen : l.securityRunning,
      trailing: Switch(
        value: on,
        onChanged: (v) async {
          if (v &&
              !await lynConfirm(
                context,
                title: '${l.securityFreeze}: ${f.str('label')}',
                body: l.securityFreezeBody,
                action: l.securityFreeze,
                cancel: l.actionCancel,
                danger: true,
              )) {
            return;
          }
          if (!context.mounted) return;
          await lynRun(
            context,
            () => context.hub.ops.freeze(f.str('key'), v),
            done: v ? l.securityFrozen : l.securityRunning,
          );
          await reload();
        },
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.k);

  final J k;

  @override
  Widget build(BuildContext context) {
    final tone = toneKey(k.str('tone'));
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: tone == Tone.bad,
        shape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 14),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading: Icon(
          tone == Tone.ok ? LynIcons.circleCheck : LynIcons.triangleAlert,
          color: context.lyn.fg(tone),
        ),
        title: Text(
          k.i('count') > 0
              ? '${k.str('label')} · ${k.i('count')}'
              : k.str('label'),
          style: context.text.titleSmall,
        ),
        children: [
          Text(k.str('why'), style: context.text.bodySmall),
          if (k.s('fix') != null) ...[
            const SizedBox(height: Gap.s),
            Text(
              '${context.l.securityFix}: ${k.str('fix')}',
              style: context.text.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

/// جهاز من ترويسة متصفحه — الاسم المقروء لا السلسلة الخام.
(IconData, String) deviceLook(String ua) {
  final phone = RegExp('iPhone|Android|Mobile').hasMatch(ua);
  final os = ua.contains('iPhone') || ua.contains('iPad')
      ? 'iOS'
      : ua.contains('Android')
      ? 'Android'
      : ua.contains('Windows')
      ? 'Windows'
      : ua.contains('Mac OS')
      ? 'macOS'
      : ua.contains('Linux')
      ? 'Linux'
      : '';
  final app = ua.contains('Edg/')
      ? 'Edge'
      : ua.contains('Chrome')
      ? 'Chrome'
      : ua.contains('Firefox')
      ? 'Firefox'
      : ua.contains('Safari')
      ? 'Safari'
      : '';
  final name = [app, os].where((s) => s.isNotEmpty).join(' · ');
  return (
    phone ? LynIcons.smartphone : LynIcons.monitor,
    name.isEmpty ? (ua.length > 40 ? ua.substring(0, 40) : ua) : name,
  );
}

class _Session extends StatelessWidget {
  const _Session(this.x, {required this.reload});

  final J x;
  final Future<void> Function() reload;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final (icon, device) = deviceLook(x.str('device'));
    return LynRow(
      icon: icon,
      hue: x.b('live') ? Hue.teal : null,
      title: x.str('user'),
      subtitle: [
        device,
        x.str('ip'),
        x.b('live') ? l.securityLive : context.ago(x.at('last_seen_at')),
      ].where((s) => s.isNotEmpty).join(' · '),
      trailing: IconButton(
        tooltip: l.accountSessionRevoke,
        icon: const Icon(LynIcons.ban),
        onPressed: () async {
          if (!await lynConfirm(
            context,
            title: l.accountSessionRevoke,
            body: l.securityRevokeBody,
            action: l.accountSessionRevoke,
            cancel: l.actionCancel,
            danger: true,
          )) {
            return;
          }
          if (!context.mounted) return;
          if (await lynRun(
            context,
            () => context.hub.ops.revokeSession(x.str('id')),
            done: l.securityRevoked,
          )) {
            await reload();
          }
        },
      ),
    );
  }
}
