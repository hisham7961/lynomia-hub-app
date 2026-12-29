import '../../core/api/json.dart';

/// وجهة رسالة من هدف الخادم (`kind` = dm | comment) — أو `null` حين لا شاشة.
String? messagePath(J target) {
  if (target.s('user_id') case final String user) return '/messages/$user';
  final module = target.s('module'), id = target.s('record_id');
  if (module == null || id == null) return null;
  return module == 'channel' ? '/channels/$id' : '/r/$module/$id?tab=comments';
}
