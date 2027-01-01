/// طلبات دعم العميل — `portal/tickets`: قائمة بحالها، طلب جديد بخيارات
/// الخادم، وخيط ردود. الطلب المتشابه يُوجَّه لا يُمنع.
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
import '../messages/chat_kit.dart';

class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.ticketsTitle)),
      body: LoadView<J>(
        load: () => context.hub.portal.tickets(),
        builder: (context, d, reload) {
          final all = d.l('tickets');
          Future<void> open(String id) async {
            await context.push('/portal/tickets/$id');
            await reload();
          }

          Widget row(J t) => LynRow(
            icon: LynIcons.lifeBuoy,
            hue: t.b('done') ? Hue.graphite : Hue.sky,
            title: t.str('subject'),
            titleLines: 2,
            subtitle: [
              t.str('priority'),
              context.ago(t.at('created_at')),
            ].where((s) => s.isNotEmpty).join(' · '),
            status: t.s('status'),
            onTap: () => open(t.str('id')),
          );
          final live = [
            for (final t in all)
              if (!t.b('done')) t,
          ];
          final done = [
            for (final t in all)
              if (t.b('done')) t,
          ];
          return LynList(
            children: [
              FilledButton.icon(
                onPressed: () async {
                  final id = await showModalBottomSheet<String>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => _NewTicket(d),
                  );
                  if (id == null || !context.mounted) return;
                  // رد محفوظ بلا رقمها: تظهر في القائمة.
                  await (id.isEmpty ? reload() : open(id));
                },
                icon: const Icon(LynIcons.plus, size: 18),
                label: Text(l.ticketsNew),
              ),
              if (all.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.xxl),
                  child: EmptyView(message: l.ticketsEmpty),
                ),
              if (live.isNotEmpty) ...[
                SectionHead(l.ticketsOpen, count: live.length),
                for (final t in live) row(t),
              ],
              if (done.isNotEmpty) ...[
                SectionHead(l.ticketsClosed, count: done.length),
                for (final t in done) row(t),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// نموذج الطلب — يعيد معرّف الطلب المفتوح (جديداً أو القائم المشابه).
class _NewTicket extends StatefulWidget {
  const _NewTicket(this.options);

  final J options;

  @override
  State<_NewTicket> createState() => _NewTicketState();
}

class _NewTicketState extends State<_NewTicket> {
  final _form = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _body = TextEditingController();
  late String? _priority = widget.options.strings('priorities').firstOrNull;
  String? _project, _client;
  bool _busy = false;
  J? _twin;

  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send({bool force = false}) async {
    if (!_form.currentState!.validate() || _priority == null) return;
    setState(() => _busy = true);
    try {
      final r = await context.hub.portal.openTicket(
        subject: _subject.text.trim(),
        body: _body.text.trim(),
        priority: _priority!,
        project: _project,
        client: _client,
        force: force,
      );
      if (!mounted) return;
      lynToast(context, context.l.ticketsSent);
      Navigator.pop(context, r.o('ticket').str('id'));
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.details['reason'] == 'duplicate_ticket') {
        setState(
          () => _twin = J(e.details.cast<String, dynamic>()).o('duplicate'),
        );
      } else {
        lynToast(context, describeError(context, e), error: true);
      }
    } on NetworkException catch (e) {
      if (mounted) lynToast(context, describeError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _pick(
    String label,
    List<J> items,
    String? value,
    ValueChanged<String?> onChanged,
    String none,
  ) => Padding(
    padding: const EdgeInsets.only(top: Gap.m),
    child: DropdownButtonFormField<String?>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        DropdownMenuItem(child: Text(none)),
        for (final i in items)
          DropdownMenuItem(value: i.str('id'), child: Text(i.str('name'))),
      ],
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final o = widget.options;
    final twin = _twin;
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
                Text(l.ticketsNew, style: context.text.titleLarge),
                const SizedBox(height: Gap.l),
                TextFormField(
                  controller: _subject,
                  autofocus: true,
                  decoration: InputDecoration(labelText: l.ticketsSubject),
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? l.fieldRequired(l.ticketsSubject)
                      : null,
                ),
                const SizedBox(height: Gap.m),
                TextFormField(
                  controller: _body,
                  minLines: 4,
                  maxLines: 10,
                  inputFormatters: const [ServerLimit(5000)],
                  buildCounter: limitCounter(_body, 5000),
                  decoration: InputDecoration(labelText: l.ticketsBody),
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? l.fieldRequired(l.ticketsBody)
                      : null,
                ),
                const SizedBox(height: Gap.s),
                Text(l.ticketsPriority, style: context.text.bodySmall),
                const SizedBox(height: Gap.s),
                Wrap(
                  spacing: Gap.s,
                  children: [
                    for (final p in o.strings('priorities'))
                      ChoiceChip(
                        label: Text(p),
                        selected: _priority == p,
                        onSelected: (_) => setState(() => _priority = p),
                      ),
                  ],
                ),
                if (o.l('projects').isNotEmpty)
                  _pick(
                    l.ticketsProject,
                    o.l('projects'),
                    _project,
                    (v) => _project = v,
                    l.ticketsNoProject,
                  ),
                if (o.l('clients').length > 1)
                  _pick(
                    l.ticketsClient,
                    o.l('clients'),
                    _client,
                    (v) => _client = v,
                    '—',
                  ),
                if (twin != null) ...[
                  const SizedBox(height: Gap.l),
                  Panel(
                    tone: Tone.warn,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l.ticketsDuplicate,
                          style: context.text.titleSmall,
                        ),
                        Text(twin.str('subject')),
                        const SizedBox(height: Gap.m),
                        OutlinedButton(
                          onPressed: () =>
                              Navigator.pop(context, twin.str('id')),
                          child: Text(l.ticketsOpenExisting),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: Gap.xl),
                FilledButton(
                  onPressed: _busy ? null : () => _send(force: twin != null),
                  child: Text(
                    twin == null ? l.actionSend : l.ticketsSendAnyway,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key, required this.id});

  final String id;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final _view = GlobalKey<LoadViewState<J>>();

  /// لا يُرد على تذكرة سُحبت.
  bool _here = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.ticketsTitle)),
      body: Column(
        children: [
          Expanded(
            child: LoadView<J>(
              key: _view,
              load: () => context.hub.portal.ticket(widget.id),
              onShown: (d) => setState(() => _here = d != null),
              builder: (context, d, _) {
                final t = d.o('ticket');
                return LynList(
                  children: [
                    HueHero(
                      hue: t.b('done') ? Hue.graphite : Hue.sky,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HueText(
                            [
                              t.str('status'),
                              t.str('priority'),
                              t.str('project_name'),
                            ].where((s) => s.isNotEmpty).join(' · '),
                            context.text.bodySmall,
                          ),
                          HueText(t.str('subject'), context.text.headlineSmall),
                        ],
                      ),
                    ),
                    if (t.s('body') != null) ...[
                      const SizedBox(height: Gap.l),
                      Text(
                        t.str('body'),
                        style: context.text.bodyLarge!.copyWith(height: 1.8),
                      ),
                    ],
                    if (d.l('replies').isNotEmpty)
                      SectionHead(
                        l.ticketsReplies,
                        count: d.l('replies').length,
                      ),
                    for (final r in d.l('replies')) _Reply(r),
                  ],
                );
              },
            ),
          ),
          if (_here)
            Composer(
              hint: l.ticketsReply,
              onSend: (body) async {
                final ok = await lynRun(
                  context,
                  () => context.hub.portal.replyTicket(widget.id, body),
                );
                if (ok) await _view.currentState?.reload();
                return ok;
              },
            ),
        ],
      ),
    );
  }
}

class _Reply extends StatelessWidget {
  const _Reply(this.r);

  final J r;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Gap.m),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LynAvatar(r.o('user').str('name')),
        const SizedBox(width: Gap.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${r.b('mine') ? context.l.messageYou : r.o('user').str('name')}'
                ' · ${context.ago(r.at('created_at'))}',
                style: context.text.bodySmall,
              ),
              Text(r.str('body'), style: context.text.bodyLarge),
            ],
          ),
        ),
      ],
    ),
  );
}
