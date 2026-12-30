/// القنوات والمجموعات — شريطها داخل «الرسائل»، ثم المحادثة وأعضاؤها.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../core/ui/visible_poller.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../comments/comment_repository.dart';
import '../files/file_opener.dart';
import '../../l10n/app_localizations.dart';
import '../messages/chat_kit.dart';
import '../messages/conversation_poller.dart';
import '../messages/messages_screens.dart' show UnreadCount;
import '../records/ref_picker.dart';

/// أقسام الشريط: القنوات ثم الغرف ثم المجموعات، ثم باب الدليل.
List<Widget> channelRail(
  BuildContext context,
  J? rail,
  Future<void> Function(String path) go,
) {
  final l = context.l;
  final all = [
    for (final k in ['channels', 'rooms', 'groups']) ...?rail?.l(k),
  ];
  Widget row(J c) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: LynRow(
      icon: c.str('kind') == 'group' ? LynIcons.users : LynIcons.hash,
      hue: c.i('unread') > 0 ? Hue.violet : Hue.graphite,
      title: c.str('title'),
      strong: c.i('unread') > 0,
      trailing: c.i('unread') > 0
          ? UnreadCount(c.i('unread'))
          : c.b('favorite')
          ? Icon(LynIcons.pin, size: 16, color: context.lyn.ink3)
          : null,
      onTap: () => go(
        '/channels/${c.str('id')}?name=${Uri.encodeComponent(c.str('title'))}',
      ),
    ),
  );
  return [
    if (all.isEmpty)
      EmptyView(message: l.channelsEmpty, hint: l.channelsEmptyHint),
    for (final (k, title) in [
      ('channels', l.channelsTitle),
      ('rooms', l.channelsRooms),
      ('groups', l.channelsGroups),
    ])
      if (rail != null && rail.l(k).isNotEmpty) ...[
        SectionHead(title),
        for (final c in rail.l(k)) row(c),
      ],
    if (rail != null) ...[
      const SizedBox(height: Gap.l),
      OutlinedButton.icon(
        onPressed: () => go('/channels'),
        icon: const Icon(LynIcons.search, size: 18),
        label: Text(l.channelsDirectory),
      ),
    ],
  ];
}

/// إنشاء قناة أو مجموعة — يعيد معرف المحادثة الجديدة.
Future<String?> showNewChannel(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _NewChannel(),
    );

class _NewChannel extends StatefulWidget {
  const _NewChannel();

  @override
  State<_NewChannel> createState() => _NewChannelState();
}

