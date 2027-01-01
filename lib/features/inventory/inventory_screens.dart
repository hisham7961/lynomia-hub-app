/// الجرد — جلسات، ثم محطة مسح: عداد يمتلئ، زر مسح واحد كبير، وآخر ما مُسح
/// بحكمه من الخادم. الحكم (موجود/مفقود/انتقل) لا يُشتق محلياً.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../scanner/scanner_screen.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.inventoryTitle)),
      body: LoadView<J>(
        load: context.hub.inventory.sessions,
        builder: (context, d, reload) {
          Future<void> start() async {
            if (!await lynConfirm(
                  context,
                  title: l.inventoryStart,
                  body: l.inventoryStartBody,
                  action: l.inventoryStart,
                  cancel: l.actionCancel,
                ) ||
                !context.mounted) {
              return;
            }
            String? id;
            if (await lynRun(context, () async {
                  final r = await context.hub.inventory.freeze();
                  id = r.o('session').s('id');
                }) &&
                id != null &&
                context.mounted) {
              await context.push('/inventory/$id');
            }
            await reload();
          }

          final all = d.l('sessions');
          final can = !d.has('can') || d.o('can').b('freeze');
          return LynList(
            children: [
              if (can)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.l),
                  child: FilledButton.icon(
                    onPressed: start,
                    icon: const Icon(LynIcons.plus, size: 18),
                    label: Text(l.inventoryStart),
                  ),
                ),
              if (all.isEmpty) EmptyView(message: l.inventoryEmpty),
              for (final s in all)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.m),
                  child: s.b('open')
                      ? SignalBlock(
                          onTap: () async {
                            await context.push('/inventory/${s.str('id')}');
                            await reload();
                          },
                          child: _head(context, s),
                        )
                      : Panel(
                          onTap: () =>
                              context.push('/inventory/${s.str('id')}'),
                          child: _head(context, s),
                        ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _head(BuildContext context, J s) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HueText(
          s.b('open') ? l.inventoryLive : s.str('status'),
          context.text.labelMedium,
        ),
        HueText(
          s.at('created_at') == null ? '' : context.date(s.at('created_at')!),
          context.text.titleLarge,
        ),
        HueText(
          [
            l.inventoryCounts(s.i('items_count'), s.i('scans_count')),
            if (s.o('by').s('name') != null)
              l.inventoryBy(s.o('by').str('name')),
          ].join(' · '),
          context.text.bodySmall,
        ),
      ],
    );
  }
}

class InventorySessionScreen extends StatefulWidget {
  const InventorySessionScreen({super.key, required this.id});

  final String id;

  @override
  State<InventorySessionScreen> createState() => _InventorySessionState();
}

class _InventorySessionState extends State<InventorySessionScreen> {
  final _view = GlobalKey<LoadViewState<J>>();
  final List<J> _more = [];
  int _page = 1;
  J? _last;

  Future<J> _load() {
    _more.clear();
    _page = 1;
    return context.hub.inventory.session(widget.id);
  }

  Future<void> _scan({required bool camera}) async {
    final l = context.l;
    final code = camera
        ? await Navigator.of(context).push<String>(
            MaterialPageRoute(builder: (_) => const ScannerScreen(pick: true)),
          )
        : await lynPrompt(
            context,
            title: l.inventoryEnterCode,
            label: l.inventoryCode,
            action: l.inventoryScan,
          );
    if (code == null || code.trim().isEmpty || !mounted) return;
    if (await lynRun(context, () async {
      final r = await context.hub.inventory.scan(widget.id, code.trim());
      if (mounted) setState(() => _last = r.has('result_key') ? r : null);
    })) {
      await _view.currentState?.reload();
    }
  }

