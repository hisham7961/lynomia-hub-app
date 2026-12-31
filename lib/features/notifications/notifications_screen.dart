/// مركز الإشعارات (§51) — بالأولوية لا بالوصول: ما ينتظر فعلاً منك، ثم ما
/// استجد، ثم ما سبق. كل إشعار ينفتح مكانه بتفاصيله وأفعاله، والملاحة بالوجهة
/// القانونية `{module,id}`.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/step_up_flow.dart';
import '../../core/ui/context_x.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../profile/prefs_repository.dart';
import '../ops/company_parts.dart' show ltr;
import 'notification_repository.dart';

(IconData, Hue) _look(String kind) => switch (kind.split(':').first) {
  'approval' ||
  'approvals' ||
  'approval_due' ||
  'approval_turn' ||
  'quote_approval' ||
  'sign' => (LynIcons.stamp, Hue.violet),
  'ack' || 'custody' => (LynIcons.packageCheck, Hue.amber),
  'assign' || 'task' => (LynIcons.listChecks, Hue.aqua),
  'dm' ||
  'reply' ||
  'mention' ||
  'followup' ||
  'followup_team' => (LynIcons.messageCircle, Hue.orchid),
  'react' => (LynIcons.messageCircle, Hue.graphite),
  'ticket' => (LynIcons.lifeBuoy, Hue.sky),
  'leave' => (LynIcons.calendarDays, Hue.orchid),
  'flow' => (LynIcons.workflow, Hue.teal),
  'report' || 'digest' || 'exec_brief' => (LynIcons.chartColumn, Hue.azure),
  'alert' ||
  'rule' ||
  'sla' ||
  'incident' => (LynIcons.triangleAlert, Hue.amber),
  'error' || 'security' || 'sec' => (LynIcons.triangleAlert, Hue.coral),
  _ => (LynIcons.bell, Hue.graphite),
};

