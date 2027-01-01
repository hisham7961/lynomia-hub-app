/// مراكز التشغيل (`ops/*`) — المراقبة والأتمتة والأمن والتكاملات والمؤشرات.
/// ما لا يملكه المستخدم يعود 403 من الخادم؛ `overview.access` يقول ما يُعرض.
library;

import '../../core/api/api_envelope.dart';
import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';

// مفاتيح يرسلها الخادم دائماً في هذه الردود، وتُبنى عليها جملة أو رقم.
const _plans = [
  'items',
  'items.*.counts',
  'items.*.gone_pct',
  'items.*.version',
  'items.*.from',
  'items.*.to',
  'items.*.counts.*.count',
];
const _plan = [
  'versions.*.version',
  'versions.*.base_version',
  'counts',
  'counts.*.count',
  'gone_pct',
  'version',
  'from',
  'to',
  'lines',
  'analysis',
  'reviews',
  'lines.*.late',
];
const _planReview = ['lines', 'lines.*.late'];
const _planVersion = ['analysis', 'version', 'from', 'to', 'parts'];
const _planDifference = ['from', 'to', 'from.version', 'to.version', 'rows'];
const _compliance = [
  'week',
  'items',
  'count',
  'counts',
  'risks',
  'risks_count',
  'items.*.days',
  'week.*.days',
];
const _duty = [
  'duty',
  'risk',
  'duty.id',
  'risk.score',
  'duty.kind',
  'evidence',
  'evidence.*.valid_until',
  'evidence.*.added',
  'duty.days',
  'duty.deadline',
];
const _continuity = ['items', 'items.*.days', 'items.*.state'];
const _continuityPlan = [
  'plan.deps',
  'plan.deps.*.rto_hours',
  'plan.rto_hours',
  'plan.covers',
  'plan',
  'plan.days',
  'plan.version',
  'exercises',
  'exercises.*.version',
];
const _workforce = [
  'employees',
  'waiting',
  'holds',
  'employees.*.state',
  'employees.*.hold',
  'employees.*.responsible',
  'employees.*.now',
  'employees.*.cost.currency',
];
const _employee = [
  'mandate.goal',
  'mandate.can_write',
  'mandate.why_not',
  'draft.number',
  'draft.responsible',
  'draft.can_decide',
  'employee',
  'runs',
  'employee.state',
  'employee.hold',
  'employee.responsible',
  'employee.now',
  'employee.cost.currency',
  'runs.*.round',
  'runs.*.task',
  'terms.number',
  'terms.run_cap',
  'terms.month_cap',
];
const _task = [
  'task',
  'rounds.*.review.can',
  'rounds.*.review.waits',
  'rounds',
  'rounds.*.round',
  'rounds.*.cost.spent',
  'rounds.*.cost.currency',
  'rounds.*.sources.*.n',
  'task.digital',
];
// `unknown` ناقص لا يعني أنها معروفة، و`can` ناقص لا يعني أنه ليس له.
const _workPlan = [
  'plan',
  'plan.request',
  'plan.state',
  'plan.steps',
  'plan.steps.*.name_hidden',
  'plan.steps.*.round',
  'plan.steps.*.round.cost',
  'plan.never',
  'plan.why_not',
  'plan.can',
  'needs_project',
];
const _day = ['day', 'today', 'lists', 'found'];
const _learning = [
  'skills',
  'skills.*.stopped',
  'skills.*.used',
  'skills.*.used_by',
  'knowledge',
  'knowledge.*.state',
  'knowledge.*.until',
];
const _voices = [
  'voices',
  'voices.*.round',
  'voices.*.changed',
  'voices.*.lines.*.key',
  'voices.*.lines.*.bare',
  'voices.*.lines.*.adopted',
  'who',
  'needs_project',
];
const _kpis = [
  'items.*.shown',
  'items.*.rule.version',
  'items.*.rule.sources.*.visible',
  'items',
  'summary',
];
const _books = [
  'receivable.top.*.standing',
  'payable.top.*.standing',
  'receipts.period',
  'receipts.comparison_reason',
  'profit',
  'receipts',
  'cash',
  'receivable',
  'payable',
  'filters.from',
  'filters.to',
  'receivable.documents',
  'receivable.parties',
  'receivable.top',
  'receivable.as_of',
  'payable.documents',
  'payable.parties',
  'payable.top',
  'payable.as_of',
  'receipts.count',
  'receipts.period.from',
  'receipts.period.to',
  'receipts.delta',
  'profit.figures.cost_of_sales',
  'profit.figures.net',
  'cash.as_of',
  'currency_label',
];
const _aging = [
  'items.*.days_late',
  'items',
  'by',
  'names_visible',
  'summary',
  'summary.documents',
  'summary.as_of',
  'summary.buckets',
  'summary.buckets.*.key',
  'summary.buckets.*.amount',
  'currency_label',
];
const _lines = ['items', 'count', 'total', 'names_visible', 'currency_label'];
const _receipts = [
  'items',
  'receipts',
  'receipts.count',
  'receipts.period.from',
  'receipts.period.to',
  'receipts.delta',
  'names_visible',
];
const _statement = [
  'statement',
  'statement.lines',
  'statement.kind',
  'filters.from',
  'filters.to',
  'currency_label',
  'cash_visible',
];
const _stock = [
  'counts.idle',
  'policy',
  'items',
  'counts',
  'counts.needs',
  'counts.all',
  'counts.short',
  'policy.lead',
  'policy.safety',
  'policy.order',
  'states.*.key',
  'stock',
  'sales',
  'purchases',
];
const _stockItem = [
  'policy',
  'policy.lead',
  'policy.safety',
  'policy.order',
  'records',
  'records.levels',
  'lead',
  'stock',
  'purchases',
  'sold_in.from',
  'sold_in.to',
];
const _customers = [
  'segments',
  'lapsed',
  'names_visible',
  'segments.customers',
  'segments.total',
  'segments.window.from',
  'segments.window.to',
  'segments.segments.*.customers',
  'segments.segments.*.amount',
  'lapsed.count',
  'lapsed.regular',
  'lapsed.irregular',
  'lapsed.rows.*.silent',
  'lapsed.rows.*.every',
  'lapsed.rows.*.last',
  'lapsed.rows.*.amount',
];
const _customerList = ['items', 'count', 'kind', 'window.from', 'window.to'];
const _evidence = ['items', 'count'];
const _reports = ['reports', 'groups'];
const _report = [
  'report',
  'items',
  'count',
  'report.complete',
  'report.columns',
  'report.complete_through',
  'report.headline.value',
  'report.measures.*.value',
];
const _outlook = [
  'reach.year_end',
  'reach.year_end.low',
  'reach.year_end.high',
  'reach.forecast.state',
  'reach.trial.low',
  'reach.trial.high',
  'cash.expected',
  'cash.floor',
  'cash.days',
  'cash.weeks.*.low',
  'cash.weeks.*.high',
  'cash.expected.below',
  'cash.expected.below.week',
  'cash_trial.expected',
  'cash_trial.expected.below',
  'cash_trial.expected.below.week',
  'todo',
  'companies',
  'reach',
  'cash',
  'reach.state',
  'reach.year',
  'reach.complete_through',
  'reach.months',
  'reach.left.days',
  'reach.left.months',
  'reach.year_end.tries',
];

