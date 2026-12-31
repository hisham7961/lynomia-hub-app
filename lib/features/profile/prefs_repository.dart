/// تفضيلات الخادم (§79 §80) — كتم الإشعارات والمثبتات عبر العقد، لا محلياً.
library;

import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';
import '../../core/api/json.dart';

class MuteableKind {
  const MuteableKind({
    required this.key,
    required this.label,
    required this.muted,
  });

  factory MuteableKind.fromJson(Map<String, dynamic> j) => MuteableKind(
    key: j['key']?.toString() ?? '',
    label: j['label']?.toString() ?? '',
    muted: j['muted'] == true,
  );

  final String key;
  final String label;
  final bool muted;
}

class PinTarget {
  const PinTarget({
    required this.token,
    required this.label,
    required this.pinned,
    this.module,
  });

  factory PinTarget.fromJson(Map<String, dynamic> j) => PinTarget(
    token: j['token']?.toString() ?? '',
    label: j['label']?.toString() ?? '',
    pinned: j['pinned'] == true,
    module: j['module']?.toString(),
  );

  final String token;
  final String label;
  final bool pinned;
  final String? module;
}

class ServerPrefs {
  const ServerPrefs({
    required this.muted,
    required this.muteable,
    required this.pinned,
    required this.pinTargets,
    required this.pinMax,
    this.channels = const [],
    this.types = const [],
    this.quiet,
  });

  factory ServerPrefs.fromJson(Map<String, dynamic> j) {
    final notify = (j['notify'] as Map?)?.cast<String, dynamic>() ?? const {};
    final pins = (j['pins'] as Map?)?.cast<String, dynamic>() ?? const {};
    List<PinTarget> targets(Object? v) => (v as List? ?? const [])
        .whereType<Map>()
        .map((e) => PinTarget.fromJson(e.cast<String, dynamic>()))
        .toList();
    return ServerPrefs(
      muted: (notify['mute'] as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
      muteable: (notify['muteable'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => MuteableKind.fromJson(e.cast<String, dynamic>()))
          .toList(),
      pinned: targets(pins['pinned']),
      pinTargets: targets(pins['targets']),
      pinMax: (pins['max'] as num?)?.toInt() ?? 12,
      channels: J(notify).l('channels'),
      types: J(notify).l('types'),
      quiet: notify['quiet'] is Map ? J(notify).o('quiet') : null,
    );
  }

  /// بعد حفظ قبله الخادم: ما حُفظ معروف ولو تعذرت قراءته بعده.
  ServerPrefs saved({String? type, List<String>? on, List<String>? mute}) =>
      ServerPrefs(
        muted: mute ?? muted,
        muteable: [
          for (final k in muteable)
            MuteableKind(
              key: k.key,
              label: k.label,
              muted: mute?.contains(k.key) ?? k.muted,
            ),
        ],
        pinned: pinned,
        pinTargets: pinTargets,
        pinMax: pinMax,
        channels: channels,
        types: [
          for (final t in types)
            t.str('key') == type ? J({...t.m, 'on': on}) : t,
        ],
        quiet: quiet,
      );

  final List<String> muted;
  final List<MuteableKind> muteable;
  final List<PinTarget> pinned;
  final List<PinTarget> pinTargets;
  final int pinMax;

  /// قنوات الخادم (`key، label، closed`)، وأنواعه (`key، label، on، locked`)،
  /// وساعات الهدوء. تغيب من خادم أقدم.
  final List<J> channels, types;
  final J? quiet;
}

class PrefsRepository {
  PrefsRepository(this.api);

  final ApiClient api;

  /// يتقدم بعد كل تبديل تثبيت ناجح — الرئيسية تستمع فتعيد الجلب.
  final ValueNotifier<int> pinsRevision = ValueNotifier(0);

  Future<ServerPrefs> fetch() async =>
      ServerPrefs.fromJson(await api.getData('prefs'));

  Future<List<String>> setMute(List<String> muted) async {
    final data = await api.sendData('PUT', 'prefs', body: {'mute': muted});
    return (((data['notify'] as Map?) ?? const {})['mute'] as List? ?? const [])
        .map((e) => e.toString())
        .toList();
  }

  /// بلا `mute`: الكتم لا يُمس، والنوع المذكور وحده يتغير.
  Future<void> setChannels(String type, List<String> on) => api.sendData(
    'PUT',
    'prefs',
    body: {
      'channels': {type: on},
    },
  );

  /// تبديل تثبيت — ليس عديم الأثر ⇒ idempotency للفعل الواحد.
  Future<bool> togglePin(String token, {String? idempotencyKey}) async {
    final data = await api.sendOnce(
      'POST',
      'prefs/pin',
      body: {'token': token},
      idempotencyKey: idempotencyKey,
    );
    pinsRevision.value++;
    return data['pinned'] == true;
  }
}
