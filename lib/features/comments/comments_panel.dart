/// نقاش السجل (§53) — خيوط بردودها: المثبت أولاً والمحلول هادئ. الأفعال في
/// قائمة الضغط المطول، والخادم يحكم من يملكها.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../files/file_opener.dart';
import '../messages/chat_kit.dart';
import 'comment_repository.dart';

class CommentsPanel extends StatefulWidget {
  const CommentsPanel({
    super.key,
    required this.module,
    required this.recordId,
  });

  final String module;
  final String recordId;

  @override
  State<CommentsPanel> createState() => _CommentsPanelState();
}

class _CommentsPanelState extends State<CommentsPanel>
    with AutomaticKeepAliveClientMixin {
  List<RecordComment>? _comments;
  Object? _error;
  RecordComment? _replyTo;
  bool _internal = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final v = await context.hub.comments.forRecord(
        widget.module,
        widget.recordId,
      );
      if (mounted) {
        setState(() {
          _comments = v;
          _error = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<bool> _post(String body) async {
    final ok = await lynRun(
      context,
      () => context.hub.comments.post(
        module: widget.module,
        recordId: widget.recordId,
        body: body,
        parentId: _replyTo?.id,
        internal: _internal,
      ),
    );
    if (ok && mounted) {
      setState(() => _replyTo = null);
      await _load();
    }
    return ok;
  }

  void _menu(RecordComment c, {required bool root}) {
    final l = context.l;
    final repo = context.hub.comments;
    final mine = c.userId == context.hub.account.user?.id;
    Future<void> act(Future<void> Function() f, [String? done]) async {
      if (await lynRun(context, f, done: done)) await _load();
    }

    showChatActions(context, [
      if (root)
        ChatAction(
          LynIcons.reply,
          l.messageReply,
          () => setState(() => _replyTo = c),
        ),
      copyAction(context, c.body),
      ChatAction(
        LynIcons.bookmark,
        l.messageSave,
        () => act(
          () => context.hub.channels.save('comment', c.id),
          l.messageSaved,
        ),
      ),
      if (root) ...[
        ChatAction(
          LynIcons.pin,
          c.pinned ? l.commentUnpin : l.commentPin,
          () => act(() => repo.pin(c.id)),
        ),
        ChatAction(
          LynIcons.circleCheck,
          c.resolved ? l.commentReopen : l.commentResolve,
          () => act(() => repo.resolve(c.id)),
        ),
      ],
      if (c.taskId == null)
        ChatAction(LynIcons.listChecks, l.commentToTask, () async {
          String? task;
          if (await lynRun(
                context,
                () async => task = await repo.toTask(c.id),
                done: l.commentToTaskDone,
              ) &&
              mounted) {
            await _load();
            if (task != null && mounted) await context.push('/r/tasks/$task');
          }
        })
      else
        ChatAction(
          LynIcons.listChecks,
          l.actionOpen,
          () => context.push('/r/tasks/${c.taskId}'),
        ),
      if (mine) ...[
        ChatAction(LynIcons.pencil, l.actionEdit, () async {
          final body = await lynPrompt(
            context,
            title: l.actionEdit,
            label: l.commentsHint,
            action: l.actionSave,
            initial: c.body,
            maxLines: 5,
          );
          if (body != null && mounted) await act(() => repo.edit(c.id, body));
        }),
        ChatAction(LynIcons.trash2, l.actionDelete, () async {
          if (await lynConfirm(
                context,
                title: l.actionDelete,
                body: c.body,
                action: l.actionDelete,
                cancel: l.actionCancel,
                danger: true,
              ) &&
              mounted) {
            await act(() => repo.delete(c.id));
          }
        }, danger: true),
      ],
    ], onReact: (e) => act(() => repo.react(c.id, e)));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l;
    return Column(
      children: [
        Expanded(
          child: AsyncView<List<RecordComment>>(
            loading: _comments == null && _error == null,
            error: _error,
            value: _comments,
            onRetry: _load,
            emptyWhen: (v) => v.isEmpty,
            emptyMessage: l.commentsEmpty,
            builder: (context, all) => RefreshIndicator(
              onRefresh: _load,
              child: LynList(
                children: [
                  for (final c in all)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Gap.m),
                      child: _Thread(
                        c,
                        onMenu: _menu,
                        onReact: (c, e) async {
                          if (await lynRun(
                            context,
                            () => context.hub.comments.react(c.id, e),
                          )) {
                            await _load();
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Composer(
          hint: l.commentsHint,
          onSend: _post,
          above: Column(
            children: [
              if (_replyTo != null)
                Row(
                  children: [
                    const Icon(LynIcons.reply, size: 16),
                    const SizedBox(width: Gap.s),
                    Expanded(
                      child: Text(
                        l.commentReplyTo(_replyTo!.userName),
                        style: context.text.bodySmall,
                      ),
                    ),
                    IconButton(
                      tooltip: l.actionCancel,
                      icon: const Icon(LynIcons.close, size: 16),
                      onPressed: () => setState(() => _replyTo = null),
                    ),
                  ],
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Gap.s),
                  child: FilterChip(
                    avatar: _internal
                        ? null
                        : const Icon(LynIcons.lockOpen, size: 14),
                    label: Text(l.commentInternalToggle),
                    selected: _internal,
                    onSelected: (v) => setState(() => _internal = v),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Thread extends StatelessWidget {
  const _Thread(this.c, {required this.onMenu, required this.onReact});

  final RecordComment c;
  final void Function(RecordComment, {required bool root}) onMenu;
  final void Function(RecordComment, String) onReact;

  @override
  Widget build(BuildContext context) {
    final lines = context.lyn;
    return Panel(
      padding: const EdgeInsets.all(Gap.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _one(context, c, true),
          if (c.replies.isNotEmpty)
            Container(
              margin: const EdgeInsetsDirectional.only(start: 26),
              padding: const EdgeInsetsDirectional.only(start: Gap.s),
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(color: lines.lineStrong, width: 2),
                ),
              ),
              child: Column(
                children: [for (final r in c.replies) _one(context, r, false)],
              ),
            ),
        ],
      ),
    );
  }

  Widget _one(BuildContext context, RecordComment c, bool root) {
    final l = context.l;
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.m),
      onLongPress: () => onMenu(c, root: root),
      child: Padding(
        padding: const EdgeInsets.all(Gap.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LynAvatar(c.userName, size: root ? 36 : 28),
            const SizedBox(width: Gap.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Gap.s,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(c.userName, style: context.text.titleSmall),
                      Text(
                        [
                          context.ago(c.createdAt?.toLocal()),
                          if (c.edited) l.messageEdited,
                        ].join(' · '),
                        style: context.text.labelSmall,
                      ),
                      if (c.pinned)
                        StatusPill(l.commentPinned, hue: Hue.violet),
                      if (c.internal)
                        StatusPill(l.commentInternal, hue: Hue.graphite),
                      if (c.resolved)
                        StatusPill(l.commentResolved, tone: Tone.ok),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    c.body,
                    style: context.text.bodyMedium!.copyWith(
                      color: c.resolved ? context.lyn.inkSoft : context.lyn.ink,
                    ),
                  ),
                  if (c.attachmentName != null)
                    TextButton.icon(
                      onPressed: () => openBytes(
                        context,
                        name: c.attachmentName!,
                        load: () => context.hub.comments.attachment(c.id),
                      ),
                      icon: const Icon(LynIcons.paperclip, size: 16),
                      label: Text(
                        c.attachmentName!,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  if (c.reactions.isNotEmpty) ...[
                    const SizedBox(height: Gap.s),
                    ReactionRow(c.reactions, onTap: (e) => onReact(c, e)),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: l.recordMore,
              icon: const Icon(LynIcons.ellipsis, size: 18),
              onPressed: () => onMenu(c, root: root),
            ),
          ],
        ),
      ),
    );
  }
}
