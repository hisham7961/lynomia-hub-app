/// «اسأل Hub» — المساعد القارئ بصلاحيات السائل نفسه، وخيوطه المحفوظة.
library;

import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';

class AskRepository extends FeatureApi {
  AskRepository(super.api);

  Future<J> ask(String q, String? thread) =>
      write('POST', 'ask', {'q': q, 'thread': thread});
  Future<J> threads() => read('ask/threads');
  Future<J> thread(String id) => read('ask/threads/$id');
  Future<J> deleteThread(String id) => write('DELETE', 'ask/threads/$id');
}
