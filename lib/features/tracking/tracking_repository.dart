/// التتبع الميداني (§71 §72) — صريح، ظاهر، بموافقة، وينتهي بإنهائه.
///
/// لا جمع موقع خارج جلسة نشطة بدأها المستخدم؛ دفعات النقاط idempotent.
library;

import '../../core/api/api_client.dart';

class TrackPoint {
  const TrackPoint({
    required this.lat,
    required this.lng,
    required this.at,
    this.accuracy,
    required this.op,
  });

  final double lat;
  final double lng;
  final DateTime at;
  final double? accuracy;

  /// معرّف النقطة: الخادم يمنع تكراره في الجلسة، ويهمل نقطة بلا معرّف.
  final String op;

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lng': lng,
    'op': op,
    'at': at.toUtc().toIso8601String(),
    if (accuracy != null) 'accuracy': accuracy,
  };
}

/// رد الدفعة: ما ثُبت منها، وهل ما زالت الجلسة تقبل نقاطاً.
class TrackAck {
  const TrackAck({required this.saved, this.sessionClosed = false});

  final int saved;
  final bool sessionClosed;
}

class TrackingRepository {
  TrackingRepository(this.api);

  final ApiClient api;

  /// البدء يفرض الموافقة الصريحة خادمياً (`consent=true`).
  Future<String> start({Map<String, dynamic> extra = const {}}) async {
    final data = await api.sendData(
      'POST',
      'tracking/start',
      body: {'consent': true, ...extra},
    );
    return (data['session'] ?? data['id'])?.toString() ?? '';
  }

  /// دفعة نقاط — مفتاح idempotency ثابت للدفعة الواحدة عبر إعادة المحاولة.
  Future<TrackAck> sendPoints(
    String sessionId,
    List<TrackPoint> points, {
    required String idempotencyKey,
  }) async {
    final d = await api.sendData(
      'POST',
      'tracking/$sessionId/points',
      body: {'points': points.map((p) => p.toJson()).toList()},
      idempotencyKey: idempotencyKey,
    );
    return TrackAck(
      saved: (d['saved'] as num?)?.toInt() ?? 0,
      // `reason` يأتي وحده حين تكون الجلسة غير نشطة.
      sessionClosed: d['reason'] != null,
    );
  }

  Future<void> end(String sessionId) =>
      api.sendData('POST', 'tracking/$sessionId/end');
}
