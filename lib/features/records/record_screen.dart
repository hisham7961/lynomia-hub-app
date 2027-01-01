/// شاشة السجل (§21) — رأس بلون عائلته يقول ما هو وأين وصل، ثم متنه بتركيب
/// بياناته: محطاته، أرقامه، مدته، روابطه، نصوصه. التبويبات على قدرات الخلفية
/// الفعلية: حقول، إجراءات، تعليقات، مرفقات.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/writing.dart';
import '../../core/ui/step_up_flow.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../comments/comments_panel.dart';
import '../files/attachments_panel.dart';
import '../modules/faces.dart';
import '../modules/faces.g.dart';
import '../modules/module_repository.dart';
import '../modules/module_schema.dart';
import '../modules/record_view.dart';
import '../law/law_panels.dart';
import '../ops/company_parts.dart' show ActsOnce;
import '../ops/compliance_screens.dart' show JudgedPanel;
import '../ops/workforce_screens.dart';
import 'field_display.dart';
import 'record_extras.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({
    super.key,
    required this.module,
    required this.id,
    this.tab,
  });

  final String module, id;

  /// تبويب البدء من رابط (`comments`).
  final String? tab;

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

/// السجل وما يُعرض معه: يُقرأ كله معاً ويُعرض معاً.
typedef _Page = ({
  ModuleSchema schema,
  RecordData record,
  ActionsEnvelope? actions,
  LawRead law,
});

class _RecordScreenState extends State<RecordScreen> with ActsOnce {
  final _view = GlobalKey<LoadViewState<_Page>>();
  _Page? _page;
  bool _deleted = false;

  Future<_Page> _load() async {
    final c = context.hub, missing = context.l.recordNotFound;
    final snapshot = await c.modules.schema();
    final record = await c.modules.show(widget.module, widget.id);
    final schema = snapshot.modules[widget.module];
    if (schema == null) {
      throw ApiException(
        code: ApiErrorCode.resourceNotFound,
        httpStatus: 404,
        message: missing,
      );
    }
    Future<ActionsEnvelope?> actions() async {
      try {
        return await c.modules.actions(widget.module, widget.id);
      } on ApiException {
        // لا إجراءات (صلاحية/حالة) — تبويب الإجراءات يغيب بصدق.
        return null;
      }
    }

    final law = readLaw(c.law, widget.module, widget.id); // معاً
    final acts = await actions();
    return (schema: schema, record: record, actions: acts, law: await law);
  }

  /// بعد كل فعل: ما حُذف تُغلق صفحته، وغيره يُقرأ من جديد.
  @override
  Future<void> reread() async =>
      _deleted ? closePage(context, true) : await shown(_view.currentState);

  /// يُرسل ويُقال ما جرى، ثم يُقرأ السجل ولو رُدّ: قد يكون تغيّر أو سُحب.
  Future<void> _guarded(Future<void> Function() op, String done) =>
      once(() async {
        acted = true;
        try {
          // التصعيد يعالج STEP_UP_REQUIRED ويعيد مرة (§41).
          await runWithStepUp(context, op);
          if (mounted) lynToast(context, done);
        } on ApiException catch (e) {
          if (!mounted) return false;
          if (e.code == ApiErrorCode.approvalRequired) {
            _showApprovalQueued(e);
          } else {
            lynToast(context, describeError(context, e), error: true);
          }
          return e.code != ApiErrorCode.stepUpRequired;
        } on NetworkException catch (e) {
          if (mounted) {
            lynToast(context, describeError(context, e), error: true);
          }
          return false;
        }
        return true;
      });

