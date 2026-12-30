/// التتبع الميداني (§71 §72) — بدء صريح بموافقة، جلسة ظاهرة بمؤشر دائم،
/// دفعات نقاط، إنهاء صريح. لا جمع موقع خارج الجلسة النشطة.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import 'tracking_repository.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  bool _consented = false;
  bool _busy = false;
  String? _sessionId;
  StreamSubscription<Position>? _positions;
  final List<TrackPoint> _pending = [];
  Timer? _flushTimer;
  int _sent = 0;
  int _seq = 0;
  DateTime? _since;

  bool get active => _sessionId != null;

  @override
  void dispose() {
    // مغادرة الشاشة لا تبقي جمعاً خفياً — الاشتراك يلغى (الجلسة الخادمية
    // تنتهي بمهلتها إن لم تُنهَ صراحة).
    _positions?.cancel();
    _flushTimer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final l = context.l;
    setState(() => _busy = true);
    final c = context.hub;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          lynToast(context, l.trackingPermissionDenied, error: true);
        }
        return;
      }
      final sessionId = await c.tracking.start();
      if (!mounted) return;
      setState(() {
        _sessionId = sessionId;
        _since = DateTime.now();
        _sent = 0;
        _seq = 0;
      });
      _positions = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 15,
        ),
      ).listen(_onPosition);
      _flushTimer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => _flush(),
      );
    } on Object catch (e) {
      if (mounted) {
        lynToast(context, describeError(context, e), error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onPosition(Position p) {
    _pending.add(
      TrackPoint(
        lat: p.latitude,
        lng: p.longitude,
        at: p.timestamp,
        accuracy: p.accuracy,
        seq: _seq++,
      ),
    );
    if (_pending.length >= 20) _flush();
    if (mounted) setState(() {});
  }

  /// إرسال واحد في كل لحظة: دفعتان متداخلتان ترسلان النقاط نفسها مرتين.
  Future<void>? _sending;
  Future<void> _flush() => _sending ??= _send().whenComplete(() {
    _sending = null;
    // ما وصل أثناء الإرسال وبلغ دفعة لا ينتظر المؤقت.
    if (_lastOk && _pending.length >= 20 && mounted) unawaited(_flush());
  });

  /// دفعة لم يُعرف مصيرها تُعاد كما هي بمفتاحها — لا تكبر فتصير دفعة أخرى (§58).
  ({List<TrackPoint> points, String key})? _batch;
  bool _lastOk = true;

  Future<void> _send() async {
    final id = _sessionId;
    if (id == null || _pending.isEmpty) return;
    final (:points, :key) = _batch ??= (
      points: List<TrackPoint>.from(_pending),
      key: const Uuid().v4(),
    );
    try {
      await context.hub.tracking.sendPoints(id, points, idempotencyKey: key);
      _pending.removeRange(0, points.length);
      _sent += points.length;
      _batch = null;
      _lastOk = true;
      if (mounted) setState(() {});
    } on Object {
      _lastOk = false;
      // فشل قابل للاسترداد — الدفعة تبقى للمحاولة القادمة (§118).
    }
  }

  Future<void> _end() async {
    final id = _sessionId;
    if (id == null) return;
    final tracking = context.hub.tracking;
    setState(() => _busy = true);
    await _positions?.cancel();
    _flushTimer?.cancel();
    try {
      // الجارية ثم ما بقي بعدها.
      await _flush();
      while (_lastOk && _pending.isNotEmpty) {
        await _flush();
      }
      await tracking.end(id);
    } on Object catch (e) {
      if (mounted) {
        lynToast(context, describeError(context, e), error: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _sessionId = null;
          _busy = false;
          _pending.clear();
          _batch = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.trackingTitle)),
      body: LynList(
        children: [
          if (active) ...[
            // الجلسة ظاهرة دائماً أثناء نشاطها (§71 §72) — لوح كامل لا سطر.
            HueHero(
              hue: Hue.sky,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Lamp(on: true, hue: Hue.sky, size: 14),
                      const SizedBox(width: Gap.s),
                      Expanded(
                        child: HueText(
                          l.trackingActive,
                          context.text.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.xl),
                  HueText('$_sent', context.text.displayLarge),
                  HueText(l.trackingSentLabel, context.text.titleSmall),
                  const SizedBox(height: Gap.l),
                  HueText(
                    [
                      if (_since != null)
                        l.trackingSince(context.clock(_since!)),
                      '${l.trackingPending}: ${_pending.length}',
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
    );
  }
}
