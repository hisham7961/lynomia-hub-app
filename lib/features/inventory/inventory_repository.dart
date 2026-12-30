/// جلسات الجرد: تجميد قائمة الأصول، المسح، المطابقة، والإغلاق المصعّد.
library;

import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';

class InventoryRepository extends FeatureApi {
  InventoryRepository(super.api);

  Future<J> sessions() => read('inventory/sessions');
  Future<J> session(String id, {int page = 1}) =>
      read('inventory/sessions/$id', {'page': '$page'});
  Future<J> freeze() => write('POST', 'inventory/sessions');
  Future<J> scan(String id, String code) =>
      write('POST', 'inventory/sessions/$id/scan', {'code': code});
  Future<J> reconcile(String id) =>
      write('POST', 'inventory/sessions/$id/reconcile');
  Future<J> close(String id) => write('POST', 'inventory/sessions/$id/close');
}
