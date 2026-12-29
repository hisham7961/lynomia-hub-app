/// يوم العمل: الحضور، التقرير اليومي ومراجعته، التقويم والمواعيد، عهدتي
/// ووثائقي، وقرار الإجازة — كلها خدمات خادمية قائمة.
library;

import 'dart:typed_data';

import '../../core/api/api_client.dart';
import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';

class WorkRepository extends FeatureApi {
  WorkRepository(super.api);

  Future<J> attendance() => read('attendance/today');
  Future<J> checkIn(Map<String, dynamic> body) =>
      write('POST', 'attendance/check-in', body);
  Future<J> checkOut(Map<String, dynamic> body) =>
      write('POST', 'attendance/check-out', body);
  Future<J> today() => read('work/today');

  Future<J> reports({String? date, required String scope, String? status}) =>
      read('reports/daily', {'date': date, 'scope': scope, 'status': status});
  Future<J> review(String id, String action, [String? feedback]) => write(
    'POST',
    'reports/daily/$id/review',
    {'action': action, 'feedback': feedback},
  );

  Future<J> calendar(DateTime from, DateTime to) =>
      read('calendar', {'from': ymd(from), 'to': ymd(to)});
  Future<J> alerts() => read('alerts');

  Future<J> custody() => read('me/custody');
  Future<J> documents() => read('me/documents');
  Future<Uint8List> document(String id) => _bytes('me/documents/$id/file');
  Future<J> ack(String module, String id) =>
      write('POST', '$module/$id/actions/ack');

  Future<Uint8List> _bytes(String path) async {
    final r = await api.send(
      ApiRequest('GET', path, timeout: const Duration(minutes: 3)),
    );
    return Uint8List.fromList(r.bodyBytes ?? const []);
  }

  static String ymd(DateTime d) =>
      '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';
}
