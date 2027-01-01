/// أساس مستودعات الميزات: قراءة وكتابة تعيدان [J]، والكتابة تحمل مفتاح
/// idempotency لكل فعل مستخدم (§58) — إعادة المحاولة الشبكية لا تنفّذ مرتين.
library;

import '../errors/api_exception.dart';
import 'api_client.dart';
import 'json.dart';

/// الرد إن حمل [must] كلها، وإلا قيل إنه ناقص: مفتاح لم يصل غير قائمة فارغة
/// وغير صفر. و`a.*.b` كل عنصر في القائمة، وما غاب أبوه لا يُسأل عنه، ولا ما قال
/// الخادم سبب غيابه (`reason`).
J complete(Map<String, dynamic> data, List<String> must) {
  bool lacks(Object? v, List<String> path) {
    final [key, ...rest] = path;
    if (key == '*') return v is List && v.any((e) => lacks(e, rest));
    if (v is! Map) return false;
    if (rest.isNotEmpty) return lacks(v[key], rest);
    return !v.containsKey(key) && v['reason'] == null;
  }

  for (final p in must) {
    if (lacks(data, p.split('.'))) {
      throw ApiException(
        code: ApiErrorCode.incompleteReply,
        httpStatus: 200,
        rawCode: p,
      );
    }
  }
  return J(data);
}

abstract class FeatureApi {
  FeatureApi(this.api);

  final ApiClient api;

  /// [must] مفاتيح تقول الشاشة بغيابها ما لم يقله الخادم («لا يوجد» أو صفراً).
  Future<J> read(
    String path, [
    Map<String, String?> query = const {},
    List<String> must = const [],
  ]) async => complete(
    await api.getData(
      path,
      query: {
        for (final e in query.entries)
          if (e.value?.isNotEmpty ?? false) e.key: e.value!,
      },
    ),
    must,
  );

  /// نقطة **تبديل** لا تقرأ مفتاح التكرار: محاولة ثانية بعد رد ضائع تعكسها،
  /// فلا إعادة آلية — يُقال الفشل ويُقرأ الحال من جديد.
  Future<J> toggle(String path) async => J(await api.sendData('POST', path));

  Future<J> write(
    String method,
    String path, [
    Map<String, dynamic> body = const {},
    bool oneByOne = false,
  ]) async => J(
    await api.sendOnce(
      method,
      path,
      oneByOne: oneByOne,
      body: {
        for (final e in body.entries)
          if (e.value != null) e.key: e.value,
      },
    ),
  );
}