  void _showApprovalQueued(ApiException e) {
    final l = context.l;
    final target = e.approvalTarget;
    final router = GoRouter.of(context); // الشريط يبقى بعد صفحته
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.approvalQueued),
        action: target == null
            ? null
            : SnackBarAction(
                label: l.actionOpen,
                onPressed: () => router.push('/approvals/${target['id']}'),
              ),
      ),
    );
  }

  Future<void> _runAction(ActionSpec spec) async {
    final l = context.l;
    // نسخة تُستعاد تُختار من السجل نفسه لا برقم يُكتب.
    if (spec.needs.contains('version')) return _versions(spec);
    // تمييز الإجراء (§56): هدام ⇒ تأكيد؛ محمي ⇒ إعلام بالتصفيف.
    if ((spec.destructive || spec.requiresApproval) &&
        !await lynConfirm(
          context,
          title: spec.label,
          body: spec.requiresApproval
              ? l.actionNeedsApproval
              : l.actionDestructiveConfirm,
          action: l.actionConfirm,
          cancel: l.actionCancel,
        )) {
      return;
    }
    if (!mounted) return;
    HapticFeedback.lightImpact();
    await _guarded(
      () => context.hub.modules.runAction(widget.module, widget.id, spec),
      l.actionDone,
    );
  }

  /// سجل النسخ؛ والاستعادة تُعرض وتُرسل حين يتيحها الخادم لهذا السجل وحده.
  Future<void> _versions([ActionSpec? restore]) async {
    final version = await showVersions(
      context,
      widget.module,
      widget.id,
      restorable: restore != null,
    );
    if (version == null || restore == null || !mounted) return;
    J? back;
    await _guarded(
      () async => back = J(
        await context.hub.modules.runAction(
          widget.module,
          widget.id,
          restore,
          input: {'version': version},
        ),
      ),
      context.l.actionDone,
    );
    // ما لم يعد إلى ما كان عليه يُقال بأسبابه، فلا يُظن أن النسخة عادت كلها.
    final kept = back?.l('kept') ?? const <J>[];
    if (kept.isEmpty || !mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(ctx.l.recordKept, style: ctx.text.titleLarge),
              const SizedBox(height: Gap.xs),
              Text(
                (back?.b('changed') ?? true)
                    ? ctx.l.recordKeptHint
                    : ctx.l.recordKeptAll,
                style: ctx.text.bodyMedium,
              ),
              for (final k in kept)
                LynRow(
                  title: k.str('label'),
                  subtitle: k.str('why'),
                  subtitleLines: 5,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete() async {
    final l = context.l;
    if (!await lynConfirm(
          context,
          title: l.actionDelete,
          body: l.recordDeleteConfirm,
          action: l.actionDelete,
          cancel: l.actionCancel,
          danger: true,
        ) ||
        !mounted) {
      return;
    }
    final version = _page?.record.version;
    await _guarded(() async {
      await context.hub.modules.destroy(
        widget.module,
        widget.id,
        ifMatchVersion: version,
      );
      _deleted = true;
    }, l.recordDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final page = _page, schema = page?.schema;
    return Scaffold(
      appBar: AppBar(
        title: schema == null ? null : BarTitle(schema.label),
        actions: [
          if (page != null && schema != null) ...[
            if (schema.can.e)
              IconButton(
                tooltip: l.actionEdit,
                icon: const Icon(LynIcons.pencil),
                onPressed: () => visit('/r/${widget.module}/${widget.id}/edit'),
              ),
            PopupMenuButton<VoidCallback>(
              tooltip: l.recordMore,
              icon: const Icon(LynIcons.ellipsisVertical),
              onSelected: (run) => run(),
              itemBuilder: (_) => [
                // إدارة أعضاء العميل (§15) — لمن يملك تعديله؛ والخادم يعيد
                // الفحص (clients:e + hub_scope) في كل نقطة.
                if (widget.module == 'clients' && schema.can.e)
                  _menu(
                    LynIcons.users,
                    l.membersTitle,
                    () => context.push(
                      Uri(
                        path: '/clients/${widget.id}/members',
                        queryParameters: {
                          'name': RecordView(
                            widget.module,
                            schema,
                            page.record,
                          ).title,
                        },
                      ).toString(),
                    ),
                  ),
                _menu(
                  LynIcons.history,
                  l.recordHistory,
                  () => _versions(
                    page.actions?.actions
                        .where((a) => a.needs.contains('version'))
                        .firstOrNull,
                  ),
                ),
                if (schema.reads)
                  _menu(
                    LynIcons.eye,
                    l.readsTitle,
                    () => showReads(context, widget.module, widget.id),
                  ),
                if (schema.can.d)
                  _menu(LynIcons.trash2, l.actionDelete, _delete),
              ],
            ),
          ],
        ],
      ),
      body: LoadView<_Page>(
        key: _view,
        load: _load,
        onShown: (p) => setState(() => _page = p),
        builder: (context, page, _) => _body(context, page),
      ),
    );
  }

  Widget _body(BuildContext context, _Page page) {
    final l = context.l;
    final v = RecordView(widget.module, page.schema, page.record);
    final hasActions =
        (page.actions?.actions.isNotEmpty ?? false) || hasExtras(v);
    final tabs = [
      l.recordFields,
      if (hasActions) l.recordActions,
      l.recordComments,
      l.recordAttachments,
    ];
    return DefaultTabController(
      length: tabs.length,
      initialIndex: widget.tab == 'comments' ? tabs.length - 2 : 0,
      child: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.l, Gap.xs, Gap.l, 0),
                  child: _Hero(v, trashed: page.actions?.trashed ?? false),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.center,
              tabs: [for (final t in tabs) Tab(text: t)],
            ),
          ),
        ],
        body: TabBarView(
          children: [
            _FieldsTab(v, law: page.law, locked: busy, onChanged: changed),
            if (hasActions)
              _ActionsTab(
                v: v,
                envelope: page.actions,
                onRun: busy ? null : _runAction,
                onChanged: changed,
              ),
            CommentsPanel(module: widget.module, recordId: widget.id),
            AttachmentsPanel(
              module: widget.module,
              recordId: widget.id,
              schema: page.schema,
              record: page.record,
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<VoidCallback> _menu(IconData i, String t, VoidCallback run) =>
      PopupMenuItem(
        value: run,
        child: Row(
          children: [
            Icon(i, size: 18),
            const SizedBox(width: Gap.m),
            Text(t),
          ],
        ),
      );
}

/// رأس السجل: ما هو، بحاله، وأهم رقم فيه — وصاحب الملف الشخصي بصورته.
class _Hero extends StatelessWidget {
  const _Hero(this.v, {required this.trashed});

  final RecordView v;
  final bool trashed;

  @override
  Widget build(BuildContext context) {
    final person = v.face == Face.people;
    final sub = [
      ?v.text(context, person ? 'sub' : 'kind'),
      ?v.text(context, person ? 'grp' : 'no'),
      if (trashed) context.l.recordDeleted,
    ].join(' · ');
    final amount = v.money('amt');
    return HueHero(
      hue: v.hue,
      child: Row(
        children: [
          if (person) ...[
            LynAvatar(v.title, size: 76),
            const SizedBox(width: Gap.l),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sub.isNotEmpty) HueText(sub, context.text.bodySmall),
                HueText(
                  isolateDays(v.title),
                  context.text.headlineSmall,
                  lines: 4,
                ),
                if (amount != null) ...[
                  const SizedBox(height: Gap.s),
                  HueText(amount, context.text.headlineMedium),
                ],
                if (v.status != null) ...[
                  const SizedBox(height: Gap.m),
                  _OnBlockPill(v.status!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnBlockPill extends StatelessWidget {
  const _OnBlockPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: context.lyn.card,
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lamp(on: true, hue: statusHue(label), size: 9),
          const SizedBox(width: Gap.s),
          Flexible(
            child: Text(
              label,
              style: context.text.labelLarge!.copyWith(color: context.lyn.ink),
            ),
          ),
        ],
      ),
    ),
  );
}

class _FieldsTab extends StatefulWidget {
  const _FieldsTab(
    this.v, {
    required this.law,
    required this.locked,
    required this.onChanged,
  });

  final RecordView v;
  final LawRead law;
  final bool locked;
  final Future<void> Function({bool acted}) onChanged;

  @override
  State<_FieldsTab> createState() => _FieldsTabState();
}

class _FieldsTabState extends State<_FieldsTab>
    with AutomaticKeepAliveClientMixin {
  bool _empty = false;

  @override
  bool get wantKeepAlive => true;

  static bool _blank(Object? v) =>
      v == null || v == '' || v is List && v.isEmpty;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l;
    final v = widget.v;
    final s = v.schema!;
    final filled = [
      for (final f in s.fields)
        if (!_blank(v.rec[f.key])) f,
    ];
    final empty = [
      for (final f in s.fields)
        if (_blank(v.rec[f.key]) && !(v.digital && f.key == 'assigneeId')) f,
    ];
    List<FieldSpec> of(String t) => [
      for (final f in filled)
        if (f.type == t) f,
    ];

    final stage = v.stage;
    final stages = stage?.options ?? const <String>[];
    // حال الشيء (متاح/صيانة، على رأس العمل) ليست مساراً يُسار فيه.
    const states = {
      Face.people,
      Face.rack,
      Face.shelf,
      Face.key,
      Face.tag,
      Face.sim,
      Face.bank,
      Face.dial,
      Face.price,
    };
    final at = states.contains(v.face) ? -1 : stages.indexOf(v.status ?? '');
    // المبلغ في رأس السجل — لا يُعاد هنا.
    final amount = v.money('amt') == null ? null : v.field('amt')?.key;
    final nums = [
      for (final f in of('num'))
        if (f.key != amount) f,
    ];
    final from = v.date('from'), to = v.date('to');
    final bools = of('bool'), refs = of('ref'), prose = of('ta');
    // ما رُسم بهيئته لا يتكرر في قائمة البيانات.
    final drawn = {
      ?amount,
      ...[...nums, ...bools, ...refs, ...prose].map((f) => f.key),
      ?stage?.key, // حاله في الرأس
      if (from != null && to != null) ...[
        v.field('from')!.key,
        v.field('to')!.key,
      ],
    };
    final rest = [
      for (final f in filled)
        if (!drawn.contains(f.key) && v.rec[f.key].toString() != v.title) f,
    ];

    final first = <Widget>[
      if (v.digital || v.unassigned)
        DigitalWorkPanel(
          v.rec.id,
          onChanged: widget.onChanged,
          free: v.unassigned,
        ),
      if (VoicesPanel.modules.contains(v.module))
        VoicesPanel(v.module, v.rec.id, of: v.rec),
      if (JudgedPanel.modules.contains(v.module))
        JudgedPanel(v.module, v.rec.id),
      if (LawPanel.modules.contains(v.module))
        LawPanel(
          v.module,
          v.rec.id,
          read: widget.law,
          locked: widget.locked,
          onChanged: widget.onChanged,
        ),
      if (at >= 0 && stages.length > 1) ...[
        SectionHead(l.recordStage),
        Panel(
          child: Stations(stages, current: at, hue: v.hue),
        ),
      ],
      if (from != null && to != null) ...[
        const SizedBox(height: Gap.m),
        Panel(child: spanLine(context, v, from, to)),
      ],
      if (nums.isNotEmpty) ...[
        const SizedBox(height: Gap.m),
        Panel(
          child: Facts([
            for (final f in nums)
              Fact(
                groupNum(v.rec[f.key].toString(), trim: true),
                f.label,
                big: true,
              ),
          ]),
        ),
      ],
      for (final f in prose) ...[
        SectionHead(f.label),
        SelectableText(
          v.rec[f.key].toString(),
          style: context.text.bodyLarge!.copyWith(height: 1.8),
        ),
      ],
    ];
    final second = <Widget>[
      if (refs.isNotEmpty) ...[
        SectionHead(l.recordLinks),
        for (final f in refs) _line(context, f),
      ],
      if (rest.isNotEmpty || bools.isNotEmpty) ...[
        SectionHead(l.recordAbout),
        Panel(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.l,
            vertical: Gap.s,
          ),
          child: Column(
            children: [
              for (final f in rest) _line(context, f),
              for (final f in bools) _line(context, f),
            ],
          ),
        ),
      ],
      if (empty.isNotEmpty) ...[
        const SizedBox(height: Gap.m),
        TextButton.icon(
          onPressed: () => setState(() => _empty = !_empty),
          icon: Icon(_empty ? LynIcons.minus : LynIcons.plus, size: 16),
          label: Text(l.recordEmptyFields(empty.length)),
        ),
        if (_empty)
          Text(
            [for (final f in empty) f.label].join(' · '),
            textAlign: TextAlign.center,
            style: context.text.bodySmall,
          ),
      ],
    ];
    return TwoPane(first: first, second: second);
  }

  Widget _line(BuildContext context, FieldSpec f) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 116,
          child: Text(f.label, style: context.text.bodySmall),
        ),
        const SizedBox(width: Gap.m),
        Expanded(
          child: DefaultTextStyle.merge(
            style: context.text.bodyMedium!.copyWith(
              color: context.lyn.ink,
              fontWeight: FontWeight.w500,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FieldValueView(
                field: f,
                value: widget.v.rec[f.key],
                record: widget.v.rec,
              ),
            ),
          ),
        ),
        if (f.readonly)
          Tooltip(
            message: context.l.fieldReadOnly,
            child: Icon(LynIcons.lock, size: 14, color: context.lyn.ink3),
          ),
      ],
    ),
  );
}

/// الإجراءات: أفعال الأعمال أولاً، ثم انتقالات المرحلة محطاتٍ تُختار.
class _ActionsTab extends StatelessWidget {
  const _ActionsTab({
    required this.v,
    required this.envelope,
    required this.onRun,
    required this.onChanged,
  });

  final RecordView v;
  final ActionsEnvelope? envelope;

  /// فعل واحد في كل مرة: يغيب حتى يعود رده ويُقرأ السجل بعده.
  final Future<void> Function(ActionSpec)? onRun;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final all = envelope?.actions ?? const <ActionSpec>[];
    final moves = [
      for (final a in all)
        if (a.to != null) a,
    ];
    final others = [
      for (final a in all)
        if (a.to == null) a,
    ];
    return LynList(
      children: [
        RecordExtras(v: v, onChanged: onChanged),
        if (moves.isNotEmpty) ...[
          SectionHead(l.recordNext),
          if (v.status != null)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.s),
              child: Row(
                children: [
                  const Icon(LynIcons.circleDot, size: 20),
                  const SizedBox(width: Gap.m),
                  Text(v.status!, style: context.text.titleMedium),
                ],
              ),
            ),
          for (final a in moves)
            Semantics(
              button: true,
              label: a.label,
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(Radii.m),
                onTap: onRun == null ? null : () => onRun!(a),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    children: [
                      Icon(
                        LynIcons.circle,
                        size: 20,
                        color: context.lyn.hue(statusHue(a.to!)).mark,
                      ),
                      const SizedBox(width: Gap.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.to!, style: context.text.titleSmall),
                            if (a.requiresApproval)
                              Text(
                                l.actionNeedsApproval,
                                style: context.text.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        LynIcons.arrowRight,
                        size: 18,
                        color: context.lyn.ink3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
        if (others.isNotEmpty) ...[
          const SizedBox(height: Gap.l),
          for (final a in others)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.s),
              child: OutlinedButton.icon(
                onPressed: onRun == null ? null : () => onRun!(a),
                icon: Icon(switch (a.action) {
                  'restore' => LynIcons.archiveRestore,
                  'restore-version' => LynIcons.history,
                  'ack' => LynIcons.packageCheck,
                  _ => LynIcons.gitBranch,
                }, size: 18),
                label: Text(a.label),
              ),
            ),
        ],
      ],
    );
  }
}