  Future<void> _step(
    String title,
    String? body,
    Future<J> Function() op,
  ) async {
    if (body != null &&
        !await lynConfirm(
          context,
          title: title,
          body: body,
          action: title,
          cancel: context.l.actionCancel,
          danger: true,
        )) {
      return;
    }
    if (mounted && await lynRun(context, op, done: title)) {
      await _view.currentState?.reload(acted: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.inventoryTitle)),
      body: LoadView<J>(
        key: _view,
        load: _load,
        builder: (context, d, _) => _body(context, d),
      ),
    );
  }

  Widget _body(BuildContext context, J d) {
    final l = context.l;
    final s = d.o('session');
    final counts = s.o('counts');
    final can = d.o('can');
    final total = s.i('total');
    final found = counts.i('موجود');
    final items = [...d.l('items'), ..._more];
    final result = _last?.str('result_key');
    return LynList(
      children: [
        HueHero(
          hue: Hue.amber,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HueText(
                l.inventoryProgress(found, total),
                context.text.headlineSmall,
              ),
              const SizedBox(height: Gap.m),
              Meter(total == 0 ? 0 : found / total, hue: Hue.amber, height: 12),
              const SizedBox(height: Gap.m),
              Wrap(
                spacing: Gap.l,
                runSpacing: Gap.s,
                children: [
                  for (final e in counts.m.entries)
                    if ((e.value as num? ?? 0) > 0)
                      HueText('${e.key} ${e.value}', context.text.bodySmall),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.l),
        if (can.b('scan'))
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    backgroundColor: context.lyn.hot,
                    foregroundColor: context.lyn.onHot,
                  ),
                  onPressed: () => _scan(camera: true),
                  icon: const Icon(LynIcons.scanLine),
                  label: Text(l.inventoryScan),
                ),
              ),
              const SizedBox(width: Gap.s),
              IconButton.filledTonal(
                constraints: const BoxConstraints.tightFor(
                  width: 64,
                  height: 64,
                ),
                tooltip: l.inventoryEnterCode,
                onPressed: () => _scan(camera: false),
                icon: const Icon(LynIcons.hash),
              ),
            ],
          ),
        if (_last != null)
          Padding(
            padding: const EdgeInsets.only(top: Gap.m),
            child: NoticeBar(
              [
                _last!.str('message'),
                _last!.o('asset').str('name'),
              ].where((x) => x.isNotEmpty).join(' · '),
              tone: result == 'known'
                  ? Tone.ok
                  : result == 'unexpected'
                  ? Tone.warn
                  : Tone.bad,
              icon: LynIcons.scanLine,
            ),
          ),
        if (d.l('scans').isNotEmpty) ...[
          SectionHead(l.inventoryScans),
          Panel.rows([
            for (final x in d.l('scans').take(5))
              LynRow(
                title: x.str('code'),
                subtitle: [
                  x.o('by').str('name'),
                  context.ago(x.at('at')),
                ].where((t) => t.isNotEmpty).join(' · '),
                trailing: StatusPill(x.str('result')),
              ),
          ]),
        ],
        SectionHead(l.inventoryItems, count: d.i('items_total')),
        Panel.rows([
          for (final x in items)
            LynRow(
              leading: Lamp(on: x.str('verdict') == 'موجود', hue: Hue.amber),
              title: x.str('name'),
              subtitle: [
                x.str('code'),
                x.str('type'),
              ].where((t) => t.isNotEmpty).join(' · '),
              trailing: StatusPill(x.str('verdict')),
              onTap: () => context.push('/r/assets/${x.str('asset_id')}'),
            ),
        ]),
        if (_page < d.i('last_page'))
          TextButton(
            onPressed: () => lynRun(context, () async {
              final next = await context.hub.inventory.session(
                widget.id,
                page: _page + 1,
              );
              if (mounted) {
                setState(() {
                  _page += 1;
                  _more.addAll(next.l('items'));
                });
              }
            }),
            child: Text(l.loadMore),
          ),
        const SizedBox(height: Gap.l),
        if (can.b('reconcile'))
          OutlinedButton(
            onPressed: () => _step(
              l.inventoryReconcile,
              null,
              () => context.hub.inventory.reconcile(widget.id),
            ),
            child: Text(l.inventoryReconcile),
          ),
        if (can.b('close'))
          TextButton(
            style: TextButton.styleFrom(foregroundColor: context.lyn.bad),
            onPressed: () => _step(
              l.inventoryClose,
              l.inventoryCloseBody,
              () => context.hub.inventory.close(widget.id),
            ),
            child: Text(l.inventoryClose),
          ),
      ],
    );
  }
}