class _NewChannelState extends State<_NewChannel> {
  final _title = TextEditingController();
  final _first = TextEditingController();
  final List<RefItem> _people = [];
  bool _group = false, _private = false, _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _first.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    String? id;
    final c = context.hub.channels;
    final ok = await lynRun(context, () async {
      final d = _group
          ? await c.createGroup(
              [for (final p in _people) p.id],
              _title.text.trim(),
              _first.text.trim(),
            )
          : await c.create(_title.text.trim(), private: _private);
      final box = d.has('conversation') ? d.o('conversation') : d;
      id = box.s('id') ?? d.s('conversation_id');
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Gap.l,
        0,
        Gap.l,
        Gap.l + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Segmented<bool>(
                items: [(false, l.channelsNew), (true, l.channelsNewGroup)],
                value: _group,
                onChanged: (v) => setState(() => _group = v),
              ),
              const SizedBox(height: Gap.l),
              TextField(
                controller: _title,
                decoration: InputDecoration(labelText: l.channelsName),
              ),
              const SizedBox(height: Gap.m),
              if (_group) ...[
                _People(_people, onChanged: () => setState(() {})),
                const SizedBox(height: Gap.m),
                TextField(
                  controller: _first,
                  decoration: InputDecoration(
                    labelText: l.channelsFirstMessage,
                  ),
                ),
              ] else
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.channelsPrivate),
                  value: _private,
                  onChanged: (v) => setState(() => _private = v),
                ),
              const SizedBox(height: Gap.l),
              ListenableBuilder(
                listenable: _title,
                builder: (context, _) => FilledButton(
                  onPressed:
                      _busy ||
                          (_group
                              ? _people.isEmpty
                              : _title.text.trim().isEmpty)
                      ? null
                      : _create,
                  child: Text(_group ? l.channelsStart : l.channelsNew),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// أشخاص يُختارون واحداً واحداً من منتقي الخادم.
class _People extends StatelessWidget {
  const _People(
    this.people, {
    required this.onChanged,
    this.exclude = const {},
  });

  final List<RefItem> people;
  final VoidCallback onChanged;
  final Set<String> exclude;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Gap.s,
    runSpacing: Gap.s,
    children: [
      for (final p in people)
        InputChip(
          avatar: LynAvatar(p.name, size: 24),
          label: Text(p.name),
          onDeleted: () {
            people.remove(p);
            onChanged();
          },
        ),
      ActionChip(
        avatar: const Icon(LynIcons.userPlus, size: 16),
        label: Text(context.l.channelsPeople),
        onPressed: () async {
          final u = await pickRef(
            context,
            ref: 'users',
            title: context.l.channelsPeople,
          );
          if (u == null ||
              exclude.contains(u.id) ||
              people.any((p) => p.id == u.id)) {
            return;
          }
          people.add(u);
          onChanged();
        },
      ),
    ],
  );
}

/// توسيع مجموعة قائمة: يعيد معرف المجموعة الجديدة.
class _ForkGroup extends StatefulWidget {
  const _ForkGroup({required this.id, required this.members});

  final String id;
  final Set<String> members;

  @override
  State<_ForkGroup> createState() => _ForkGroupState();
}

class _ForkGroupState extends State<_ForkGroup> {
  final List<RefItem> _people = [];
  bool _busy = false;

  Future<void> _create() async {
    setState(() => _busy = true);
    String? id;
    final ok = await lynRun(context, () async {
      final d = await context.hub.channels.fork(widget.id, [
        for (final p in _people) p.id,
      ]);
      id = d.o('conversation').s('id');
    }, done: context.l.groupForked);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.groupAddPeople, style: context.text.titleLarge),
            const SizedBox(height: Gap.s),
            Text(l.groupForkExplain, style: context.text.bodyMedium),
            const SizedBox(height: Gap.l),
            _People(
              _people,
              exclude: widget.members,
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: Gap.l),
            FilledButton(
              onPressed: _busy || _people.isEmpty ? null : _create,
              child: Text(l.groupForkAction),
            ),
          ],
        ),
      ),
    );
  }
}

/// دليل القنوات المتاحة للانضمام.
class ChannelDirectoryScreen extends StatelessWidget {
  const ChannelDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.channelsDirectory)),
      body: LoadView<J>(
        load: context.hub.channels.directory,
        emptyWhen: (d) => d.l('channels').isEmpty,
        emptyMessage: l.channelsDirectoryEmpty,
        builder: (context, d, reload) => LynList(
          children: [
            Panel.rows([
              for (final c in d.l('channels'))
                LynRow(
                  icon: LynIcons.hash,
                  hue: Hue.violet,
                  title: c.str('title'),
                  subtitle: '${l.channelsMembers}: ${c.i('members')}',
                  trailing: OutlinedButton(
                    onPressed: () async {
                      if (await lynRun(
                            context,
                            () => context.hub.channels.join(c.str('id')),
                            done: l.channelsJoined,
                          ) &&
                          context.mounted) {
                        context.pushReplacement(
                          '/channels/${c.str('id')}?name=${Uri.encodeComponent(c.str('title'))}',
                        );
                      }
                    },
                    child: Text(l.channelsJoin),
                  ),
                ),
            ]),
          ],
        ),
      ),
    );
  }
}

class ChannelScreen extends StatefulWidget {
  const ChannelScreen({super.key, required this.id, this.name = ''});

  final String id, name;

  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  List<RecordComment>? _all;
  J? _about;
  Object? _error;
  String? _me;
  late final _live = ConversationPoller(
    since: (cursor) => context.hub.channels.since(widget.id, cursor),
    reload: _load,
    isVisible: () => routeIsCurrent(context),
  );

