/// الرسائل (§52) — صندوق واحد: المباشرة والقنوات والمجموعات. المحادثة تُحدَّث
/// ما دامت مفتوحة، والإرسال idempotent، وختم القراءة عند الفتح.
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
import '../channels/channel_screens.dart';
import '../files/file_opener.dart';
import '../records/ref_picker.dart';
import 'chat_kit.dart';
import 'conversation_poller.dart';
import 'dm_repository.dart';

typedef _Box = ({List<DmThread> dms, J? rail});

class DmThreadsScreen extends StatefulWidget {
  const DmThreadsScreen({super.key});

  @override
  State<DmThreadsScreen> createState() => _DmThreadsScreenState();
}

class _DmThreadsScreenState extends State<DmThreadsScreen> {
  final _view = GlobalKey<LoadViewState<_Box>>();
  bool _groups = false;

  Future<_Box> _load() async {
    final c = context.hub;
    // القنوات إضافة: غيابها (لا صلاحية) لا يُسقط الرسائل المباشرة.
    final rail = c.channels.rail().then<J?>(
      (v) => v,
      onError: (Object _) => null,
    );
    return (dms: (await c.dm.threads()).threads, rail: await rail);
  }

  Future<void> _go(String path) async {
    await context.push(path);
    await _view.currentState?.reload();
  }

  Future<void> _compose() async {
    final u = await pickRef(context, ref: 'users', title: context.l.messageNew);
    if (u == null || !mounted) return;
    await _go('/messages/${u.id}?name=${Uri.encodeComponent(u.name)}');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.messagesTitle),
        actions: [
          IconButton(
            tooltip: l.savedTitle,
            icon: const Icon(LynIcons.bookmark),
            onPressed: () => _go('/saved'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _groups
            ? () async {
                final id = await showNewChannel(context);
                if (id != null) await _go('/channels/$id');
              }
            : _compose,
        icon: Icon(_groups ? LynIcons.plus : LynIcons.send, size: 18),
        label: Text(_groups ? l.channelsNew : l.messageNew),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.s),
            child: Segmented<bool>(
              items: [(false, l.channelsDirect), (true, l.channelsAll)],
              value: _groups,
              onChanged: (v) => setState(() => _groups = v),
            ),
          ),
          Expanded(
            child: LoadView<_Box>(
              key: _view,
              load: _load,
              builder: (context, box, reload) => LynList(
                padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, 96),
                children: _groups
                    ? channelRail(context, box.rail, _go)
                    : [
                        if (box.dms.isEmpty)
                          EmptyView(
                            message: l.messagesEmpty,
                            action: l.messageNew,
                            onAction: _compose,
                          ),
                        for (final t in box.dms) _Thread(t, onTap: _go),
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// خيط: غير المقروء بلاطة، والمقروء سطر على الأرض — الفرق يُرى قبل العدد.
class _Thread extends StatelessWidget {
  const _Thread(this.t, {required this.onTap});

  final DmThread t;
  final Future<void> Function(String) onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final unread = t.unread > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: unread ? c.card : Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.l),
        clipBehavior: Clip.antiAlias,
        child: LynRow(
          leading: LynAvatar(t.userName, size: 48),
          title: t.userName,
          strong: unread,
          subtitle: t.lastExcerpt == null
              ? null
              : '${t.lastMine ? '${context.l.messageYou}: ' : ''}${t.lastExcerpt}',
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(context.ago(t.lastAt), style: context.text.labelSmall),
              if (unread) ...[const SizedBox(height: 4), UnreadCount(t.unread)],
            ],
          ),
          onTap: () => onTap(
            '/messages/${t.userId}?name=${Uri.encodeComponent(t.userName)}',
          ),
        ),
      ),
    );
  }
}

/// عدد غير المقروء بلون الإشارة: ينتظرك.
class UnreadCount extends StatelessWidget {
  const UnreadCount(this.n, {super.key});

