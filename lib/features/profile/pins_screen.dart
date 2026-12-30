/// المثبتات (§80) — ما يصل إليه صاحب الحساب بلمسة من الرئيسية. القائمة والسقف
/// من `GET prefs`، والتبديل `POST prefs/pin`؛ والعرض يعاد من رد الخادم.
library;

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../modules/faces.g.dart';
import 'prefs_repository.dart';

class PinsScreen extends StatefulWidget {
  const PinsScreen({super.key});

  @override
  State<PinsScreen> createState() => _PinsScreenState();
}

class _PinsScreenState extends State<PinsScreen> {
  String _filter = '';
  bool _busy = false;

  Future<void> _toggle(PinTarget t, Future<void> Function() reload) async {
    if (_busy) return;
    setState(() => _busy = true);
    // مفتاح للنقرة الواحدة: إعادة المحاولة العابرة لا تعكس التثبيت (§58).
    final key = const Uuid().v4();
    final repo = context.hub.serverPrefs;
    if (await lynRun(
      context,
      () => repo.togglePin(t.token, idempotencyKey: key),
    )) {
      await reload();
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.pinsTitle)),
      body: LoadView<ServerPrefs>(
        load: () => context.hub.serverPrefs.fetch(),
        emptyWhen: (p) => p.pinTargets.isEmpty,
        emptyMessage: l.stateEmpty,
        builder: (context, p, reload) {
          final q = _filter.trim().toLowerCase();
          final targets = [
            for (final t in p.pinTargets)
              if (t.label.toLowerCase().contains(q)) t,
          ];
          final full = p.pinned.length >= p.pinMax;
          return LynList(
            children: [
              Text(l.pinsHint, style: context.text.bodyMedium),
              const SizedBox(height: Gap.xs),
              Text(
                l.pinsCount(p.pinned.length, p.pinMax),
                style: context.text.bodySmall,
              ),
              const SizedBox(height: Gap.l),
              TextField(
                decoration: InputDecoration(
                  labelText: l.pinsFilter,
                  prefixIcon: const Icon(LynIcons.search, size: 20),
                ),
                onChanged: (v) => setState(() => _filter = v),
              ),
              const SizedBox(height: Gap.m),
              if (targets.isEmpty)
                EmptyView(message: l.stateEmpty)
              else
                Panel.rows([
                  for (final t in targets)
                    LynRow(
                      key: Key('pin-${t.token}'),
                      icon: LynIcons.pin,
                      hue: t.pinned ? kModuleHues[t.module] : null,
                      title: t.label,
                      trailing: Switch(
                        value: t.pinned,
                        onChanged: _busy || (full && !t.pinned)
                            ? null
                            : (_) => _toggle(t, reload),
                      ),
                    ),
                ]),
            ],
          );
        },
      ),
    );
  }
}