  @override
  void initState() {
    super.initState();
    _load();
    _loadAbout();
    _live.start();
  }

  @override
  void dispose() {
    _live.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final c = context.hub;
    try {
      final (comments: v, :cursor) = await c.comments.thread(
        'channel',
        widget.id,
      );
      if (!mounted) return;
      _live.loaded(cursor);
      setState(() {
        _me = c.account.user?.id;
        // المثبت يأتي أولاً من الخادم — المحادثة تُقرأ بالزمن.
        _all =
            [
              for (final x in v) ...[x, ...x.replies],
            ]..sort(
              (a, b) => (a.createdAt ?? DateTime(0)).compareTo(
                b.createdAt ?? DateTime(0),
              ),
            );
        _error = null;
      });
    } on Object catch (e) {
      if (mounted && _all == null) setState(() => _error = e);
    }
  }

  Future<void> _loadAbout() async {
    try {
      final v = await context.hub.channels.members(widget.id);
      if (mounted) setState(() => _about = v);
    } on Object {
      // الأعضاء تفصيل: المحادثة تُقرأ بدونه، والخادم يحكم الإرسال.
    }
  }

  void _menu(ChatMessage m) {
    final l = context.l;
    final repo = context.hub.comments;
    final src = _all!.firstWhere((c) => c.id == m.id);
    Future<void> act(Future<void> Function() f, [String? done]) async {
      if (await lynRun(context, f, done: done)) await _load();
    }

    showChatActions(context, [
      copyAction(context, m.body ?? ''),
      ChatAction(
        LynIcons.bookmark,
        l.messageSave,
        () => act(
          () => context.hub.channels.save('comment', m.id),
          l.messageSaved,
        ),
      ),
      ChatAction(
        LynIcons.pin,
        src.pinned ? l.commentUnpin : l.commentPin,
        () => act(() => repo.pin(m.id)),
      ),
      if (m.mine) ...[
        ChatAction(LynIcons.pencil, l.messageEdit, () async {
          final body = await lynPrompt(
            context,
            title: l.messageEdit,
            label: l.messagesHint,
            action: l.actionSave,
            initial: m.body,
            maxLines: 5,
          );
          if (body != null && mounted) await act(() => repo.edit(m.id, body));
        }),
        ChatAction(LynIcons.trash2, l.messageDelete, () async {
          if (await lynConfirm(
                context,
                title: l.messageDelete,
                body: l.messageDeleteBody,
                action: l.actionDelete,
                cancel: l.actionCancel,
                danger: true,
              ) &&
              mounted) {
            await act(() => repo.delete(m.id));
          }
        }, danger: true),
      ],
    ], onReact: (e) => act(() => repo.react(m.id, e)));
  }

  Future<void> _openAbout() async {
    final left = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _AboutChannel(id: widget.id, name: widget.name),
      ),
    );
    if (!mounted) return;
    if (left ?? false) {
      context.pop();
    } else {
      await _loadAbout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final pinned = [...?_all?.where((c) => c.pinned)];
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name.isEmpty ? l.channelsTitle : widget.name),
        actions: [
          IconButton(
            tooltip: l.channelsMembers,
            icon: const Icon(LynIcons.users),
            onPressed: _openAbout,
          ),
        ],
      ),
      body: Column(
        children: [
          if (pinned.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.s),
              child: NoticeBar(pinned.last.body, icon: LynIcons.pin),
            ),
          Expanded(
            child: AsyncView<List<RecordComment>>(
              loading: _all == null && _error == null,
              error: _error,
              value: _all,
              onRetry: _load,
              emptyWhen: (v) => v.isEmpty,
              emptyMessage: l.conversationEmpty,
              builder: (context, all) => ChatList(
                showAuthors: true,
                onMenu: _menu,
                onAttachment: (m) => openBytes(
                  context,
                  name: m.attachmentName!,
                  load: () => context.hub.comments.attachment(m.id),
                ),
                messages: [
                  for (final c in all)
                    ChatMessage(
                      id: c.id,
                      mine: c.userId == _me,
                      author: c.userName,
                      body: c.body,
                      edited: c.edited,
                      attachmentName: c.attachmentName,
                      reactions: c.reactions,
                      at: c.createdAt?.toLocal(),
                    ),
                ],
              ),
            ),
          ),
          if (_about != null && !_about!.b('can_post'))
            Padding(
              padding: const EdgeInsets.all(Gap.l),
              child: Text(l.channelsReadOnly, style: context.text.bodySmall),
            )
          else
            Composer(
              hint: l.conversationWrite,
              onSend: (body) async {
                final ok = await lynRun(
                  context,
                  () => context.hub.channels.send(widget.id, body),
                );
                if (ok) await _load();
                return ok;
              },
            ),
        ],
      ),
    );
  }
}