  final int n;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 24),
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: ShapeDecoration(
      color: context.lyn.hot,
      shape: const StadiumBorder(),
    ),
    child: Text(
      n > 99 ? '99+' : '$n',
      textAlign: TextAlign.center,
      semanticsLabel: context.l.unreadBadge(n),
      style: context.text.labelMedium!.copyWith(
        color: context.lyn.onHot,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class DmChatScreen extends StatefulWidget {
  const DmChatScreen({
    super.key,
    required this.otherUserId,
    required this.otherName,
  });

  final String otherUserId;
  final String otherName;

  @override
  State<DmChatScreen> createState() => _DmChatScreenState();
}

class _DmChatScreenState extends State<DmChatScreen> {
  late String _name = widget.otherName;
  List<DmMessage>? _messages;
  Object? _error;
  late final _live = ConversationPoller(
    since: (cursor) => context.hub.dm.since(widget.otherUserId, cursor),
    reload: _load,
    isVisible: () => routeIsCurrent(context),
  );

  @override
  void initState() {
    super.initState();
    _load();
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
      final (:name, messages: msgs, :cursor) = await c.dm.open(
        widget.otherUserId,
      );
      if (!mounted) return;
      _live.loaded(cursor);
      setState(() {
        if (name.isNotEmpty) _name = name;
        _messages = msgs;
        _error = null;
      });
      // ختم القراءة عند فتح الخيط ومع كل وارد جديد (§52).
      if (msgs.any((m) => !m.mine && !m.read)) {
        await c.dm.markRead(widget.otherUserId).catchError((_) => 0);
      }
    } on Object catch (e) {
      // انقطاع أثناء التحديث لا يفرّغ المحادثة المعروضة.
      if (mounted && _messages == null) setState(() => _error = e);
    }
  }

  void _menu(ChatMessage m) {
    final l = context.l;
    final dm = context.hub.dm;
    showChatActions(
      context,
      [
        if ((m.body ?? '').isNotEmpty) copyAction(context, m.body!),
        ChatAction(
          LynIcons.bookmark,
          l.messageSave,
          () => lynRun(
            context,
            () => context.hub.channels.save('dm', m.id),
            done: l.messageSaved,
          ),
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
            if (body == null || !mounted) return;
            if (await lynRun(context, () => dm.edit(m.id, body))) await _load();
          }),
          ChatAction(LynIcons.trash2, l.messageDelete, () async {
            if (!await lynConfirm(
                  context,
                  title: l.messageDelete,
                  body: l.messageDeleteBody,
                  action: l.actionDelete,
                  cancel: l.actionCancel,
                  danger: true,
                ) ||
                !mounted) {
              return;
            }
            if (await lynRun(context, () => dm.retract(m.id))) await _load();
          }, danger: true),
        ],
      ],
      onReact: (e) async {
        if (await lynRun(context, () => dm.react(m.id, e))) await _load();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            LynAvatar(_name, size: 36),
            const SizedBox(width: Gap.m),
            Flexible(
              child: Text(_name, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: AsyncView<List<DmMessage>>(
              loading: _messages == null && _error == null,
              error: _error,
              value: _messages,
              onRetry: _load,
              emptyWhen: (m) => m.isEmpty,
              emptyMessage: l.messagesEmpty,
              builder: (context, messages) => ChatList(
                onMenu: _menu,
                onAttachment: (m) => openBytes(
                  context,
                  name: m.attachmentName!,
                  load: () => context.hub.dm.attachment(m.id),
                ),
                messages: [
                  for (final m in messages)
                    ChatMessage(
                      id: m.id,
                      mine: m.mine,
                      body: m.body,
                      deleted: m.deleted,
                      edited: m.edited,
                      read: m.read,
                      attachmentName: m.attachmentName,
                      reactions: m.reactions,
                      at: m.createdAt?.toLocal(),
                    ),
                ],
              ),
            ),
          ),
          Composer(
            hint: l.messagesHint,
            onSend: (body) => lynRun(context, () async {
              final msg = await context.hub.dm.send(widget.otherUserId, body);
              // رد محفوظ بعد تغير الحساب معرف بلا نص: يُقرأ الخيط بدل فقاعة فارغة.
              if (msg.body == null) return _load();
              if (mounted) setState(() => _messages = [...?_messages, msg]);
            }),
          ),
        ],
      ),
    );
  }
}
