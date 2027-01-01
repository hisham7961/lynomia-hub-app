/// الملف القانوني (`ops/law/*`): الكيانات وحقائقها، والقضية والمحضر والمراسلة،
/// والسرية المهنية. لا شيء منه يُحفظ على الجهاز.
library;

import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';

// مفاتيح يرسلها الخادم دائماً في هذه الردود، وغيابها يغيّر ما يُفهم: محجوب، أو
// مجهول، أو مدفوع.
const _near = ['near', 'near.*.late', 'near.*.day'];
const _overview = [..._near, 'reads', 'may_create', 'waiting', 'entities'];
const _entity = [
  ..._near,
  'may',
  'past',
  'day',
  'private',
  'identity',
  'companies',
  'companies_hidden',
  'differences',
  'waiting',
  'near_without',
  'registrations',
  'cases',
  'letters',
  'acts',
  'ownership',
  'ownership.classes',
  'facts',
  'facts.*.items',
  'later',
  'gaps',
  'gaps.*.state',
];
const _company = ['reads', 'day', 'past', 'may', 'entity', 'waiting', 'facts'];
const _access = ['grants', 'grants.*.state', 'through', 'receivers', 'areas'];
const _fact = ['do', 'does', 'writes', 'why_not', 'fields', 'sources'];
const _form = ['id', 'fields', 'asks_how'];
const _spend = ['state', 'paid', 'owed', 'currency', 'document'];
final _case = [
  ..._near,
  'open',
  'near_hidden',
  'about_unknown',
  'costs',
  'costs.lines',
  for (final k in _spend) 'costs.lines.*.$k',
  'costs.totals',
  'costs.unseen',
  'costs.void',
  'may_write',
];
final _act = [
  'hidden',
  'draft',
  'blind',
  'lacks',
  'paper',
  'paper_moved',
  'approved',
  'cancelled',
  'refused',
  'rests',
  'waits',
  'may',
  'writes',
  'dividend',
  'dividend_hidden',
  for (final k in [
    'why_not',
    'currency',
    'total',
    'left',
    'over',
    'unseen',
    'unattached',
    'owners',
    'owners.*.left',
    'owners.*.paid',
    'owners.*.due',
    'payments',
    'payments.*.owner_id',
    'payments.*.unattached',
    'payments.*.not_an_owner',
    'payments.*.by_name_only',
    'payments.*.may_say_whose',
    'payments.*.said',
    for (final k in _spend) 'payments.*.$k',
  ])
    'dividend.$k',
];
const _letter = [..._near, 'hidden', 'waits', 'near_hidden', 'answer', 'reply'];
const _paper = ['privileged', 'with_document', 'may', 'note'];

// بلا التنبيه ورقم النسخة لا يُعرض حكم.
const _rules = [
  'day',
  'unknown',
  'verdicts',
  'verdicts.*.rule',
  'verdicts.*.version',
  'verdicts.*.answer_label',
  'verdicts.*.missing',
  'verdicts.*.unverified',
  'verdicts.*.review',
  'questions',
  'disclaimer',
];
const _changes = [
  'waiting',
  'items',
  'items.*.added_count',
  'items.*.removed_count',
  'items.*.rules',
  'items.*.rules.*.waits',
];

class LawRepository extends FeatureApi {
  LawRepository(super.api);

  Future<J> overview() => read('ops/law', const {}, _overview);

  /// الملف اليوم، أو كما كان في يوم مضى [on].
  Future<J> entity(String id, [String? on]) =>
      read('ops/law/entities/$id', {'on': on}, _entity);
  Future<J> company(String id, [String? on]) =>
      read('ops/law/companies/$id', {'on': on}, _company);

  /// ما تقوله القواعد المعتمدة عن الكيان في يوم [on]. قراءة.
  Future<J> rules(String id, [String? on]) =>
      read('ops/law/entities/$id/rules', {'on': on}, _rules);

  /// ما تغيّر من النصوص الرسمية وينتظر من ينظر فيه.
  Future<J> changes() => read('ops/law/changes', const {}, _changes);

  Future<J> newEntity(String? company) =>
      read('ops/law/entities/new', {'company': company}, _form);
  Future<J> identity(String id) =>
      read('ops/law/entities/$id/edit', const {}, _form);
  Future<J> start(Map<String, dynamic> body) =>
      write('POST', 'ops/law/entities', body);

  /// `do`: save · propose · verify · unlink · give · take · discard.
  Future<J> onEntity(String id, String what, Map<String, dynamic> body) =>
      write('POST', 'ops/law/entities/$id', {'do': what, ...body});
  Future<J> access(String id) =>
      read('ops/law/entities/$id/access', const {}, _access);

  /// [of]: `entities` أو `companies`.
  Future<J> log(String of, String id) =>
      read('ops/law/$of/$id/log', const {}, const ['items', 'items.*.state']);
  Future<J> factForm(String of, String id, Map<String, String?> q) =>
      read('ops/law/$of/$id/fact', q, _fact);
  Future<J> saveFact(String of, String id, Map<String, dynamic> body) =>
      write('POST', 'ops/law/$of/$id/fact', body);

  Future<J> lawsuit(String id) => read('ops/law/cases/$id', const {}, _case);

  /// `do`: add · remove.
  Future<J> cost(String id, Map<String, dynamic> body) =>
      write('POST', 'ops/law/cases/$id/cost', body);

  Future<J> minute(String id) => read('ops/law/acts/$id', const {}, _act);

  /// `do`: ask · cancel · approve · reject · pay · unpay · whose.
  Future<J> decide(String id, String what, [Map<String, dynamic>? body]) =>
      write('POST', 'ops/law/acts/$id', {'do': what, ...?body});

  Future<J> letter(String id) => read('ops/law/letters/$id', const {}, _letter);

  /// [of]: `document` أو `attachment`. ومن لا يملك إذنها 403.
  Future<J> paper(String of, String id) =>
      read('ops/law/papers/$of/$id', const {}, _paper);

  /// `do`: mark · lift.
  Future<J> hold(
    String of,
    String id,
    String what, {
    required String reason,
    String? about,
  }) => write('POST', 'ops/law/papers/$of/$id', {
    'do': what,
    'reason': reason,
    'case': ?about,
  });
}
