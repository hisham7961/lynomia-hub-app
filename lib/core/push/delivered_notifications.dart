/// ما يعرضه الجهاز الآن من إشعارات التطبيق: يُمحى متى خرج صاحبها، ولو بلا شبكة.
/// وما يصل بعد ذلك والتطبيق مغلق يعرضه النظام دون أن يمر من هنا.
library;

import 'package:flutter/services.dart';

abstract interface class DeliveredNotifications {
  Future<void> clear();
}

/// أندرويد: `NotificationManager.cancelAll`. وآيفون: المعروض وشارة الأيقونة.
class PlatformDeliveredNotifications implements DeliveredNotifications {
  const PlatformDeliveredNotifications();

  static const channel = MethodChannel('lynomia/notifications');

  @override
  Future<void> clear() => channel.invokeMethod<void>('clearDelivered');
}

class NoDeliveredNotifications implements DeliveredNotifications {
  const NoDeliveredNotifications();

  @override
  Future<void> clear() async {}
}