const _sources = ['parts', 'parts.*.on', 'parts.*.check', 'parts.*.gaps'];
const _sourceMonths = [
  'rows',
  'rows.*.state',
  'rows.*.source',
  'rows.*.mirror',
  'rows.*.diff',
  'money',
  'now',
  'off',
];
const _rates = [
  'day',
  'rates',
  'rates.*.rate',
  'rates.*.day',
  'rates.*.old',
  'rates.*.source',
  'rates.*.inverted',
];
const _closing = [
  'closed_through',
  'waiting',
  'can',
  'history',
  'waiting.id',
  'waiting.through',
  'waiting.covers.entries',
  'waiting.covers.documents',
  'waiting.blockers.entries',
  'waiting.blockers.documents',
];
const _kinds = [
  'items',
  'kinds',
  'side',
  'may',
  'waiting',
  'currency',
  'items.*.kind',
  'items.*.by',
  'items.*.amount',
  'items.*.seen',
];
const _finding = [
  'id',
  'state',
  'seen',
  'amount',
  'party_hidden',
  'decision',
  'has_task',
];
final _audit = [
  'items',
  'state',
  'counts',
  'counts.waiting',
  'counts.said',
  'counts.gone',
  'count',
  'pages',
  'names',
  'checks',
  'checks.*.status',
  'checks.*.waiting',
  'hidden',
  for (final k in _finding) 'items.*.$k',
];
final _auditOne = [
  'finding',
  'document',
  'document.items',
  'document.entry',
  'document.withheld',
  'may_decide',
  for (final k in _finding) 'finding.$k',
];
const _changes = [
  'groups',
  'hidden',
  'count',
  'groups.*.items',
  'groups.*.items.*.state',
  'groups.*.items.*.changes',
  'groups.*.items.*.changes.*.facts',
];
const _change = ['item', 'change', 'behind', 'behind.items', 'behind.count'];

