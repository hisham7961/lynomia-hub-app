/// أفعال الأعمال على سجل بعينه — الأهلية يقولها الخادم لكل سجل ثم يعيد فحصها.
library;

import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';
import '../workday/work_repository.dart';

class RecordExtrasRepository extends FeatureApi {
  RecordExtrasRepository(super.api);

  Future<J> leaveDecision(String id) => read('leaves/$id/decision');
  Future<J> decideLeave(String id, String decision, [String? reason]) => write(
    'POST',
    'leaves/$id/decide',
    {'decision': decision, 'reason': reason},
  );

  Future<J> payOptions(String id) => read('fin/$id/pay-options');
  Future<J> pay(String id, Map<String, dynamic> body) =>
      write('POST', 'fin/$id/pay', body);

  Future<J> sendQuote(String id) => write('POST', 'quotes/$id/send');
  Future<J> acceptQuote(String id) => write('POST', 'quotes/$id/accept');
  Future<J> receivePurchase(String id) =>
      write('POST', 'purchases/$id/receive');

  Future<J> custodyAbilities(String id) => read('custody/$id/abilities');

  /// `at` إلزامي خادمياً للتسليم والاسترداد — يوم الفعل.
  Future<J> handover(String id, String userId, String? note) => write(
    'POST',
    'custody/$id/handover',
    {'user_id': userId, 'at': WorkRepository.ymd(DateTime.now()), 'note': note},
  );
  Future<J> recover(String id, String? note) => write(
    'POST',
    'custody/$id/recover',
    {'at': WorkRepository.ymd(DateTime.now()), 'note': note},
  );

  /// من قرأ السجل: يُقرأ ويُعرض، ولا يُحفظ.
  Future<J> reads(String module, String id) =>
      read('$module/$id/reads', {'limit': '100'});

  Future<J> versions(String module, String id) => read('$module/$id/versions');
}
