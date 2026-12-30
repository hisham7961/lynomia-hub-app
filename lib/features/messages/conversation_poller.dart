/// تحديث محادثة مفتوحة: يسأل «ما الجديد منذ المؤشر؟» ما دامت الشاشة ظاهرة،
/// ولا يعيد تحميل الخيط إلا حين يأتي جديد.
///
/// السؤال يرى الرسائل الجديدة وحدها؛ فالتعديل والحذف والتفاعل وختم القراءة على
/// ما سبق تلتقطها إعادة تحميل كل دقيقة. وخادم بلا مؤشر ⇒ تحميل كل مرة.
library;

import '../../core/api/json.dart';
import '../../core/ui/visible_poller.dart';

class ConversationPoller {
  ConversationPoller({
    required this.since,
    required this.reload,
    required bool Function() isVisible,
  }) {
    _poller = VisiblePoller(
      interval: interval,
      onTick: _tick,
      isVisible: isVisible,
    );
  }

  static const interval = Duration(seconds: 12);
  static const _fullEvery = 5;

  final Future<J> Function(String cursor) since;
  final Future<void> Function() reload;
  late final VisiblePoller _poller;

  String? _cursor;
  int _ticks = 0;

  /// الخيط حُمّل كاملاً للتو بهذا المؤشر.
  void loaded(String? cursor) {
    _cursor = cursor;
    _ticks = 0;
  }

  void start() => _poller.start();
  void dispose() => _poller.dispose();

  Future<void> _tick() async {
    final cursor = _cursor;
    if (cursor == null || cursor.isEmpty || ++_ticks >= _fullEvery) {
      return reload();
    }
    if ((await since(cursor)).l('events').isNotEmpty) await reload();
  }
}
