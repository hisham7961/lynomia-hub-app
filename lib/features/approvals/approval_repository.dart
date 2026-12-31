/// الاعتمادات (§54) — طابور المعتمد وما قدمته أنا، والتفصيل، والحسم والسحب
/// والاسترجاع عبر السكة الخادمية وحدها.
library;

import '../../core/api/api_envelope.dart';
import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';

class ApprovalCard {
  const ApprovalCard({
    required this.id,
    required this.title,
    this.type,
    required this.status,
    this.op,
    this.amount,
    this.currency,
    this.due,
    this.reason,
    this.target,
    this.recordVersion,
    this.createdAt,
    this.expiresAt,
    this.waitingOn,
    this.canDecide = false,
    this.decidedAt,
    this.masked = const {},
  });

  factory ApprovalCard.fromJson(Map<String, dynamic> j) => ApprovalCard(
    id: j['id']?.toString() ?? '',
    title: j['title']?.toString() ?? '',
    type: j['type']?.toString(),
    status: j['status']?.toString() ?? '',
    op: j['op']?.toString(),
    amount: j['amount']?.toString(),
    currency: j['currency']?.toString(),
    due: j['due']?.toString(),
    reason: j['reason']?.toString(),
    target: DeepTarget.fromJson(j['target']),
    recordVersion: j['record_version']?.toString(),
    createdAt: j['created_at']?.toString(),
    expiresAt: j['expires_at']?.toString(),
    waitingOn: j['waiting_on']?.toString(),
    canDecide: j['can_decide'] == true,
    decidedAt: j['decided_at']?.toString(),
    masked: {...J(j).strings('masked')},
  );

  final String id;
  final String title;
  final String? type;
  final String status;

  /// `e` تعديل | `d` حذف.
  final String? op;

  /// المبلغ نص عشري خادمي — يُعرض عبر Decimal، لا يُحسب محلياً (§81).
  final String? amount;
  final String? currency;
  final String? due;
  final String? reason;
  final DeepTarget? target;
  final String? recordVersion;
  final String? createdAt;

  /// آخر يوم يُحسم فيه — حين تعمل المنشأة بمهلة.
  final String? expiresAt;

  /// عند من الدور في طلب قدمته: «فلان (الخطوة 2 من 3)».
  final String? waitingOn;
  final bool canDecide;
  final String? decidedAt;

  /// ما حُجب عن القارئ بأسماء حقوله: `amount` خالياً هنا ليس «لا مبلغ».
  final Set<String> masked;
}

/// تفصيل الطلب: بطاقته، وما يُحسم به القرار. وكل مفتاح زاد بعد أول إصدار
/// اختياري: خادم أقدم لا يرسله فلا تُعرض له جملة ولا زر.
class ApprovalSheet {
  ApprovalSheet(this.j) : card = ApprovalCard.fromJson(j.m);

  final J j;
  final ApprovalCard card;

  bool get canDecide => card.canDecide;

  /// خادم لا يقول `can_reject` يجعل القرارين واحداً.
  bool get canReject =>
      j.m.containsKey('can_reject') ? j.b('can_reject') : canDecide;

  J get chain => j.o('chain');
  bool get ordered => j.has('chain');

  /// الدور عند غيره، والموافقة هنا تأخذ خطوته.
  String? get insteadOf => chain.s('instead_of');

  /// لماذا لا يعتمد هذا القارئ — بجملة الخادم.
  String? get blocked => j.s('decide_blocked') ?? chain.s('blocked');

  /// من قدمه. `requested_by` معرّف حساب، والاسم في سيرته وحدها.
  String? get requester => j
      .l('history')
      .where((e) => e.str('action') == 'requested')
      .map((e) => e.s('by'))
      .firstOrNull;

