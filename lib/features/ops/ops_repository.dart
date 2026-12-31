/// مراكز التشغيل (`ops/*`) — المراقبة والأتمتة والأمن والتكاملات والمؤشرات.
/// ما لا يملكه المستخدم يعود 403 من الخادم؛ `overview.access` يقول ما يُعرض.
library;

import '../../core/api/api_envelope.dart';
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

  /// مبيعات شركة في فترة مقابل نظيرتها — [q] مفاتيح الرابط نفسها.
  Future<J> sales(Map<String, String?> q) => read('ops/sales', q);
  Future<J> salesEvidence(Map<String, String?> q) =>
      read('ops/sales/evidence', q);

  /// مهمة واحدة بقرار إنسان؛ الإعادة تعيد المهمة نفسها.
  Future<J> salesFollowUp(Map<String, String?> body) =>
      write('POST', 'ops/sales/followup', body);
  Future<J> rejectSalesFollowUp(String company, String reason) => write(
    'POST',
    'ops/sales/followup/reject',
    {'company': company, 'reason': reason},
  );

  /// دفاتر الشركة كما رُحّلت — للقراءة. الأسماء لمن يراها على الخادم.
  Future<J> books(Map<String, String?> q) => read('ops/books', q);
  Future<J> booksStatement(String kind, Map<String, String?> q) =>
      read('ops/books/statement/$kind', q);
  Future<J> booksAging(Map<String, String?> q) => read('ops/books/aging', q);
  Future<J> booksLines(Map<String, String?> q) => read('ops/books/lines', q);
  Future<J> booksReceipts(Map<String, String?> q) =>
      read('ops/books/receipts', q);

  /// ما سينفد ومتى.
  Future<J> stock(Map<String, String?> q) => read('ops/stock', q);
  Future<J> stockItem(String company, String item) =>
      read('ops/stock/item', {'company': company, 'item': item});
  Future<J> stockFollowUp(Map<String, String?> body) =>
      write('POST', 'ops/stock/followup', body);
  Future<J> rejectStockFollowUp(String company, String reason) => write(
    'POST',
    'ops/stock/followup/reject',
    {'company': company, 'reason': reason},
  );

  /// الشرائح ومن توقف، والقائمة خلف كل عدد.
  Future<J> customers(Map<String, String?> q) => read('ops/customers', q);
  Future<J> customerList(Map<String, String?> q) =>
      read('ops/customers/list', q);
  Future<J> customersFollowUp(Map<String, String?> body) =>
      write('POST', 'ops/customers/followup', body);
  Future<J> rejectCustomersFollowUp(String company, String reason) => write(
    'POST',
    'ops/customers/followup/reject',
    {'company': company, 'reason': reason},
  );

  /// التقارير: ما يفتح لصاحب الحساب وحده. والمحجوب والمجهول كلاهما 404.
  Future<J> reportList({String? q}) => read('ops/reports', {'q': q});
  Future<J> savedReports() => read('ops/reports/saved');
  Future<J> runReport(String key, Map<String, String?> q) =>
      read('ops/reports/run/$key', q);

  /// إلى أين نتجه: هل نصل، ومتى يضيق النقد. ومفاتيح المقابض (sales · price ·
  /// delay · expense · once) تجربة تُحسب ولا تُكتب.
  Future<J> outlook(Map<String, String?> q) => read('ops/outlook', q);
  Future<J> outlookFollowUp(Map<String, String?> body) =>
      write('POST', 'ops/outlook/followup', body);
  Future<J> rejectOutlookFollowUp(String of, String company, String reason) =>
      write('POST', 'ops/outlook/followup/reject', {
        'of': of,
        'company': company,
        'reason': reason,
      });

  /// الموظفون الرقميون: من هم وما ينتظر إنساناً، والإيقاف، وقرار المسودة.
  Future<J> workforce() => read('ops/workforce');
  Future<J> workforceEmployee(String id) => read('ops/workforce/$id');
  Future<J> workforceTask(String task) => read('ops/workforce/tasks/$task');
  Future<J> holdWorkforce(Map<String, String?> body) =>
      write('POST', 'ops/workforce/holds', body);
  Future<J> liftWorkforceHold(String hold, String why) =>
      write('POST', 'ops/workforce/holds/$hold/lift', {'why': why});
  Future<J> acceptWorkforceRun(String run) =>
      write('POST', 'ops/workforce/runs/$run/accept');

  /// شروط تنتظر: `seal` بصمة ما قُرئ، وما تغير بعده 409.
  Future<J> decideWorkforceTerms(
    String deployment,
    String terms, {
    String? seal,
    String? why,
  }) => write('POST', 'ops/workforce/$deployment/terms/$terms', {
    'decision': why == null ? 'approve' : 'reject',
    'seal': ?seal,
    'why': ?why,
  });
  Future<J> giveWorkforceTask(String deployment, Map<String, String?> body) =>
      write('POST', 'ops/workforce/$deployment/tasks', body);
  Future<J> takeWorkforceTask(String task) =>
      write('POST', 'ops/workforce/tasks/$task/take');
  Future<J> workforceAgain(String run) =>
      write('POST', 'ops/workforce/runs/$run/again');
  Future<J> workforceFollowUp(String run) =>
      write('POST', 'ops/workforce/runs/$run/followup');
  Future<J> rejectWorkforceFollowUp(String run, String why) =>
      write('POST', 'ops/workforce/runs/$run/followup/reject', {'reason': why});
  Future<J> returnWorkforceRun(String run, String why) =>
      write('POST', 'ops/workforce/runs/$run/return', {'why': why});

  /// الخطة الاستراتيجية: أين نحن منها، ومراجعتها.
  Future<J> plans(String company) => read('ops/plans', {'company': company});
  Future<J> plan(String id) => read('ops/plans/$id');
  Future<J> planReview(String id, String review) =>
      read('ops/plans/$id/reviews/$review');

  Future<J> planVersion(String id, String number) =>
      read('ops/plans/$id/versions/$number');

  /// بلا رقم: آخر نسخة بما بُنيت عليه.
  Future<J> planDifference(String id, String? to) =>
      read('ops/plans/$id/difference', {'to': to});

  /// `why` بمفتاح السطر، ومراجعة واحدة لليوم.
  Future<J> reviewPlan(String id, Map<String, dynamic> body) =>
      write('POST', 'ops/plans/$id/reviews', body);

  /// الامتثال: الحال كما يحكم بها الخادم من الدليل والموعد، لا كما كُتبت.
  Future<J> compliance(Map<String, String?> q) => read('ops/compliance', q);
  Future<J> duty(String module, String id) =>
      read('ops/compliance/$module/$id');

  /// ملف يُسند دليلاً بتاريخه. و[key] مفتاح هذا الملف بحقوله هذه.
  Future<J> attachEvidence(
    String module,
    String id, {
    required String name,
    required List<int> bytes,
    required String key,
    required Map<String, String> fields,
  }) async => J(
    await api.uploadFile(
      'ops/compliance/$module/$id/evidence',
      name: name,
      bytes: bytes,
      idempotencyKey: key,
      fields: fields,
    ),
  );

  /// المخاطر المفتوحة بعد الخمسين الأولى.
  Future<ListPage<J>> risks(String company, int page) => api.getList(
    'ops/compliance/risks',
    J.new,
    query: {if (company.isNotEmpty) 'company': company, 'page': '$page'},
  );
  Future<J> linkEvidence(String module, String id, Map<String, dynamic> body) =>
      write('POST', 'ops/compliance/$module/$id/evidence/link', body);
  Future<J> withdrawEvidence(String module, String id, String evidence) =>
      write('POST', 'ops/compliance/$module/$id/evidence/$evidence/withdraw');

  Future<J> continuity(String company) =>
      read('ops/continuity', {'company': company});
  Future<J> continuityPlan(String id) => read('ops/continuity/$id');
  Future<J> recordExercise(String plan, Map<String, dynamic> body) =>
      write('POST', 'ops/continuity/$plan/exercises', body);

  /// متابعة الالتزامات (`compliance`) أو الخطط (`continuity`) بمهمة.
  Future<J> dutiesFollowUp(String what, Map<String, String?> body) =>
      write('POST', 'ops/$what/followup', body);
  Future<J> rejectDutiesFollowUp(String what, String company, String reason) =>
      write('POST', 'ops/$what/followup/reject', {
        'company': company,
        'reason': reason,
      });

  Future<J> freeze(String key, bool on) =>
      write('PUT', 'ops/security/freeze/$key', {'on': on});
  Future<J> revokeSession(String id) =>
      write('DELETE', 'ops/security/sessions/$id');
}
