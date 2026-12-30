/// عدّة المحادثة: خط أيام، فقاعات متتابعة تلتصق بصاحبها، قائمة رسالة، ومحرر.
/// تستعملها الرسائل المباشرة والقنوات ومحادثات بوابة العميل.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../comments/comment_repository.dart' show CommentReaction;

/// رموز التفاعل التي يقبلها الخادم (`CommentController::REACTIONS`).
const kReactions = ['👍', '❤️', '🎉', '😂', '🤔', '🙏'];

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.mine,
    this.author,
    this.body,
    this.deleted = false,
    this.edited = false,
    this.read = false,
    this.attachmentName,
    this.reactions = const [],
    this.at,
  });

  final String id;
  final bool mine, deleted, edited, read;
  final String? author, body, attachmentName;
  final List<CommentReaction> reactions;
  final DateTime? at;
}

/// فعل في قائمة الرسالة.
class ChatAction {
  const ChatAction(this.icon, this.label, this.run, {this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback run;
  final bool danger;
}

/// قائمة أفعال من الأسفل، ومعها شريط التفاعل حين يُسمح.
Future<void> showChatActions(
  BuildContext context,
  List<ChatAction> actions, {
  ValueChanged<String>? onReact,
}) {
  HapticFeedback.mediumImpact();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Gap.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onReact != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final e in kReactions)
                    IconButton(
                      tooltip: e,
                      icon: LynGlyph(e, size: 26),
                      onPressed: () {
                        Navigator.pop(ctx);
                        onReact(e);
                      },
                    ),
                ],
              ),
            for (final a in actions)
              ListTile(
                leading: Icon(a.icon, color: a.danger ? ctx.lyn.bad : null),
                title: Text(
                  a.label,
                  style: a.danger ? TextStyle(color: ctx.lyn.bad) : null,
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  a.run();
                },
              ),
          ],
        ),
      ),
    ),
  );
}

ChatAction copyAction(BuildContext context, String text) =>
    ChatAction(LynIcons.copy, context.l.messageCopy, () {
      Clipboard.setData(ClipboardData(text: text));
      lynToast(context, context.l.messageCopied);
    });

class ChatList extends StatelessWidget {
  const ChatList({
    super.key,
    required this.messages,
    this.showAuthors = false,
    this.onMenu,
    this.onAttachment,
  });

  /// الأقدم أولاً.
  final List<ChatMessage> messages;
  final bool showAuthors;
  final ValueChanged<ChatMessage>? onMenu;
  final ValueChanged<ChatMessage>? onAttachment;

