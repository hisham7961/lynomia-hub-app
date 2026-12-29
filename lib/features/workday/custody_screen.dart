/// عهدتي ووثائقي — الأجهزة بطاقات أصول برمزها، وما ينتظر إقرار الاستلام أولاً؛
/// ووثائق ملفي تُفتح على الجهاز عبر مشاركة النظام لا بنسخة دائمة.
library;

import 'package:flutter/material.dart';

import '../../core/api/json.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../files/file_opener.dart';

typedef _Mine = ({J custody, List<J> docs});

class CustodyScreen extends StatelessWidget {
  const CustodyScreen({super.key});

  Future<_Mine> _load(BuildContext context) async {
    final w = context.hub.work;
    final docs = w.documents().then(
      (d) => d.l('items'),
      onError: (Object _) => const <J>[],
    );
    return (custody: await w.custody(), docs: await docs);
  }

  static IconData _icon(String type) =>
      type.contains('هاتف') || type.contains('جوال')
      ? LynIcons.smartphone
      : type.contains('لابتوب') || type.contains('حاسب')
      ? LynIcons.laptop
      : type.contains('شاشة')
      ? LynIcons.monitor
      : LynIcons.package;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.custodyTitle)),
      body: LoadView<_Mine>(
        load: () => _load(context),
        builder: (context, d, reload) {
          final pending = d.custody.l('pending_receipts');
          return LynList(
            children: [
              if (pending.isNotEmpty)
                SignalBlock(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HueText(
                        '${l.custodyPending} · ${pending.length}',
                        context.text.titleMedium,
                      ),
                      for (final p in pending)
                        Padding(
                          padding: const EdgeInsets.only(top: Gap.m),
                          child: Row(
                            children: [
                              Expanded(
                                child: HueText(
                                  p.str('title'),
                                  context.text.titleSmall,
                                  lines: 2,
                                ),
                              ),
                              const SizedBox(width: Gap.s),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: context.lyn.onHot,
                                  foregroundColor: context.lyn.hot,
                                ),
                                onPressed: () async {
                                  if (await lynRun(
                                    context,
                                    () => context.hub.work.ack(
                                      p.str('module'),
                                      p.str('id'),
                                    ),
                                    done: l.custodyAcked,
                                  )) {
                                    await reload();
                                  }
                                },
                                child: Text(l.custodyAck),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              SectionHead(l.custodyAssets, count: d.custody.l('assets').length),
              if (d.custody.l('assets').isEmpty)
                EmptyView(message: l.custodyEmpty)
              else
                AutoGrid(
                  children: [
                    for (final a in d.custody.l('assets'))
                      _AssetTag(a, icon: _icon(a.str('type'))),
                  ],
                ),
              SectionHead(l.custodyDocs, count: d.docs.length),
              if (d.docs.isEmpty)
                Text(
                  l.custodyDocsEmpty,
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall,
                )
              else
                Panel.rows([for (final f in d.docs) _Doc(f)]),
            ],
          );
        },
      ),
    );
  }
}

/// بطاقة أصل كوسمه الفعلي: ثقب، رمز كبير، ثم ما كُتب عليه.
class _AssetTag extends StatelessWidget {
  const _AssetTag(this.a, {required this.icon});

  final J a;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Panel(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(icon: icon, hue: Hue.amber, size: 56),
        const SizedBox(width: Gap.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (a.s('code') != null)
                Text(
                  a.str('code'),
                  textDirection: TextDirection.ltr,
                  style: context.text.titleMedium,
                ),
              Text(
                a.str('name'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium,
              ),
              Text(
                [
                  a.str('type'),
                  a.str('serial'),
                  a.o('station').str('name'),
                ].where((s) => s.isNotEmpty).join(' · '),
                style: context.text.bodySmall,
              ),
              if (a.s('status') != null) ...[
                const SizedBox(height: Gap.s),
                StatusPill(a.str('status')),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _Doc extends StatelessWidget {
  const _Doc(this.f);

  final J f;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final days = f.m['days'];
    return LynRow(
      icon: LynIcons.fileText,
      hue: Hue.graphite,
      title: f.str('label'),
      subtitle: [
        f.str('doc_no'),
        if (days is num) context.days(days.toInt()),
        if (f.b('infected')) l.filesInfected,
      ].where((s) => s.isNotEmpty).join(' · '),
      trailing: Icon(
        f.b('infected') ? LynIcons.ban : LynIcons.download,
        size: 18,
        color: context.lyn.ink3,
      ),
      onTap: f.b('infected')
          ? null
          : () => openBytes(
              context,
              name: f.str('name'),
              load: () => context.hub.work.document(f.str('id')),
            ),
    );
  }
}
