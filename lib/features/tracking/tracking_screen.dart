/// التتبع الميداني (§71 §72) — بدء صريح بموافقة، جلسة ظاهرة بمؤشر دائم،
/// دفعات نقاط، إنهاء صريح. لا جمع موقع خارج الجلسة النشطة.
library;

import 'package:flutter/material.dart';

import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'tracking_session.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  late final TrackingSession _session = context.hub.trackingSession;
  bool _consented = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _session.resume();
  }

  @override
  void dispose() {
    // مغادرة الشاشة توقف الجمع: المؤشر الظاهر هنا وحده (§71).
    _session.pause();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    var allowed = true;
    await lynRun(context, () async => allowed = await _session.start());
    if (!mounted) return;
    setState(() {
      _busy = false;
      _consented = false; // موافقة لكل جلسة
    });
    if (!allowed) {
      lynToast(context, context.l.trackingPermissionDenied, error: true);
    }
  }

  Future<void> _end() async {
    final l = context.l;
    setState(() => _busy = true);
    var ok = await lynRun(context, _session.end);
    if (!mounted) return;
    // تعذر الإرسال: النقاط باقية، وتركها قرار صاحبها لا صمت.
    if (!ok && _session.pending > 0) {
      final drop = await lynConfirm(
        context,
        title: l.trackingUnsentTitle(_session.pending),
        body: l.trackingUnsentBody,
        action: l.trackingEndWithout,
        cancel: l.trackingKeep,
        danger: true,
      );
      if (!mounted) return;
      if (drop) ok = await lynRun(context, () => _session.end(discard: true));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) lynToast(context, l.trackingEnded);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ListenableBuilder(
      listenable: _session,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(l.trackingTitle)),
        body: LynList(
          children: [
            if (_session.closedByServer) ...[
              NoticeBar(l.trackingClosed, tone: Tone.warn),
              const SizedBox(height: Gap.l),
            ],
            if (_session.active) ...[
              if (_session.signalLost) ...[
                NoticeBar(
                  l.trackingNoSignal,
                  tone: Tone.warn,
                  icon: LynIcons.mapPin,
                ),
                const SizedBox(height: Gap.l),
              ],
              // الجلسة ظاهرة دائماً أثناء نشاطها (§71 §72) — لوح كامل لا سطر.
              HueHero(
                hue: Hue.sky,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Lamp(on: _session.collecting, hue: Hue.sky, size: 14),
                        const SizedBox(width: Gap.s),
                        Expanded(
                          child: HueText(
                            _session.collecting
                                ? l.trackingActive
                                : l.trackingStopped,
                            context.text.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Gap.xl),
                    HueText('${_session.saved}', context.text.displayLarge),
                    HueText(l.trackingSentLabel, context.text.titleSmall),
                    const SizedBox(height: Gap.l),
                    HueText(
                      [
                        if (_session.since case final at?)
                          l.trackingSince(context.clock(at)),
                        '${l.trackingPending}: ${_session.pending}',
                      ].join(' · '),
                      context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.l),
              FilledButton.icon(
                onPressed: _busy ? null : _end,
                icon: const Icon(LynIcons.pause),
                label: Text(l.trackingEnd),
              ),
            ] else ...[
              const SizedBox(height: Gap.xl),
              Center(
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.lyn.wash(Hue.sky),
                  ),
                  child: Icon(
                    LynIcons.mapPin,
                    size: 56,
                    color: context.lyn.hue(Hue.sky).ink,
                  ),
                ),
              ),
              const SizedBox(height: Gap.xl),
              Text(
                l.trackingIntro,
                textAlign: TextAlign.center,
                style: context.text.headlineSmall,
              ),
              const SizedBox(height: Gap.s),
              Text(
                l.trackingIntroBody,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: Gap.xl),
              // موافقة صريحة قبل أي بدء (§71).
              Panel(
                padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                child: CheckboxListTile(
                  value: _consented,
                  onChanged: (v) => setState(() => _consented = v ?? false),
                  title: Text(l.trackingConsent),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              const SizedBox(height: Gap.l),
              FilledButton.icon(
                onPressed: _consented && !_busy ? _start : null,
                icon: const Icon(LynIcons.play),
                label: Text(l.trackingStart),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