const _companies = [
  'items',
  'sets',
  'weeks',
  'silent',
  'more',
  'items.*.figures',
  'items.*.figures.*.current',
  'items.*.figures.*.previous',
  'sets.*.items',
  'sets.*.items.*.values',
];
const _decisions = ['items', 'count', 'due', 'pages', 'items.*.due'];
const _decision = [
  'state',
  'round',
  'words_hidden',
  'lacks',
  'cash_available',
  'chosen',
  'options',
  'expected',
  'evidence',
  'evidence_withheld',
  'tasks',
  'before',
  'options.*.score',
  'options.*.blockers',
  'options.*.marks',
  'options.*.marks.*.value',
  'expected.before',
  'expected.expected',
  'expected.actual',
];

class OpsRepository extends FeatureApi {
  OpsRepository(super.api);

  Future<J> overview() => read('ops/overview');
  Future<J> activity({String? before, String? module}) =>
      read('ops/activity', {'before': before, 'module': module});
  Future<J> team() => read('ops/team');
  Future<J> kpis() => read('ops/kpis', const {}, _kpis);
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
      read('ops/sales/evidence', q, _evidence);

  /// الشركات جنباً إلى جنب — لصاحب الحساب. لا تُجمع شركة على أخرى.
  Future<J> companies() => read('ops/companies', const {}, _companies);

  /// ملفات القرار: الخيارات ودليلها وما كان متوقعاً وما حدث. للقراءة.
  Future<J> decisions(Map<String, String?> q) =>
      read('ops/decisions', q, _decisions);
  Future<J> decision(String id) =>
      read('ops/decisions/$id', const {}, _decision);

  /// مهمة واحدة بقرار إنسان؛ الإعادة تعيد المهمة نفسها.
  Future<J> salesFollowUp(Map<String, String?> body) =>
      write('POST', 'ops/sales/followup', body);
  Future<J> rejectSalesFollowUp(String company, String reason) => write(
    'POST',
    'ops/sales/followup/reject',
    {'company': company, 'reason': reason},
  );

  /// دفاتر الشركة كما رُحّلت — للقراءة. الأسماء لمن يراها على الخادم.
  Future<J> books(Map<String, String?> q) => read('ops/books', q, _books);
  Future<J> booksStatement(String kind, Map<String, String?> q) =>
      read('ops/books/statement/$kind', q, _statement);
  Future<J> booksAging(Map<String, String?> q) =>
      read('ops/books/aging', q, _aging);
  Future<J> booksLines(Map<String, String?> q) =>
      read('ops/books/lines', q, _lines);
  Future<J> booksReceipts(Map<String, String?> q) =>
      read('ops/books/receipts', q, _receipts);

  /// تصنيف حسابات المصروف والإيراد. و`seen` ما كان عليه حين قُرئ.
  Future<J> booksKinds(Map<String, String?> q) =>
      read('ops/books/kinds', q, _kinds);
  Future<J> giveBooksKind(Map<String, String?> body) =>
      write('POST', 'ops/books/kinds', body);

