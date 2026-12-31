/// الإشعارات (§51) — قائمة بمؤشر keyset، قراءة/قراءة الكل، وحل الوجهة القانونية.
library;

import '../../core/api/api_client.dart';
import '../../core/api/feature_api.dart';
import '../../core/api/api_envelope.dart';
import '../../core/api/json.dart';

class HubNotificationItem {
  const HubNotificationItem({
    required this.id,
    required this.kind,
    this.text,
    required this.read,
    this.target,
    this.screen,
    this.onWeb = false,
    this.createdAt,
    this.escalated = false,
    this.alert,
  });

  factory HubNotificationItem.fromJson(Map<String, dynamic> j) =>
      HubNotificationItem(
        id: j['id']?.toString() ?? '',
        kind: j['kind']?.toString() ?? '',
        text: j['text']?.toString(),
        read: j['read'] == true,
        target: DeepTarget.fromJson(j['target']),
        screen: screenPath(j['screen']),
        onWeb: screenOnWeb(j['screen']),
        createdAt: DateTime.tryParse(j['created_at']?.toString() ?? ''),
        escalated: j['escalated'] == true,
        alert: J(j).has('alert') ? J(j).o('alert') : null,
      );

  final String id;
  final String kind;
  final String? text;
  final bool read;

  /// الوجهة القانونية `{module,id,action}` أو null (يبقى في القائمة).
  final DeepTarget? target;

  /// شاشة لا سجل وراءها (مبيعات شركة) — مسارها في التطبيق.
  final String? screen;

  /// شاشته في Hub على الويب وحده.
  final bool onWeb;
  final DateTime? createdAt;

  /// لم يتابع التنبيه من أُبلغ به أولاً، فصعد إلى هذا القارئ.
  final bool escalated;

  /// حال التنبيه وراء الإشعار، أو null لما لا تنبيه وراءه:
  /// `{status, acknowledged_by, acknowledged_at, can_acknowledge}`.
  final J? alert;

  HubNotificationItem seen({J? alert}) => HubNotificationItem(
    id: id,
    kind: kind,
    text: text,
    read: true,
    target: target,
    screen: screen,
    onWeb: onWeb,
    createdAt: createdAt,
    escalated: escalated,
    alert: alert ?? this.alert,
  );

  /// شروط موظف رقمي تنتظر الموافقة تصل بلا وجهة: قسمهم يعرضها.
  String? get home => kind == 'workforce' ? '/ops/workforce' : null;

  String? get path => target?.routePath ?? screen ?? home;
}

class NotificationsPage {
  const NotificationsPage({
    required this.items,
    required this.unread,
    this.nextCursor,
    this.hasMore = false,
  });

  final List<HubNotificationItem> items;
  final int unread;
  final String? nextCursor;
  final bool hasMore;
}

/// نتيجة فتح إشعار: الوجهة القانونية (أو null ⇒ البقاء في القائمة) وعدّاد
/// غير المقروء الخادمي بعد الفتح (null حين لم يُعِده الخادم).
class NotificationOpenResult {
  const NotificationOpenResult({this.path, this.unread});

  final String? path;
  final int? unread;
}

class NotificationRepository {
  NotificationRepository(this.api);

  final ApiClient api;

  Future<NotificationsPage> list({
    String? cursor,
    bool unreadOnly = false,
    int per = 25,
  }) async {
    final data = complete(
      await api.getData(
        'notifications',
        query: {
          'per': '$per',
          'cursor': ?cursor,
          if (unreadOnly) 'unread': '1',
        },
      ),
      const ['notifications', 'unread'],
    ).m;
    final cur = (data['cursor'] as Map?)?.cast<String, dynamic>() ?? const {};
    return NotificationsPage(
      items: (data['notifications'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => HubNotificationItem.fromJson(e.cast<String, dynamic>()))
          .toList(),
      unread: (data['unread'] as num?)?.toInt() ?? 0,
      nextCursor: cur['next']?.toString(),
      hasMore: cur['has_more'] == true,
    );
  }

  Future<int> unreadCount() async =>
      ((await api.getData('notifications/unread-count'))['unread'] as num?)
          ?.toInt() ??
      0;

  /// يختم القراءة ويعيد الوجهة — نقرة الإشعار (§51).
  Future<DeepTarget?> markRead(String id) async => DeepTarget.fromJson(
    (await api.sendData('POST', 'notifications/$id/read'))['target'],
  );

  /// فتح إشعار (§51): غير المقروء يُختم بـ`POST read` (يعيد الوجهة والعدّاد)؛
  /// والمقروء سلفاً يُحلّ بـ`GET target` بلا أثر جانبي.
  Future<NotificationOpenResult> open(
    String id, {
    required bool alreadyRead,
  }) async {
    if (alreadyRead) {
      return NotificationOpenResult(
        path: _path(await api.getData('notifications/$id/target')),
      );
    }
    final data = await api.sendData('POST', 'notifications/$id/read');
    return NotificationOpenResult(
      path: _path(data),
      unread: (data['unread'] as num?)?.toInt(),
    );
  }

  /// «أتابعه»: يُقر به القارئ فلا يصعد إلى من فوقه. يعيد حاله وعداد غير المقروء.
  Future<({J? alert, int? unread})> acknowledge(String id) async {
    final d = J(await api.sendOnce('POST', 'notifications/$id/acknowledge'));
    return (
      alert: d.has('alert') ? d.o('alert') : null,
      unread: d.has('unread') ? d.i('unread') : null,
    );
  }

  static String? _path(Map<String, dynamic> d) =>
      DeepTarget.fromJson(d['target'])?.routePath ?? screenPath(d['screen']);

  Future<DeepTarget?> target(String id) async => DeepTarget.fromJson(
    (await api.getData('notifications/$id/target'))['target'],
  );

  Future<int> markAllRead() async =>
      ((await api.sendData('POST', 'notifications/read-all'))['marked'] as num?)
          ?.toInt() ??
      0;
}