/// عن القناة: التنبيه، الأعضاء، ثم ما لا رجعة فيه أسفل.
class _AboutChannel extends StatefulWidget {
  const _AboutChannel({required this.id, required this.name});

  final String id, name;

  @override
  State<_AboutChannel> createState() => _AboutChannelState();
}

class _AboutChannelState extends State<_AboutChannel> {
  final _view = GlobalKey<LoadViewState<(J, J)>>();

  Future<(J, J)> _load() async {
    final c = context.hub.channels;
    final rail = c.rail();
    final members = await c.members(widget.id);
    final r = await rail;
    final mine = [
      for (final k in ['channels', 'rooms', 'groups']) ...r.l(k),
    ].where((x) => x.str('id') == widget.id).firstOrNull;
    return (members, mine ?? const J({}));
  }

  Future<void> _do(Future<void> Function() f, {bool leave = false}) async {
    if (!await lynRun(context, f) || !mounted) return;
    if (leave) {
      Navigator.pop(context, true);
    } else {
      await _view.currentState?.reload();
    }
  }

  static const _roles = ['owner', 'moderator', 'member', 'guest'];

  static String _roleName(AppLocalizations l, String role) => switch (role) {
    'owner' => l.channelsRoleOwner,
    'moderator' => l.channelsRoleModerator,
    'member' => l.channelsRoleMember,
    'guest' => l.channelsRoleGuest,
    _ => role,
  };

  /// عرض لا تخويل: المالك يدير الجميع عدا المالك الوحيد، والمشرف من هم دونه.
  /// والخادم يعيد الفحص عند كل تغيير.
  static bool _canTouch(J d, J m) {
    if (!d.b('can_manage')) return false;
    if (d.str('my_role') != 'owner') {
      return const ['member', 'guest'].contains(m.str('role'));
    }
    return m.str('role') != 'owner' ||
        d.l('members').where((x) => x.str('role') == 'owner').length > 1;
  }