  /// تدقيق الدفاتر: ما وجدته الفحوص، وقرار إنسان في كل ملاحظة.
  Future<J> booksAudit(Map<String, String?> q) =>
      read('ops/books/audit', q, _audit);
  Future<J> booksFinding(String id) =>
      read('ops/books/audit/$id', const {}, _auditOne);
  Future<J> decideFinding(String id, Map<String, String?> body) =>
      write('POST', 'ops/books/audit/$id/decision', body);

  /// هل اكتمل ما استوردناه، وهل يطابق مصدره.
  Future<J> sources(String company) =>
      read('ops/sources', {'company': company}, _sources);
  Future<J> sourceMonths(Map<String, String?> q) =>
      read('ops/sources/months', q, _sourceMonths);

  Future<J> exchangeRates(String day) =>
      read('ops/exchange-rates', {'day': day}, _rates);

  /// إقفال الفترات: `do` طلب أو قرار، و`id` ما قُرئ منه.
  Future<J> closing(String company) =>
      read('ops/closing', {'company': company}, _closing);
  Future<J> changeClosing(Map<String, String?> body) =>
      write('POST', 'ops/closing', body);

  /// ما تغيّر في الشركة ويستحق نظرة، وما خلف كل ملاحظة.
  Future<J> changes(String company) =>
      read('ops/changes', {'company': company}, _changes);
  Future<J> change(Map<String, String?> q) =>
      read('ops/changes/one', q, _change);
  Future<J> changesFollowUp(Map<String, String?> body) =>
      write('POST', 'ops/changes/followup', body);
  Future<J> rejectChangesFollowUp(String company, String what, String reason) =>
      write('POST', 'ops/changes/followup/reject', {
        'company': company,
        'what': what,
        'reason': reason,
      });

  /// ما سينفد ومتى.
  Future<J> stock(Map<String, String?> q) => read('ops/stock', q, _stock);
  Future<J> stockItem(String company, String item) =>
      read('ops/stock/item', {'company': company, 'item': item}, _stockItem);
  Future<J> stockFollowUp(Map<String, String?> body) =>
      write('POST', 'ops/stock/followup', body);
  Future<J> rejectStockFollowUp(String company, String reason) => write(
    'POST',
    'ops/stock/followup/reject',
    {'company': company, 'reason': reason},
  );

  /// الشرائح ومن توقف، والقائمة خلف كل عدد.
  Future<J> customers(Map<String, String?> q) =>
      read('ops/customers', q, _customers);
  Future<J> customerList(Map<String, String?> q) =>
      read('ops/customers/list', q, [
        ..._customerList,
        // وحدها قائمة من توقف تقول إيقاع الشراء والصمت.
        if (q['list'] == 'lapsed') ...[
          'items.*.silent',
          'items.*.every',
          'items.*.last',
          'items.*.amount',
        ],
      ]);
  Future<J> customersFollowUp(Map<String, String?> body) =>
      write('POST', 'ops/customers/followup', body);
  Future<J> rejectCustomersFollowUp(String company, String reason) => write(
    'POST',
    'ops/customers/followup/reject',
    {'company': company, 'reason': reason},
  );

  /// التقارير: ما يفتح لصاحب الحساب وحده. والمحجوب والمجهول كلاهما 404.
  Future<J> reportList({String? q}) => read('ops/reports', {'q': q}, _reports);
  Future<J> savedReports() => read('ops/reports/saved');
  Future<J> runReport(String key, Map<String, String?> q) =>
      read('ops/reports/run/$key', q, _report);

  /// إلى أين نتجه: هل نصل، ومتى يضيق النقد. ومفاتيح المقابض (sales · price ·
  /// delay · expense · once) تجربة تُحسب ولا تُكتب.
  Future<J> outlook(Map<String, String?> q) => read('ops/outlook', q, _outlook);
  Future<J> outlookFollowUp(Map<String, String?> body) =>
      write('POST', 'ops/outlook/followup', body);
  Future<J> rejectOutlookFollowUp(String of, String company, String reason) =>
      write('POST', 'ops/outlook/followup/reject', {
        'of': of,
        'company': company,
        'reason': reason,
      });

