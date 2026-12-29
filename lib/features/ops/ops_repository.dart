/// مراكز التشغيل (`ops/*`) — المراقبة والأتمتة والأمن والتكاملات والمؤشرات.
/// ما لا يملكه المستخدم يعود 403 من الخادم؛ `overview.access` يقول ما يُعرض.
library;

import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';

class OpsRepository extends FeatureApi {
  OpsRepository(super.api);

  Future<J> overview() => read('ops/overview');
  Future<J> activity({String? before, String? module}) =>
      read('ops/activity', {'before': before, 'module': module});
  Future<J> team() => read('ops/team');
  Future<J> kpis() => read('ops/kpis');
  Future<J> integrations() => read('ops/integrations');
  Future<J> security() => read('ops/security');

  Future<J> flows({String? q, bool? enabled}) => read('ops/flows', {
    'q': q,
    'enabled': enabled == null ? null : (enabled ? '1' : '0'),
  });
  Future<J> flow(String id, {String? before}) =>
      read('ops/flows/$id', {'before': before});
  Future<J> setFlow(String id, bool on) =>
      write('PUT', 'ops/flows/$id', {'enabled': on});

  Future<J> freeze(String key, bool on) =>
      write('PUT', 'ops/security/freeze/$key', {'on': on});
  Future<J> revokeSession(String id) =>
      write('DELETE', 'ops/security/sessions/$id');
}
