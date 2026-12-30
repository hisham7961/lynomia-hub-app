/// يوم العمل — لوح الوردية (حضرتُ/انصرفتُ) ثم تقرير اليوم. الموقع لا يُطلب إلا
/// إن كان الخادم يسجله وبموافقة صريحة لكل تسجيل.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';

typedef _Day = ({J? att, J? work});

class WorkdayScreen extends StatefulWidget {
  const WorkdayScreen({super.key});

  @override
  State<WorkdayScreen> createState() => _WorkdayScreenState();
}

class _WorkdayScreenState extends State<WorkdayScreen> {
  final _view = GlobalKey<LoadViewState<_Day>>();
  String? _mode;
  bool _share = false;
  bool _busy = false;

  Future<_Day> _load() async {
    final w = context.hub.work;
    try {
      final att = w.attendance();
      final work = w.today().then<J?>((v) => v, onError: (Object _) => null);
      return (att: await att, work: await work);
    } on ApiException catch (e) {
      // لا ملف موظف: حالة صادقة لا خطأ — لا حضور يُسجَّل على هذا الحساب.
      if (e.details['reason'] == 'no_employee_profile') {
        return (att: null, work: null);
      }
      rethrow;
    }
  }

  /// قراءة واحدة لحظة الضغط، أو null إن رُفض الإذن أو تعذرت.
  Future<Map<String, dynamic>?> _location() async {
    final source = context.hub.location;
    try {
      if (!await source.ensurePermission()) return null;
      final at = await source.current();
      return {
        'lat': at.lat,
        'lng': at.lng,
        'accuracy': ?at.accuracy,
        'location_consent': true,
      };
    } on Object {
      return null;
    }
  }

  Future<void> _punch(bool into) async {
    final l = context.l;
    final w = context.hub.work;
    final asked = _share;
    // الموافقة لهذه الضغطة وحدها — تُطفأ قبل إرسالها نجحت أم لا.
    setState(() {
      _busy = true;
      _share = false;
    });
    try {
      final at = asked ? await _location() : null;
      if (!mounted) return;
      final body = {if (into) 'mode': ?_mode, ...?at};
      await lynRun(
        context,
        () async {
          try {
            await (into ? w.checkIn(body) : w.checkOut(body));
          } on ApiException catch (e) {
            throw _refusal(l, e);
          }
        },
        done: asked && at == null
            ? l.workdayCheckedNoLocation
            : l.workdayChecked,
      );
      // ومع الرفض أيضاً: «سُجل مسبقاً» تعني أن الشاشة قديمة.
      if (mounted) await _view.currentState?.reload();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// سبب الرفض برمزه الآلي (`details.reason`) بلغة الواجهة، لا بنص الخادم.
  static ApiException _refusal(AppLocalizations l, ApiException e) {
    final text = switch (e.details['reason']) {
      'already_checked_in' => l.attendanceAlreadyIn,
      'open_shift_previous_day' => l.attendanceOpenShift,
      'not_checked_in' => l.attendanceNotIn,
      'already_checked_out' => l.attendanceAlreadyOut,
      'location_consent_required' => l.attendanceConsentRequired,
      'no_employee_profile' => l.workdayNoProfile,
      _ => null,
    };
    return text == null
        ? e
        : ApiException(
            code: e.code,
            httpStatus: e.httpStatus,
            message: text,
            details: e.details,
            requestId: e.requestId,
            rawCode: e.rawCode,
          );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.workdayTitle),
        actions: [
          IconButton(
            tooltip: l.reportsTitle,
            icon: const Icon(LynIcons.notebookPen),
            onPressed: () => context.push('/reports'),
          ),
        ],
      ),
      body: LoadView<_Day>(
        key: _view,
        load: _load,
        emptyWhen: (d) => d.att == null,
        emptyMessage: l.workdayNoProfile,
        builder: (context, d, reload) => LynList(
          children: [
            _shift(context, d.att!),
            if (d.work != null) ..._report(context, d.work!, reload),
          ],
        ),
      ),
    );
  }

  Widget _shift(BuildContext context, J a) {
    final l = context.l;
    final row = a.o('attendance');
    final state = a.str('state');
    final canIn = a.o('can').b('check_in');
    final canOut = a.o('can').b('check_out');
    final hours = row.has('hours') ? row.str('hours') : null;
    final child = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HueText(a.o('employee').str('name'), context.text.bodySmall),
        HueText(switch (state) {
          'checked_in' => l.workdayIn(row.str('time_in')),
          'checked_out' => l.workdayOut(row.str('time_out')),
          _ => l.workdayNotYet,
        }, context.text.headlineSmall),
        if (hours != null || row.s('mode') != null)
          HueText(
            [
              if (row.s('mode') != null) row.str('mode'),
              if (hours != null) l.workdayHours(hours),
            ].join(' · '),
            context.text.bodySmall,
          ),
        const SizedBox(height: Gap.l),
        Builder(
          builder: (context) => _ShiftRail(
            inAt: row.s('time_in'),
            outAt: row.s('time_out'),
            color: DefaultTextStyle.of(context).style.color!,
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canIn)
          SignalBlock(child: child)
        else
          HueHero(hue: canOut ? Hue.aqua : Hue.graphite, child: child),
        const SizedBox(height: Gap.l),
        if (canIn) ...[
          Text(l.workdayMode, style: context.text.titleSmall),
          const SizedBox(height: Gap.s),
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            children: [
              for (final m in a.strings('modes'))
                ChoiceChip(
                  label: Text(m),
                  selected: _mode == m,
                  onSelected: (on) => setState(() => _mode = on ? m : null),
                ),
            ],
          ),
          const SizedBox(height: Gap.s),
        ],
        if ((canIn || canOut) && a.o('location').b('recorded_by_server'))
          SwitchListTile(
            value: _share,
            onChanged: (v) => setState(() => _share = v),
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(LynIcons.mapPin),
            title: Text(l.workdayShareLocation),
          ),
        if (canIn || canOut)
          FilledButton.icon(
            onPressed: _busy ? null : () => _punch(canIn),
            icon: Icon(canIn ? LynIcons.logIn : LynIcons.logOut, size: 18),
            label: Text(canIn ? l.workdayCheckIn : l.workdayCheckOut),
          ),
      ],
    );
  }

  List<Widget> _report(
    BuildContext context,
    J w,
    Future<void> Function() reload,
  ) {
    final l = context.l;
    final k = w.o('compliance');
    final entries = w.l('entries');
    final needed = k.b('report_required') && !k.b('report_submitted');
    final deadline = k.at('deadline_at');
    Future<void> write() async {
      await context.push('/m/updates/new');
      await reload();
    }

    return [
      SectionHead(
        l.workdayReport,
        action: l.workdayReportWrite,
        onAction: entries.isEmpty ? null : write,
      ),
      if (needed || k.b('report_submitted'))
        Padding(
          padding: const EdgeInsets.only(bottom: Gap.m),
          child: Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            children: [
              StatusPill(
                needed ? l.workdayReportNeeded : l.workdayReportSent,
                tone: needed ? Tone.warn : Tone.ok,
              ),
              if (needed && deadline != null)
                StatusPill(
                  k.b('past_deadline')
                      ? l.workdayPast
                      : l.workdayDeadline(context.clock(deadline)),
                  tone: k.b('past_deadline') ? Tone.bad : Tone.neutral,
                ),
            ],
          ),
        ),
      if (entries.isEmpty)
        EmptyView(
          message: l.workdayReportEmpty,
          action: l.workdayReportWrite,
          onAction: write,
        )
      else
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.m),
            child: ReportSheet(e),
          ),
    ];
  }
}