  /// الموظفون الرقميون: من هم وما ينتظر إنساناً، والإيقاف، وقرار المسودة.
  Future<J> workforce() => read('ops/workforce', const {}, _workforce);
  Future<J> workforceEmployee(String id) =>
      read('ops/workforce/$id', const {}, _employee);
  Future<J> workforceTask(String task) =>
      read('ops/workforce/tasks/$task', const {}, _task);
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

  /// حكم من لا يد له في المسودة: `ok`، أو `faults` بنوع العيب وأين هو.
  Future<J> reviewWorkforceRun(String run, {String? fault, String? note}) =>
      write('POST', 'ops/workforce/runs/$run/review', {
        'verdict': fault == null ? 'ok' : 'faults',
        'fault': ?fault,
        'note': ?note,
      });
  Future<J> withdrawWorkforceMandate(String deployment, String why) =>
      write('POST', 'ops/workforce/$deployment/mandate/withdraw', {'why': why});

  /// ما جرى في [day] (بلا قيمة: اليوم)، والبحث فيهم وفي أعمالهم.
  Future<J> workforceDay(Map<String, String> q) =>
      read('ops/workforce/day', q, _day);
  Future<J> workforceLearning(Map<String, String> q) =>
      read('ops/workforce/learning', q, _learning);

  /// طلب يُقسم خطوات على عدة منهم. `do`: playbook · model · give · drop.
  Future<J> workforcePlan(String id) =>
      read('ops/workforce/plans/$id', const {}, _workPlan);
  Future<J> askWorkforcePlan(String company, String request) => write(
    'POST',
    'ops/workforce/plans',
    {'company': company, 'request': request},
  );
  Future<J> onWorkforcePlan(
    String id,
    String what, [
    Map<String, String?> body = const {},
  ]) => write('POST', 'ops/workforce/plans/$id/$what', body);

  /// آراؤهم في قرار أو أوراقهم لاجتماع. [module]: decisions أو meetings.
  Future<J> workforceVoices(String module, String id) =>
      read('ops/workforce/voices/$module/$id', const {}, _voices);
  Future<J> askWorkforceVoices(
    String module,
    String id,
    Map<String, dynamic> body,
  ) => write('POST', 'ops/workforce/voices/$module/$id', body, true);
  Future<J> adoptWorkforceLine(String voice, String key) =>
      write('POST', 'ops/workforce/voices/$voice/adopt', {'key': key});

  /// الخطة الاستراتيجية: أين نحن منها، ومراجعتها.
  Future<J> plans(String company) =>
      read('ops/plans', {'company': company}, _plans);
  Future<J> plan(String id) => read('ops/plans/$id', const {}, _plan);
  Future<J> planReview(String id, String review) =>
      read('ops/plans/$id/reviews/$review', const {}, _planReview);

  Future<J> planVersion(String id, String number) =>
      read('ops/plans/$id/versions/$number', const {}, _planVersion);

  /// بلا رقم: آخر نسخة بما بُنيت عليه.
  Future<J> planDifference(String id, String? to) =>
      read('ops/plans/$id/difference', {'to': to}, _planDifference);

  /// `why` بمفتاح السطر، ومراجعة واحدة لليوم.
  Future<J> reviewPlan(String id, Map<String, dynamic> body) =>
      write('POST', 'ops/plans/$id/reviews', body);

  /// الامتثال: الحال كما يحكم بها الخادم من الدليل والموعد، لا كما كُتبت.
  Future<J> compliance(Map<String, String?> q) =>
      read('ops/compliance', q, _compliance);
  Future<J> duty(String module, String id) =>
      read('ops/compliance/$module/$id', const {}, _duty);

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
      read('ops/continuity', {'company': company}, _continuity);
  Future<J> continuityPlan(String id) =>
      read('ops/continuity/$id', const {}, _continuityPlan);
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
