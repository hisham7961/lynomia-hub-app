/// أساس مستودعات الميزات: قراءة وكتابة تعيدان [J]، والكتابة تحمل مفتاح
/// idempotency لكل فعل مستخدم (§58) — إعادة المحاولة الشبكية لا تنفّذ مرتين.
library;

import 'api_client.dart';
import 'json.dart';

abstract class FeatureApi {
  FeatureApi(this.api);

  final ApiClient api;

  Future<J> read(String path, [Map<String, String?> query = const {}]) async =>
      J(
        await api.getData(
          path,
          query: {
            for (final e in query.entries)
              if (e.value?.isNotEmpty ?? false) e.key: e.value!,
          },
        ),
      );

  /// نقطة **تبديل** لا تقرأ مفتاح التكرار: محاولة ثانية بعد رد ضائع تعكسها،
  /// فلا إعادة آلية — يُقال الفشل ويُقرأ الحال من جديد.
  Future<J> toggle(String path) async => J(await api.sendData('POST', path));

  Future<J> write(
    String method,
    String path, [
    Map<String, dynamic> body = const {},
  ]) async => J(
    await api.sendOnce(
      method,
      path,
      body: {
        for (final e in body.entries)
          if (e.value != null) e.key: e.value,
      },
    ),
  );
}