  Future<void> _changeRole(J d, J m) async {
    final l = context.l;
    final now = m.str('role');
    final name = m.o('user').str('name');
    final to = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: Gap.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.l),
                child: Text(l.channelsRoleOf(name), style: ctx.text.titleLarge),
              ),
              const SizedBox(height: Gap.s),
              for (final r
                  in d.str('my_role') == 'owner' ? _roles : _roles.skip(2))
                Semantics(
                  selected: r == now,
                  child: LynRow(
                    title: _roleName(l, r),
                    subtitle: switch (r) {
                      'owner' => l.channelsRoleOwnerHint,
                      'moderator' => l.channelsRoleModeratorHint,
                      'member' => l.channelsRoleMemberHint,
                      _ => l.channelsRoleGuestHint,
                    },
                    strong: r == now,
                    trailing: r == now
                        ? Icon(LynIcons.check, color: ctx.lyn.brand)
                        : const SizedBox.shrink(),
                    onTap: () => Navigator.pop(ctx, r),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (to == null || to == now || !mounted) return;
    // الملكية وحدها تُؤكد: منحها يسلّم إدارة القناة، ونزعها يسحبها.
    if ((to == 'owner' || now == 'owner') &&
        !await lynConfirm(
          context,
          title: l.channelsRoleOf(name),
          body: to == 'owner'
              ? l.channelsRoleOwnerGrant
              : l.channelsRoleOwnerDrop,
          action: l.actionConfirm,
          cancel: l.actionCancel,
        )) {
      return;
    }
    if (!mounted) return;
    await _do(
      () => context.hub.channels.setRole(widget.id, m.o('user').str('id'), to),
    );
  }

  Future<void> _fork(J d) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ForkGroup(
        id: widget.id,
        members: {for (final m in d.l('members')) m.o('user').str('id')},
      ),
    );
    if (id == null || !mounted) return;
    final router = GoRouter.of(context);
    Navigator.pop(context);
    router.pushReplacement(
      '/channels/$id?name=${Uri.encodeComponent(widget.name)}',
    );
  }

  Future<bool> _sure(String title, String body) => lynConfirm(
    context,
    title: title,
    body: body,
    action: title,
    cancel: context.l.actionCancel,
    danger: true,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final repo = context.hub.channels;
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: LoadView<(J, J)>(
        key: _view,
        load: _load,
        builder: (context, v, _) {
          final (d, mine) = v;
          final manage = d.b('can_manage');
          final group = mine.str('kind') == 'group';
          return LynList(
            children: [
              Text(l.channelsNotify, style: context.text.titleSmall),
              const SizedBox(height: Gap.s),
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                children: [
                  for (final (k, t) in [
                    ('all', l.channelsNotifyAll),
                    ('mentions', l.channelsNotifyMentions),
                    ('muted', l.channelsNotifyMuted),
                  ])
                    ActionChip(
                      label: Text(t),
                      onPressed: () => lynRun(
                        context,
                        () => repo.notify(widget.id, k),
                        done: t,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Gap.m),
              OutlinedButton.icon(
                onPressed: () => _do(() => repo.favorite(widget.id)),
                icon: const Icon(LynIcons.pin, size: 18),
                label: Text(
                  mine.b('favorite')
                      ? l.channelsUnfavorite
                      : l.channelsFavorite,
                ),
              ),
              SectionHead(
                l.channelsMembers,
                count: d.l('members').length,
                action: group
                    ? l.groupAddPeople
                    : manage
                    ? l.channelsAddMember
                    : null,
                onAction: group
                    ? () => _fork(d)
                    : manage
                    ? () async {
                        final u = await pickRef(
                          context,
                          ref: 'users',
                          title: l.channelsAddMember,
                        );
                        if (u != null) {
                          await _do(() => repo.addMember(widget.id, u.id));
                        }
                      }
                    : null,
              ),
              Panel.rows([
                for (final m in d.l('members'))
                  LynRow(
                    leading: LynAvatar(m.o('user').str('name')),
                    title: m.o('user').str('name'),
                    subtitle: _roleName(l, m.str('role')),
                    trailing: !group && _canTouch(d, m)
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: l.channelsRole,
                                icon: const Icon(LynIcons.pencil, size: 18),
                                onPressed: () => _changeRole(d, m),
                              ),
                              IconButton(
                                tooltip: l.channelsRemoveMember,
                                icon: const Icon(LynIcons.circleX, size: 18),
                                onPressed: () async {
                                  if (await _sure(
                                    l.channelsRemoveMember,
                                    l.channelsRemoveBody,
                                  )) {
                                    await _do(
                                      () => repo.removeMember(
                                        widget.id,
                                        m.o('user').str('id'),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          )
                        : null,
                  ),
              ]),
              const SizedBox(height: Gap.xl),
              if (group)
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: context.lyn.bad),
                  onPressed: () =>
                      _do(() => repo.leaveGroup(widget.id), leave: true),
                  icon: const Icon(LynIcons.logOut, size: 18),
                  label: Text(l.channelsLeave),
                )
              else if (manage)
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: context.lyn.bad),
                  onPressed: () async {
                    if (await _sure(l.channelsArchive, l.channelsArchiveBody)) {
                      await _do(() => repo.archive(widget.id), leave: true);
                    }
                  },
                  icon: const Icon(LynIcons.archive, size: 18),
                  label: Text(l.channelsArchive),
                ),
            ],
          );
        },
      ),
    );
  }
}