/// سجل النسخ — يعيد رقم النسخة المختارة للاستعادة، أو `null`.
Future<int?> showVersions(
  BuildContext context,
  String module,
  String id, {
  required bool restorable,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  builder: (ctx) => SizedBox(
    height: MediaQuery.sizeOf(ctx).height * .75,
    child: LoadView<J>(
      load: () => context.hub.extras.versions(module, id),
      emptyWhen: (d) => d.l('versions').isEmpty,
      builder: (ctx, d, _) => LynList(
        children: [
          Text(ctx.l.recordHistory, style: ctx.text.titleLarge),
          const SizedBox(height: Gap.m),
          for (final x in d.l('versions'))
            LynRow(
              leading: LynAvatar(x.o('by').str('name'), size: 36),
              title: ctx.l.recordVersion(x.i('version')),
              subtitle: [
                if (x.strings('changed').isNotEmpty)
                  ctx.l.recordChanged(x.strings('changed').join('، ')),
                ctx.ago(x.at('at')),
              ].join(' · '),
              trailing: x.b('current')
                  ? StatusPill(ctx.l.recordVersionCurrent, tone: Tone.ok)
                  : restorable && x.b('restorable')
                  ? IconButton(
                      tooltip: ctx.l.recordRestoreVersion,
                      icon: const Icon(LynIcons.archiveRestore, size: 18),
                      onPressed: () async {
                        if (await lynConfirm(
                              ctx,
                              title: ctx.l.recordRestoreVersion,
                              body: ctx.l.recordRestoreBody,
                              action: ctx.l.recordRestoreVersion,
                              cancel: ctx.l.actionCancel,
                            ) &&
                            ctx.mounted) {
                          Navigator.pop(ctx, x.i('version'));
                        }
                      },
                    )
                  : null,
            ),
        ],
      ),
    ),
  ),
);

/// من قرأ السجل: كل قارئ في ساعته وبابه وما عُرض له. ومتى بدأ التسجيل وما لا
/// يشمله، فلا يُظن خلو القائمة أن أحداً لم يره.
Future<void> showReads(
  BuildContext context,
  String module,
  String id,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (ctx) => SizedBox(
    height: MediaQuery.sizeOf(ctx).height * .75,
    child: LoadView<J>(
      load: () => context.hub.extras.reads(module, id),
      builder: (ctx, d, _) {
        final l = ctx.l;
        final all = d.l('reads');
        String day(String key) => ctx.date(d.at(key)!.toLocal());
        String names(J x, String key) =>
            [for (final e in x.l(key)) e.str('label')].join(l.listJoin);
        return LynList(
          children: [
            Text(l.readsTitle, style: ctx.text.titleLarge),
            const SizedBox(height: Gap.xs),
            Text(
              [
                if (d.at('since') != null) l.readsSince(day('since')),
                if (!d.b('tracked'))
                  d.at('until') != null
                      ? l.readsStopped(day('until'))
                      : l.readsOff,
                if (d.has('keep_days')) l.readsKeep(d.i('keep_days')),
              ].join(' '),
              style: ctx.text.bodySmall,
            ),
            const SizedBox(height: Gap.m),
            if (all.isEmpty)
              Text(l.readsNone, style: ctx.text.bodyMedium)
            else
              for (final x in all)
                LynRow(
                  leading: LynAvatar(x.o('by').str('name'), size: 36),
                  title: x.o('by').s('name') ?? l.readsGone,
                  subtitle: [
                    if (x.at('at') case final at?)
                      '${ctx.date(at.toLocal())} ${ctx.clock(at.toLocal())}',
                    if (x.l('doors').isNotEmpty) names(x, 'doors'),
                    if (x.l('fields').isNotEmpty)
                      l.readsSaw(names(x, 'fields')),
                  ].join('\n'),
                  subtitleLines: 60,
                ),
            if (d.b('more')) Text(l.readsMore, style: ctx.text.bodySmall),
            if (d.s('not_recorded') case final not?) ...[
              const SizedBox(height: Gap.m),
              Text(not, style: ctx.text.bodySmall),
            ],
          ],
        );
      },
    ),
  ),
);