  @override
  Widget build(BuildContext context) => ListView.builder(
    reverse: true,
    padding: const EdgeInsets.fromLTRB(Gap.l, Gap.m, Gap.l, Gap.m),
    itemCount: messages.length,
    itemBuilder: (context, r) {
      final i = messages.length - 1 - r;
      final m = messages[i];
      final prev = i == 0 ? null : messages[i - 1];
      final newDay =
          m.at != null &&
          (prev?.at == null || !DateUtils.isSameDay(prev!.at, m.at));
      final first =
          newDay ||
          prev == null ||
          prev.mine != m.mine ||
          prev.author != m.author;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (newDay)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Gap.m),
              child: Text(
                context.day(m.at!),
                textAlign: TextAlign.center,
                style: context.text.labelSmall,
              ),
            ),
          Padding(
            padding: EdgeInsets.only(top: first ? Gap.s : 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showAuthors && !m.mine) ...[
                  SizedBox(
                    width: 34,
                    child: first ? LynAvatar(m.author ?? '', size: 34) : null,
                  ),
                  const SizedBox(width: Gap.s),
                ],
                Expanded(
                  child: Align(
                    alignment: m.mine
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: _Bubble(
                      m,
                      author: showAuthors && !m.mine && first ? m.author : null,
                      onMenu: onMenu,
                      onAttachment: onAttachment,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.m, {this.author, this.onMenu, this.onAttachment});

  final ChatMessage m;
  final String? author;
  final ValueChanged<ChatMessage>? onMenu;
  final ValueChanged<ChatMessage>? onAttachment;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    final l = context.l;
    final fg = m.mine ? c.onBrand : c.ink;
    final soft = m.mine ? c.onBrand.withValues(alpha: .78) : c.ink3;
    const r = Radius.circular(Corner.inner);
    const tight = Radius.circular(Corner.mark);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: (MediaQuery.sizeOf(context).width * .76).clamp(0, 520),
      ),
      child: Column(
        crossAxisAlignment: m.mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Material(
            color: m.deleted ? Colors.transparent : (m.mine ? c.brand : c.card),
            shape: RoundedRectangleBorder(
              side: m.deleted
                  ? BorderSide(color: c.lineStrong)
                  : BorderSide.none,
              borderRadius: BorderRadiusDirectional.only(
                topStart: m.mine ? r : tight,
                topEnd: m.mine ? tight : r,
                bottomStart: r,
                bottomEnd: r,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onLongPress: m.deleted || onMenu == null
                  ? null
                  : () => onMenu!(m),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (author != null)
                      Text(
                        author!,
                        style: context.text.labelMedium!.copyWith(
                          color: c.hue(nameHue(author!)).ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(
                      m.deleted ? l.messageDeleted : (m.body ?? ''),
                      style: context.text.bodyMedium!.copyWith(
                        color: m.deleted ? c.ink3 : fg,
                      ),
                    ),
                    if (m.attachmentName != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: fg),
                        onPressed: onAttachment == null
                            ? null
                            : () => onAttachment!(m),
                        icon: const Icon(LynIcons.paperclip, size: 16),
                        label: Text(
                          m.attachmentName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (m.at != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            [
                              context.clock(m.at!),
                              if (m.edited && !m.deleted) l.messageEdited,
                            ].join(' · '),
                            style: context.text.labelSmall!.copyWith(
                              color: m.deleted ? c.ink3 : soft,
                            ),
                          ),
                          if (m.mine && m.read && !m.deleted) ...[
                            const SizedBox(width: 4),
                            Icon(
                              LynIcons.checkCheck,
                              size: 14,
                              color: soft,
                              semanticLabel: l.messageRead,
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (m.reactions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: ReactionRow(m.reactions),
            ),
        ],
      ),
    );
  }
}

class ReactionRow extends StatelessWidget {
  const ReactionRow(this.items, {super.key, this.onTap});

  final List<CommentReaction> items;
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final r in items)
          Semantics(
            label: '${r.emoji} ${r.count}',
            selected: r.mine,
            excludeSemantics: true,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap == null ? null : () => onTap!(r.emoji),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: ShapeDecoration(
                  color: c.up,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: r.mine ? c.ink : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LynGlyph(r.emoji, size: 15),
                    const SizedBox(width: 5),
                    Text('${r.count}', style: context.text.labelMedium),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// محرر الرسالة: لا يُرسل فارغاً، ويبقى النص عند الفشل، ويُمسح عند النجاح.
class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.hint,
    required this.onSend,
    this.above,
  });

  final String hint;

  /// يعيد `true` عند نجاح الإرسال.
  final Future<bool> Function(String body) onSend;
  final Widget? above;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _input = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      if (await widget.onSend(body) && mounted) {
        HapticFeedback.lightImpact();
        _input.clear();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lyn;
    return Material(
      color: c.card,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(Corner.tile),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(Gap.m),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?widget.above,
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      decoration: InputDecoration(hintText: widget.hint),
                      minLines: 1,
                      maxLines: 5,
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: Gap.s),
                  ListenableBuilder(
                    listenable: _input,
                    builder: (context, _) => IconButton.filled(
                      constraints: const BoxConstraints.tightFor(
                        width: 48,
                        height: 48,
                      ),
                      tooltip: context.l.actionSend,
                      onPressed: _busy || _input.text.trim().isEmpty
                          ? null
                          : _send,
                      icon: _busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(LynIcons.send, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
