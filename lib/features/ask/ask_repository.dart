/// «اسأل Hub» — المساعد القارئ بصلاحيات السائل نفسه، وخيوطه المحفوظة.
library;

import '../../core/api/api_client.dart';
import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';

class AskRepository extends FeatureApi {
  AskRepository(super.api);

  /// `POST ask/stream` — [onStage] يستلم مراحل القراءة فور وقوعها؛ والإجابة تعود
  /// كاملة لأن الخادم لا يرسل نصها قبل التحقق من مصادرها. لا إعادة محاولة:
  /// السؤال يُنفذ على الخادم ولو انقطع الاتصال، ويبقى في محادثاته.
  Future<J> ask(
    String q,
    String? thread, {
    required void Function(J stage) onStage,
  }) async => J(
    (await api.send(
      ApiRequest(
        'POST',
        'ask/stream',
        jsonBody: {'q': q, 'thread': ?thread},
        timeout: const Duration(seconds: 120),
      ),
      onEvent: (event, data) {
        if (event == 'progress') onStage(J(data));
      },
    )).dataMap,
  );
  Future<J> threads() => read('ask/threads');
  Future<J> thread(String id) => read('ask/threads/$id');
  Future<J> deleteThread(String id) => write('DELETE', 'ask/threads/$id');
}