/// أنواع تعني أن أحداً ينتظر فعلاً — لا مجرد خبر.
const _asks = {
  'approval',
  'approvals',
  'approval_due',
  'approval_turn',
  'quote_approval',
  'sign',
  'ack',
  'custody',
  'assign',
  'task',
  'mention',
  'followup',
  'ticket',
};

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _scroll = ScrollController();
  final List<HubNotificationItem> _items = [];
  String? _cursor, _open;
  bool _hasMore = false;
  bool _unreadOnly = false;
  int _unread = 0;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  ServerPrefs? _prefs;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeMore);
    _load();
    _loadPrefs();
  }

  @override
  void dispose() {
    _prefsShown.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    try {
      final p = await context.hub.serverPrefs.fetch();
      _setPrefs(() => _prefs = p);
    } on ApiException {
      // الكتم إضافة — غيابه لا يحجب القائمة.
    } on NetworkException {
      // كذلك.
    }
  }

  Future<void> _load({bool reset = true}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
        _cursor = null;
      });
    }
    try {
      final page = await context.hub.notifications.list(
        cursor: reset ? null : _cursor,
        unreadOnly: _unreadOnly,
      );
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(page.items);
        _unread = page.unread;
        if (reset && !_unreadOnly) {
          context.hub.account.setUnread(page.unread);
        }
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
        _loading = false;
        _loadingMore = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _maybeMore() {
    if (!_hasMore || _loadingMore || _loading) return;
    if (_scroll.position.extentAfter > 400) return;
    setState(() => _loadingMore = true);
    _load(reset: false);
  }

  /// يختم القراءة (§51)، ومع [go] يفتح الوجهة التي أعادها الخادم.
  Future<void> _read(HubNotificationItem n, {bool go = false}) async {
    final c = context.hub;
    var opened = const NotificationOpenResult();
    if (!await lynRun(context, () async {
          opened = await c.notifications.open(n.id, alreadyRead: n.read);
        }) ||
        !mounted) {
      return;
    }
    setState(() {
      final i = _items.indexWhere((x) => x.id == n.id);
      if (i >= 0 && !_items[i].read) {
        _items[i] = n.seen();
        _unread = opened.unread ?? (_unread > 0 ? _unread - 1 : 0);
        c.account.setUnread(_unread);
      }
    });
    if (!go) return;
    final path = opened.path ?? n.home;
    path == null
        ? lynToast(
            context,
            n.onWeb ? context.l.notifOnWeb : context.l.notificationNoTarget,
          )
        : await context.push(path);
  }

  /// «أتابعه»: يبقى الإشعار مكانه، ويقول من يتابعه.
  Future<void> _follow(HubNotificationItem n) async {
    final c = context.hub;
    ({J? alert, int? unread})? r;
    final done = await lynRun(
      context,
      () async => r = await c.notifications.acknowledge(n.id),
    );
    if (!mounted) return;
    // رد لغيرنا أو زال سببه: ما على الشاشة قديم.
    if (!done) return _load();
    setState(() {
      final i = _items.indexWhere((x) => x.id == n.id);
      if (i >= 0) _items[i] = n.seen(alert: r?.alert);
      if (r?.unread case final left?) {
        _unread = left;
        c.account.setUnread(left);
      }
    });
  }

  Future<void> _markAll() async {
    if (!await lynRun(context, () => context.hub.notifications.markAllRead()) ||
        !mounted) {
      return;
    }
    await _load();
  }

  /// يتقدم مع كل تغير في التفضيلات: ورقتها تُبنى منها ولو فُتحت أثناء حفظ.
  final _prefsShown = ValueNotifier(0);

  /// رفض الحفظ يُقال في الورقة، فما تحتها لا يُرى.
  String? _prefsError;
  bool _prefsOpen = false;
  Future<void> _saving = Future.value();

  /// ما لم يعد رده بعد من الحفظ.
  int _unsaved = 0;

  void _setPrefs(VoidCallback change) {
    if (!mounted) return change();
    setState(change);
    _prefsShown.value++;
  }

  /// حفظ بعد حفظ: اللمسة الثانية تنتظر الأولى وتُبنى على ما حُفظ. ورفض الأولى
  /// يبقى مقولاً وإن قُبلت الثانية.
  Future<void> _save(
    Future<ServerPrefs> Function(PrefsRepository repo, ServerPrefs now) op,
  ) {
    if (_unsaved++ == 0) _setPrefs(() => _prefsError = null);
    final repo = context.hub.serverPrefs;
    final session = context.hub.session, epoch = session.epoch;
    final run = _saving
        // من خرج من حسابه لا يُكتب ما لمسه في حساب من دخل بعده.
        .then((_) async => session.epoch == epoch ? _saveNow(repo, op) : null)
        .whenComplete(() => _unsaved--);
    // عطل في حفظ لا يوقف ما بعده.
    _saving = run.catchError((Object _) {});
    return run;
  }

  /// ومن خرج من الشاشة بعد لمسته يُحفظ ما لمسه.
  Future<void> _saveNow(
    PrefsRepository repo,
    Future<ServerPrefs> Function(PrefsRepository repo, ServerPrefs now) op,
  ) async {
    try {
      final now = _prefs!;
      final saved = mounted
          ? await runWithStepUp(context, () => op(repo, now))
          : await op(repo, now);
      _setPrefs(() => _prefs = saved);
      if (mounted) await _loadPrefs();
    } on Object catch (e) {
      if (e is! ApiException && e is! NetworkException) rethrow;
      if (!mounted) return;
      final why = describeError(context, e);
      if (!_prefsOpen) return lynToast(context, why, error: true);
      _setPrefs(() => _prefsError = why);
    }
  }

  Future<void> _setMute(MuteableKind k, bool muted) => _save((repo, p) async {
    final mute = [
      for (final m in p.muted)
        if (m != k.key) m,
      if (muted) k.key,
    ];
    await repo.setMute(mute);
    return p.saved(mute: mute);
  });

  void _showPrefs() {
    _prefsOpen = true;
    _prefsSheet().whenComplete(() {
      _prefsOpen = false;
      _prefsError = null;
    });
  }

  Future<void> _prefsSheet() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => ListenableBuilder(
      listenable: _prefsShown,
      builder: (ctx, _) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(ctx.l.notifPrefs, style: ctx.text.titleLarge),
                    const SizedBox(height: Gap.xs),
                    Text(ctx.l.notifPrefsHint, style: ctx.text.bodySmall),
                    const SizedBox(height: Gap.m),
                    for (final k in _prefs!.muteable)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: IconTile(
                          icon: _look(k.key).$1,
                          hue: _look(k.key).$2,
                        ),
                        title: Text(k.label),
                        value: !k.muted,
                        onChanged: (on) => _setMute(k, !on),
                      ),
                    if (_prefs!.channels.isNotEmpty && _prefs!.types.isNotEmpty)
                      ..._channels(ctx),
                  ],
                ),
              ),
            ),
            if (_prefsError case final why?)
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
                child: NoticeBar(why, tone: Tone.bad),
              ),
          ],
        ),
      ),
    ),
  );

  /// أين يصل كل نوع غير الجرس. وما لا يُطفأ يُقال، وقناة لا تعمل بسببها.
  List<Widget> _channels(BuildContext ctx) {
    final l = ctx.l;
    final p = _prefs!;
    final quiet = p.quiet;
    String hour(int h) => ltr('${h.toString().padLeft(2, '0')}:00');
    return [
      const SizedBox(height: Gap.l),
      Text(l.notifChannels, style: ctx.text.titleLarge),
      const SizedBox(height: Gap.xs),
      Text(l.notifChannelsHint, style: ctx.text.bodySmall),
      for (final c in p.channels)
        if (c.s('closed') case final why?)
          Padding(
            padding: const EdgeInsets.only(top: Gap.xs),
            child: Text(
              '${c.str('label')}: $why',
              style: ctx.text.bodySmall!.copyWith(color: ctx.lyn.fg(Tone.warn)),
            ),
          ),
      for (final t in p.types) ...[
        const SizedBox(height: Gap.m),
        Text(t.str('label'), style: ctx.text.titleSmall),
        const SizedBox(height: Gap.xs),
        Wrap(
          spacing: Gap.s,
          runSpacing: Gap.xs,
          children: [
            for (final c in p.channels)
              FilterChip(
                label: Text(c.str('label')),
                selected: t.strings('on').contains(c.str('key')),
                backgroundColor: ctx.lyn.up,
                // المغلقة لا يحفظ الخادم اختيارها، إلا الدفع: يُختار قبل جهازه.
                onSelected:
                    t.strings('locked').contains(c.str('key')) ||
                        c.has('closed') && c.str('key') != 'push'
                    ? null
                    : (on) => _setChannel(t.str('key'), c.str('key'), on),
              ),
          ],
        ),
        if (t.strings('locked').isNotEmpty)
          Text(
            l.notifLocked(
              [
                for (final c in p.channels)
                  if (t.strings('locked').contains(c.str('key')))
                    c.str('label'),
              ].join(l.listJoin),
            ),
            style: ctx.text.bodySmall,
          ),
      ],
      if (quiet != null && quiet.b('on')) ...[
        const SizedBox(height: Gap.l),
        Text(
          l.notifQuiet(hour(quiet.i('from')), hour(quiet.i('to'))),
          style: ctx.text.bodySmall,
        ),
      ],
    ];
  }

  /// قنوات هذا النوع وحده، والكتم لا يُمس.
  Future<void> _setChannel(String type, String channel, bool on) =>
      _save((repo, p) async {
        final now = {
          for (final t in p.types)
            if (t.str('key') == type) ...t.strings('on'),
        };
        on ? now.add(channel) : now.remove(channel);
        await repo.setChannels(type, [...now]);
        return p.saved(type: type, on: [...now]);
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: BarTitle(l.notificationsTitle),
        actions: [
          IconButton(
            tooltip: l.notificationsMarkAllRead,
            icon: const Icon(LynIcons.checkCheck),
            onPressed: _unread == 0 ? null : _markAll,
          ),
          if ((_prefs?.muteable.isNotEmpty ?? false) ||
              (_prefs?.types.isNotEmpty ?? false))
            IconButton(
              tooltip: l.notifPrefs,
              icon: const Icon(LynIcons.settings),
              onPressed: _showPrefs,
            ),
        ],
      ),
      body: _loading && _items.isEmpty
          ? const SkeletonList()
          : _error != null && _items.isEmpty
          ? ErrorView(error: _error!, onRetry: _load)
          : RefreshIndicator(onRefresh: _load, child: _list(context)),
    );
  }

  Widget _list(BuildContext context) {
    final l = context.l;
    final asks = <HubNotificationItem>[];
    final fresh = <HubNotificationItem>[];
    final past = <HubNotificationItem>[];
    for (final n in _items) {
      (n.read
              ? past
              : _asks.contains(n.kind) && n.target != null
              ? asks
              : fresh)
          .add(n);
    }
    return LynList(
      controller: _scroll,
      children: [
        Segmented<bool>(
          items: [(false, l.notifAll), (true, l.notifUnread(_unread))],
          value: _unreadOnly,
          onChanged: (v) {
            _unreadOnly = v;
            _load();
          },
        ),
        if (_items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Gap.xxl),
            child: EmptyView(message: l.notifClear, art: ArtKind.clear),
          ),
        if (asks.isNotEmpty) ...[
          const SizedBox(height: Gap.l),
          // الأول وحده بلون الإشارة: موضع واحد يقول «هنا».
          _Lead(asks.first, onOpen: () => _read(asks.first, go: true)),
          for (final n in asks.skip(1)) _tile(n),
        ],
        if (fresh.isNotEmpty) ...[
          SectionHead(l.notifNew, count: fresh.length),
          for (final n in fresh) _tile(n),
        ],
        if (past.isNotEmpty) ...[
          SectionHead(l.notifEarlier),
          for (final n in past) _tile(n),
        ],
        if (_loadingMore)
          const Padding(
            padding: EdgeInsets.all(Gap.l),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _tile(HubNotificationItem n) => _Tile(
    n,
    open: _open == n.id,
    muteable: _prefs?.muteable
        .where((k) => k.key == n.kind && !k.muted)
        .firstOrNull,
    onToggle: () => setState(() => _open = _open == n.id ? null : n.id),
    onRead: () => _read(n),
    onGo: () => _read(n, go: true),
    onMute: (k) => _setMute(k, true),
    onFollow: () => _follow(n),
  );
}

class _Lead extends StatelessWidget {
  const _Lead(this.n, {required this.onOpen});

  final HubNotificationItem n;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => SignalBlock(
    onTap: onOpen,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(_look(n.kind).$1, size: 26, color: context.lyn.onHot),
        const SizedBox(width: Gap.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HueText(
                '${context.l.notifNeedsYou} · '
                '${context.ago(n.createdAt?.toLocal())}',
                context.text.bodySmall,
              ),
              const SizedBox(height: Gap.xs),
              HueText(n.text ?? n.kind, context.text.titleLarge, lines: 4),
            ],
          ),
        ),
        Icon(LynIcons.arrowRight, size: 20, color: context.lyn.onHot),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile(
    this.n, {
    required this.open,
    required this.muteable,
    required this.onToggle,
    required this.onRead,
    required this.onGo,
    required this.onMute,
    required this.onFollow,
  });

  final HubNotificationItem n;
  final bool open;
  final MuteableKind? muteable;
  final VoidCallback onToggle, onRead, onGo, onFollow;
  final ValueChanged<MuteableKind> onMute;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.lyn;
    final (icon, hue) = _look(n.kind);
    return Padding(
      padding: const EdgeInsets.only(top: Gap.s),
      child: Panel(
        onTap: onToggle,
        padding: const EdgeInsets.all(Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTile(icon: icon, hue: hue),
                const SizedBox(width: Gap.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LynResize(
                        child: Text(
                          n.text ?? n.kind,
                          maxLines: open ? 20 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium!.copyWith(
                            color: n.read ? c.inkSoft : c.ink,
                            fontWeight: n.read
                                ? FontWeight.w400
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        context.ago(n.createdAt?.toLocal()),
                        style: context.text.bodySmall,
                      ),
                      if (n.escalated) ...[
                        const SizedBox(height: Gap.xs),
                        StatusPill(l.notifEscalated, tone: Tone.warn),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: Gap.s),
                AnimatedRotation(
                  turns: open ? .5 : 0,
                  duration: Motion.of(context, Motion.base),
                  child: Icon(LynIcons.chevronDown, size: 18, color: c.ink3),
                ),
              ],
            ),
            if (open) ...[
              const SizedBox(height: Gap.m),
              if (_standing(context) case final say?) ...[
                Text(say, style: context.text.bodySmall),
                const SizedBox(height: Gap.s),
              ] else if (n.path == null)
                Text(
                  n.onWeb ? l.notifOnWeb : l.notifNoTarget,
                  style: context.text.bodySmall,
                ),
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (n.path != null)
                    FilledButton(onPressed: onGo, child: Text(l.actionOpen)),
                  if (n.alert?.b('can_acknowledge') ?? false)
                    OutlinedButton(
                      onPressed: onFollow,
                      child: Text(l.notifFollow),
                    ),
                  if (!n.read)
                    TextButton(onPressed: onRead, child: Text(l.notifMarkRead)),
                  if (muteable != null)
                    TextButton(
                      onPressed: () => onMute(muteable!),
                      child: Text(l.notifMute),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// من يتابع التنبيه، أو أن سببه زال، أو ما يمنع صعوده.
  String? _standing(BuildContext context) {
    final a = n.alert;
    if (a == null) return null;
    final l = context.l;
    final at = a.at('acknowledged_at');
    return a.str('status') == 'resolved'
        ? l.notifResolved
        : at != null
        ? l.notifFollowedBy(
            a.s('acknowledged_by') ?? l.notifFollowerGone,
            context.ago(at),
          )
        : a.b('can_acknowledge')
        ? l.notifFollowHint
        : null;
  }
}
