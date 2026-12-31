/// جلسة التتبع (§71 §72) — جمع النقاط وإرسالها دفعات لا تضيع ولا تتكرر.
///
/// الدفعة تتجمد عند أول إرسال بمفتاحها ونقاطها، وتبقى حتى يؤكدها الخادم؛
/// والإرسال واحد في كل لحظة. ولكل نقطة معرّف فريد (`op`): الخادم يهمل ما لا
/// يحمله، والجلسة القائمة لليوم تعود نفسها عند البدء ثانية فلا يصطدم ترقيمان.
///
/// الموقع في الذاكرة وحدها: إغلاق التطبيق يُسقط ما لم يُرسل ولا يهبط القرص.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/api_exception.dart';
import 'location_source.dart';
import 'tracking_repository.dart';

class TrackingSession extends ChangeNotifier {
  TrackingSession({
    required this.repo,
    required this.location,
    this.interval = const Duration(seconds: 30),
  });

  final TrackingRepository repo;
  final LocationSource location;
  final Duration interval;

  static const _flushAt = 20;
  static const _batchMax = 100;

  final List<TrackPoint> _queue = [];
  ({String key, List<TrackPoint> points})? _batch;
  StreamSubscription<LocationFix>? _positions;
  Timer? _timer;
  Future<void>? _sending;
  String _run = '';
  int _seq = 0;

  String? _id;
  bool get active => _id != null;

  DateTime? since;

  /// ما ثبّته الخادم فعلاً — لا ما أُرسل.
  int saved = 0;
  int get pending => _queue.length + (_batch?.points.length ?? 0);

  /// يُجمع الموقع الآن. يتوقف بمغادرة الشاشة وبطلب الإنهاء.
  bool get collecting => _positions != null;

  /// آخر قراءة فشلت (خدمة الموقع مطفأة مثلاً).
  bool signalLost = false;

  /// أنهاها الخادم أو غيره: لا تُقبل نقاطها.
  bool closedByServer = false;

  /// `false` ⇒ إذن الموقع مرفوض، ولم تبدأ جلسة.
  Future<bool> start() async {
    if (active) return true;
    final session = repo.api.session, epoch = session.epoch;
    if (!await location.ensurePermission()) return false;
    if (session.epoch != epoch) throw ApiException.sessionGone();
    final id = await repo.start();
    if (id.isEmpty) {
      throw ApiException(code: ApiErrorCode.unknown, httpStatus: 0);
    }
    _reset();
    _id = id;
    _run = const Uuid().v4();
    since = DateTime.now();
    resume();
    return true;
  }

  /// الشاشة ظاهرة ⇒ الجمع يعمل. جلسة طُلب إنهاؤها لا تُستأنف.
  void resume() {
    if (!active || _ending || _timer != null) return;
    _listen();
    _timer = Timer.periodic(interval, (_) {
      if (_positions == null) _listen();
      unawaited(_quietFlush());
    });
    notifyListeners();
  }

  /// مغادرة الشاشة: لا جمع خفياً — وما جُمع يُرسل.
  void pause() {
    _stop();
    if (active) unawaited(_quietFlush());
  }

  void _listen() {
    _positions = location.positions().listen(
      _onFix,
      onError: (Object _) {
        signalLost = true;
        notifyListeners();
      },
      onDone: () => _positions = null, // المؤقت يعيد الاشتراك
    );
  }

  void _stop() {
    unawaited(_positions?.cancel());
    _positions = null;
    _timer?.cancel();
    _timer = null;
  }

  void _onFix(LocationFix f) {
    signalLost = false;
    final seq = _seq++;
    _queue.add(
      TrackPoint(
        lat: f.lat,
        lng: f.lng,
        at: f.at,
        accuracy: f.accuracy,
        op: '$_run-$seq',
      ),
    );
    if (_queue.length >= _flushAt) unawaited(_quietFlush());
    notifyListeners();
  }

  Future<void> _quietFlush() async {
    try {
      await flush();
    } on Object {
      // الدفعة باقية بمفتاحها للمحاولة القادمة (§118).
    }
  }

  /// يرسل كل المعلق. نداءان معاً = إرسال واحد.
  Future<void> flush() =>
      _sending ??= _drain().whenComplete(() => _sending = null);

  Future<void> _drain() async {
    final id = _id;
    while (id != null && _id == id) {
      final batch = _batch ??= _cut();
      if (batch == null) return;
      final TrackAck ack;
      try {
        ack = await repo.sendPoints(
          id,
          batch.points,
          idempotencyKey: batch.key,
        );
      } on ApiException catch (e) {
        if (e.code != ApiErrorCode.resourceNotFound || _id != id) rethrow;
        _close();
        return;
      }
      if (_id != id) return; // خروج أثناء الإرسال
      if (ack.sessionClosed) {
        _close();
        return;
      }
      _batch = null;
      saved += ack.saved;
      notifyListeners();
    }
  }

  ({String key, List<TrackPoint> points})? _cut() {
    if (_queue.isEmpty) return null;
    final n = _queue.length < _batchMax ? _queue.length : _batchMax;
    final points = _queue.sublist(0, n);
    _queue.removeRange(0, n);
    return (key: const Uuid().v4(), points: points);
  }

  bool _ending = false;

  /// الجمع يتوقف فوراً. فشل الإرسال يبقي الجلسة ونقاطها ليُعاد الإنهاء؛
  /// و[discard] إنهاء بلا المعلق، بقرار صاحبه.
  Future<void> end({bool discard = false}) async {
    final id = _id;
    if (id == null) return;
    _ending = true;
    _stop();
    notifyListeners();
    if (!discard) {
      await flush();
      // دفعة جارية قبل الإيقاف قد تنتهي وفي الصف ما جُمع أثناءها.
      if (_id == id && pending > 0) await flush();
    }
    if (_id != id) return;
    try {
      await repo.end(id);
    } on ApiException catch (e) {
      if (e.code != ApiErrorCode.resourceNotFound) rethrow;
    }
    if (_id != id) return;
    _reset();
    notifyListeners();
  }

  void _close() {
    _reset();
    closedByServer = true;
    notifyListeners();
  }

  /// الخروج من الحساب: محاولة إنهاء واحدة قصيرة، ثم لا أثر.
  Future<void> abandon() async {
    final id = _id;
    if (active) {
      try {
        await end().timeout(const Duration(seconds: 5));
      } on Object {
        // الخادم يغلق جلسة اليوم — ولا يبقى على الجهاز شيء.
      }
    }
    if (_id == id) forget();
  }

  /// يرسل ما جُمع إن أمكن، والتتبع كما هو.
  Future<void> settle() =>
      _quietFlush().timeout(const Duration(seconds: 5), onTimeout: () {});

  void forget() {
    _reset();
    notifyListeners();
  }

  void _reset() {
    _stop();
    _id = null;
    _queue.clear();
    _batch = null;
    _seq = 0;
    _ending = false;
    since = null;
    saved = 0;
    signalLost = false;
    closedByServer = false;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
