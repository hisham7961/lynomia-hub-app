/// شاشة أعضاء العميل (§15) — للمدير الداخلي: قائمة، دعوة (سكّة B.1 — رسالة
/// تفعيل لا كلمة سر)، تغيير دور، سحب وصول. منح Owner والسحب خلف تصعيد
/// الجوال المربوط بالغرض عبر `runWithStepUp` (الرد 428 يفتح حوار الاعتماد).
library;

import 'package:flutter/material.dart';

import 'package:uuid/uuid.dart';

import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'client_members_repository.dart';

String roleLabel(AppLocalizations l, String role) => switch (role) {
  'owner' => l.roleOwner,
  'lead' => l.roleLead,
  'technical' => l.roleTechnical,
  'finance' => l.roleFinance,
  'viewer' => l.roleViewer,
  _ => role,
};

String statusLabel(AppLocalizations l, String status) => switch (status) {
  'invited' => l.membersStatusInvited,
  'active' => l.membersStatusActive,
  'suspended' => l.membersStatusSuspended,
  _ => status,
};

class ClientMembersScreen extends StatefulWidget {
  const ClientMembersScreen({
    super.key,
    required this.clientId,
    this.clientName,
  });

  final String clientId;
  final String? clientName;

  @override
  State<ClientMembersScreen> createState() => _ClientMembersScreenState();
}

class _ClientMembersScreenState extends State<ClientMembersScreen> {
  final _view = GlobalKey<LoadViewState<List<ClientMember>>>();

  ClientMembersRepository get _repo => context.hub.clientMembers;

  Future<void> _invite() async {
    final result =
        await showModalBottomSheet<({String email, String? name, String role})>(
          context: context,
          isScrollControlled: true,
          builder: (ctx) => const _InviteDialog(),
        );
    if (result == null || !mounted) return;
    final opKey = const Uuid().v4();
    await _run(
      () => _repo.invite(
        clientId: widget.clientId,
        email: result.email,
        name: result.name,
        role: result.role,
        idempotencyKey: opKey,
      ),
      successMessage: context.l.membersInviteSent,
    );
  }

  Future<void> _changeRole(ClientMember m) async {
    final l = context.l;
    final role = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.membersChangeRole, style: ctx.text.titleLarge),
              const SizedBox(height: Gap.s),
              for (final r in clientMemberRoles)
                LynRow(
                  title: roleLabel(l, r),
                  strong: r == m.role,
                  trailing: r == m.role
                      ? const Icon(LynIcons.check, size: 18)
                      : null,
                  onTap: () => Navigator.of(ctx).pop(r),
                ),
            ],
          ),
        ),
      ),
    );
    if (role == null || role == m.role || !mounted) return;
    await _run(
      () => _repo.setRole(
        clientId: widget.clientId,
        membershipId: m.id,
        role: role,
      ),
    );
  }

  Future<void> _revoke(ClientMember m) async {
    final l = context.l;
    if (!await lynConfirm(
          context,
          title: l.membersRevoke,
          body: l.membersRevokeConfirm,
          action: l.membersRevoke,
          cancel: l.actionCancel,
          danger: true,
        ) ||
        !mounted) {
      return;
    }
    await _run(
      () => _repo.revoke(clientId: widget.clientId, membershipId: m.id),
    );
  }

  /// تنفيذ عملية عضوية مع تصعيد عند 428 ثم إعادة تحميل القائمة.
  Future<void> _run(
    Future<ClientMember> Function() op, {
    String? successMessage,
  }) async {
    if (await lynRun(context, op, done: successMessage)) {
      await _view.currentState?.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.membersTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _invite,
        icon: const Icon(LynIcons.userPlus),
        label: Text(l.membersInvite),
      ),
      body: LoadView<List<ClientMember>>(
        key: _view,
        load: () => _repo.list(widget.clientId),
        emptyWhen: (m) => m.isEmpty,
        emptyMessage: l.membersEmpty,
        builder: (context, members, _) {
          List<ClientMember> of(String s) => [
            for (final m in members)
              if (m.status == s) m,
          ];
          return LynList(
            padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, 96),
            children: [
              if (widget.clientName?.isNotEmpty ?? false)
                Text(widget.clientName!, style: context.text.headlineSmall),
              // الوصول هو الخبر: من يدخل، من لم يفعّل، ومن سُحب وصوله.
              for (final (status, title) in [
                ('active', l.membersActive),
                ('invited', l.membersInvited),
                ('suspended', l.membersSuspended),
              ])
                if (of(status) case final list when list.isNotEmpty) ...[
                  SectionHead(title, count: list.length),
                  AutoGrid(children: [for (final m in list) _member(m)]),
                ],
            ],
          );
        },
      ),
    );
  }

  Widget _member(ClientMember m) {
    final l = context.l;
    final on = m.status == 'active';
    return Panel(
      padding: const EdgeInsets.all(Gap.m),
      child: Row(
        children: [
          Opacity(
            opacity: m.status == 'suspended' ? .5 : 1,
            child: LynAvatar(
              m.userName.isNotEmpty ? m.userName : m.userEmail,
              size: 52,
            ),
          ),
          const SizedBox(width: Gap.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.userName.isNotEmpty ? m.userName : m.userEmail,
                  style: context.text.titleSmall,
                ),
                Text(
                  m.userEmail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: Gap.xs),
                Row(
                  children: [
                    Lamp(on: on && m.activated),
                    const SizedBox(width: Gap.s),
                    Expanded(
                      child: Text(
                        '${roleLabel(l, m.role)} · '
                        '${m.activated ? l.membersActivatedYes : l.membersActivatedNo}',
                        style: context.text.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (m.status != 'suspended')
            PopupMenuButton<VoidCallback>(
              tooltip: l.recordMore,
              icon: const Icon(LynIcons.ellipsisVertical, size: 20),
              onSelected: (run) => run(),
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: () => _changeRole(m),
                  child: Text(l.membersChangeRole),
                ),
                PopupMenuItem(
                  value: () => _revoke(m),
                  child: Text(l.membersRevoke),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _InviteDialog extends StatefulWidget {
  const _InviteDialog();

  @override
  State<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<_InviteDialog> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _name = TextEditingController();
  String _role = 'viewer';

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    super.dispose();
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
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.membersInvite, style: context.text.titleLarge),
                const SizedBox(height: Gap.l),
                TextFormField(
                  controller: _email,
                  autofocus: true,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: l.membersEmail),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) => (v == null || !v.contains('@'))
                      ? l.loginInvalidEmail
                      : null,
                ),
                const SizedBox(height: Gap.m),
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(labelText: l.membersNameOptional),
                ),
                const SizedBox(height: Gap.l),
                Text(l.membersRole, style: context.text.bodySmall),
                const SizedBox(height: Gap.s),
                Wrap(
                  spacing: Gap.s,
                  runSpacing: Gap.s,
                  children: [
                    for (final r in clientMemberRoles)
                      ChoiceChip(
                        label: Text(roleLabel(l, r)),
                        selected: _role == r,
                        onSelected: (_) => setState(() => _role = r),
                      ),
                  ],
                ),
                const SizedBox(height: Gap.xl),
                FilledButton(
                  onPressed: () {
                    if (!(_form.currentState?.validate() ?? false)) return;
                    Navigator.of(context).pop((
                      email: _email.text.trim(),
                      name: _name.text.trim().isEmpty
                          ? null
                          : _name.text.trim(),
                      role: _role,
                    ));
                  },
                  child: Text(l.membersInvite),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