  /// الحكم النهائي من رمز آخر حسم في السيرة. ومن نص الحال حين لا رمز: خادم
  /// أقدم، أو طلب حُسم قبل أن تُكتب السيرة. و`null`: لم يُحسم، أو أُعيد فتحه.
  bool? get verdict {
    if (j.m.containsKey('history')) {
      if (card.decidedAt == null) return null;
      for (final e in j.l('history').reversed) {
        switch (e.str('action')) {
          case 'approved':
            return true;
          case 'rejected':
            return false;
        }
      }
    }
    return switch (card.status) {
      'معتمد' => true,
      'مرفوض' => false,
      _ => null,
    };
  }

  /// ما قرأه من يحسم: يعود مع قراره فلا يُحسم غيره.
  Map<String, dynamic> get seen => {
    'seen_digest': ?j.s('content_digest'),
    if (ordered) 'seen_step': chain.i('step'),
  };
}

class ApprovalDecision {
  const ApprovalDecision({
    required this.code,
    required this.message,
    this.status,
  });

  factory ApprovalDecision.fromJson(J d) => ApprovalDecision(
    code: d.str('code'),
    message: d.str('message'),
    status: d.o('approval').s('status'),
  );

  /// `approved | step_approved | rejected | withdrawn | taken_back`.
  final String code;
  final String message;
  final String? status;

  /// سُجلت خطوة وانتقل الدور: الطلب لم يُعتمد بعد.
  bool get stepOnly => code == 'step_approved';
}

class ApprovalRepository extends FeatureApi {
  ApprovalRepository(super.api);

  Future<ListPage<ApprovalCard>> pending({int page = 1, int per = 25}) =>
      api.getList(
        'approvals',
        ApprovalCard.fromJson,
        query: {'page': '$page', 'per': '$per'},
      );

  /// ما قدمته أنا ولم يُحسم. خادم لا يعرف السؤال يعيد طابور المعتمد، فيُعرف من
  /// صدى السؤال في `meta` ولا يُعرض طابور غيري على أنه طلباتي.
  Future<ListPage<ApprovalCard>?> mine({int page = 1, int per = 25}) async {
    final p = await api.getList(
      'approvals',
      ApprovalCard.fromJson,
      query: {'mine': '1', 'page': '$page', 'per': '$per'},
    );
    return p.meta['mine'] == true ? p : null;
  }

  Future<ApprovalSheet> show(String id) async {
    final d = await read('approvals/$id');
    if (!d.has('approval')) complete(d.m, const ['id']);
    complete(d.m, const [
      'approval.history.*.at',
      'approval.chain.steps.*.state',
      'approval.chain.steps.*.able',
    ]);
    return ApprovalSheet(d.has('approval') ? d.o('approval') : d);
  }

  /// الحسم قابل لإعادة المحاولة ⇒ Idempotency-Key ثابت للقرار الواحد (§58).
  /// التقادم ⇒ `VERSION_CONFLICT`، والتصعيد ⇒ `STEP_UP_REQUIRED` (يعالجهما
  /// المستدعي عرضاً). و[seen] ما كان معروضاً على من حسم.
  Future<ApprovalDecision> decide(
    String id, {
    required bool approve,
    String? note,
    Map<String, dynamic> seen = const {},
    String? idempotencyKey,
  }) async => ApprovalDecision.fromJson(
    J(
      await api.sendOnce(
        'POST',
        'approvals/$id/${approve ? 'approve' : 'reject'}',
        body: {if (note != null && note.isNotEmpty) 'note': note, ...seen},
        idempotencyKey: idempotencyKey,
      ),
    ),
  );

  /// صاحب الطلب يسحبه قبل أن يُحسم.
  Future<ApprovalDecision> withdraw(String id, String? note) async =>
      ApprovalDecision.fromJson(
        await write('POST', 'approvals/$id/withdraw', {'note': note}),
      );

  /// استرجاع قرار لم يُبنَ عليه شيء، بسبب مذكور.
  Future<ApprovalDecision> takeBack(String id, String reason) async =>
      ApprovalDecision.fromJson(
        await write('POST', 'approvals/$id/take-back', {'reason': reason}),
      );
}