/// خط الوردية: محطة الحضور ومحطة الانصراف وما بينهما.
class _ShiftRail extends StatelessWidget {
  const _ShiftRail({this.inAt, this.outAt, required this.color});

  final String? inAt, outAt;
  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget dot(bool on) => Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: on ? color : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 3),
      ),
    );
    String hm(String? t) => t == null ? '—' : t.substring(0, 5);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: [
          HueText(hm(inAt), context.text.titleMedium),
          const SizedBox(width: Gap.s),
          dot(inAt != null),
          Expanded(
            child: Container(
              height: outAt != null ? 4 : 2,
              color: inAt == null ? color.withValues(alpha: .35) : color,
            ),
          ),
          dot(outAt != null),
          const SizedBox(width: Gap.s),
          HueText(hm(outAt), context.text.titleMedium),
        ],
      ),
    );
  }
}

/// تقرير يوم: ما أُنجز نثراً، والعوائق والتالي بعنوانيهما، والمراجعة خاتمته.
class ReportSheet extends StatelessWidget {
  const ReportSheet(this.e, {super.key, this.author, this.actions = const []});

  final J e;
  final Widget? author;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final review = e.str('review_status');
    final stamp = switch (review) {
      'accepted' => (l.reportsAcceptedState, Tone.ok),
      'needs_revision' => (l.reportsReviseState, Tone.warn),
      _ => (l.reportsPendingState, Tone.neutral),
    };
    Widget part(String title, String text) => Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.labelSmall),
          Text(text, style: context.text.bodyMedium),
        ],
      ),
    );
    return Paper(
      hue: Hue.aqua,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (author != null) ...[author!, const SizedBox(height: Gap.m)],
          Text(e.str('done'), style: context.text.bodyLarge),
          if (e.s('problems') != null)
            part(l.reportsProblems, e.str('problems')),
          if (e.s('next') != null) part(l.reportsNext, e.str('next')),
          const SizedBox(height: Gap.m),
          if (e.has('progress')) ...[
            Meter(e.n('progress') / 100),
            const SizedBox(height: Gap.s),
          ],
          Wrap(
            spacing: Gap.s,
            runSpacing: Gap.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(stamp.$1, tone: stamp.$2),
              if (e.has('hours'))
                LinkChip(l.workdayHours(e.str('hours')), icon: LynIcons.clock),
              if (e.has('progress')) LinkChip('${e.i('progress')}%'),
              for (final (k, name, module) in [
                ('project', 'name', 'projects'),
                ('task', 'title', 'tasks'),
              ])
                if (e.o(k).s(name) != null)
                  LinkChip(
                    e.o(k).str(name),
                    icon: module == 'tasks'
                        ? LynIcons.listChecks
                        : LynIcons.briefcase,
                    onTap: () => context.push('/r/$module/${e.o(k).str('id')}'),
                  ),
            ],
          ),
          if (e.s('review_feedback') != null)
            Padding(
              padding: const EdgeInsets.only(top: Gap.m),
              child: NoticeBar(
                e.str('review_feedback'),
                tone: Tone.warn,
                icon: LynIcons.messageSquareText,
              ),
            ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: Gap.m),
            Row(
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: Gap.s),
                  Expanded(child: actions[i]),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
