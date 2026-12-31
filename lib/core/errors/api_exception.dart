/// نموذج خطأ API الواحد — التفريع على `code` الآلي حصراً، لا على نص الرسالة.
///
/// الغلاف الخادمي: `{error, code, message, details, request_id}` + ترويستا
/// `X-Error-Code` و`X-Request-Id` (عقد `Api::error`). `request_id` يُحفظ دائماً
/// للعرض التقني والدعم.
library;

/// الأكواد الآلية المعروفة لعقد `/api/mobile/v1` (سجل القدرات: error_codes).
enum ApiErrorCode {
  unauthenticated('UNAUTHENTICATED'),
  accountRestricted('ACCOUNT_RESTRICTED'),
  forbidden('FORBIDDEN'),
  insufficientScope('INSUFFICIENT_SCOPE'),
  resourceNotFound('RESOURCE_NOT_FOUND'),
  methodNotAllowed('METHOD_NOT_ALLOWED'),
  validationFailed('VALIDATION_FAILED'),
  conflict('CONFLICT'),
  versionConflict('VERSION_CONFLICT'),
  approvalRequired('APPROVAL_REQUIRED'),
  idempotencyInProgress('IDEMPOTENCY_IN_PROGRESS'),
  idempotencyKeyReused('IDEMPOTENCY_KEY_REUSED'),
  payloadTooLarge('PAYLOAD_TOO_LARGE'),
  locked('LOCKED'),
  stepUpRequired('STEP_UP_REQUIRED'),
  rateLimited('RATE_LIMITED'),
  businessRuleViolation('BUSINESS_RULE_VIOLATION'),
  integrationUnavailable('INTEGRATION_UNAVAILABLE'),
  maintenance('MAINTENANCE'),
  lockdown('LOCKDOWN'),
  serviceUnavailable('SERVICE_UNAVAILABLE'),
  internalError('INTERNAL_ERROR'),
  mfaRequired('MFA_REQUIRED'),
  refreshTokenInvalid('REFRESH_TOKEN_INVALID'),
  sessionRevoked('SESSION_REVOKED'),
  appUpdateRequired('APP_UPDATE_REQUIRED'),

  /// لا يرسله الخادم: رد وصل بلا مفتاح تُبنى عليه الشاشة.
  incompleteReply('INCOMPLETE_REPLY'),

  /// كود لم يعرفه هذا الإصدار — يُعامل معاملة خطأ عام دون انهيار.
  unknown('UNKNOWN');

  const ApiErrorCode(this.wire);

  /// القيمة كما تصل على السلك.
  final String wire;

  static ApiErrorCode parse(String? raw) {
    if (raw == null || raw.isEmpty) return ApiErrorCode.unknown;
    for (final c in ApiErrorCode.values) {
      if (c.wire == raw) return c;
    }
    return ApiErrorCode.unknown;
  }
}

class ApiException implements Exception {
  ApiException({
    required this.code,
    required this.httpStatus,
    this.message = '',
    this.details = const {},
    this.requestId,
    this.rawCode,
    this.maybeDone = false,
  });

  /// انتهت الجلسة التي بدأت الطلب: لا يُرسل باسم غيرها، ورده ليس لها.
  factory ApiException.sessionGone() => ApiException(
    code: ApiErrorCode.unauthenticated,
    httpStatus: 401,
    message: 'انتهت جلسة الطلب',
  );

  /// الرد نفسه بعد محاولة ضاع ردها.
  ApiException afterLost() => ApiException(
    code: code,
    httpStatus: httpStatus,
    message: message,
    details: details,
    requestId: requestId,
    rawCode: rawCode,
    maybeDone: true,
  );

  final ApiErrorCode code;
  final int httpStatus;

  /// الرسالة العربية الخادمية — **للعرض فقط**، لا يُفرَّع عليها.
  final String message;
  final Map<String, dynamic> details;
  final String? requestId;

  /// الكود الخام كما ورد (يفيد حين يكون [code] == unknown).
  final String? rawCode;

  /// محاولة قبل هذا الرد وصلت ولم يعد ردها: قد تكون هي التي نُفذت.
  final bool maybeDone;

  /// عُرف مصير الكتابة: رُدّت ولم تُنفذ. وما سواه قد يكون نُفذ.
  bool get settled =>
      !maybeDone &&
      httpStatus < 500 &&
      code != ApiErrorCode.idempotencyInProgress;

  /// أخطاء 422 لكل حقل — الخادم يرسلها `details = {field: [msgs]}` مباشرة،
  /// ويُقبل الشكل المتداخل `details.errors` أيضاً.
  Map<String, List<String>> get fieldErrors {
    final nested = details['errors'];
    final errs = nested is Map ? nested : details;
    return {
      for (final e in errs.entries)
        if (e.value is List)
          e.key.toString(): [for (final m in e.value as List) m.toString()],
    };
  }

  /// تعارض النسخة: `details = {current_version, your_version}`.
  int? get serverVersion => switch (details['current_version']) {
    final int v => v,
    final String s => int.tryParse(s),
    _ => null,
  };

  /// تحدي MFA عند `MFA_REQUIRED`.
  String? get mfaChallengeId => details['challenge_id']?.toString();
  List<String> get mfaMethods => (details['methods'] as List? ?? const [])
      .map((e) => e.toString())
      .toList();

  /// ما قاله الخادم عن رمزٍ لم يُقبل: `code_required` · `code_invalid` ·
  /// `challenge_expired`، أو `null` من خادم لا يقوله.
  String? get mfaReason => details['reason']?.toString();

  /// سياسة لا تُستوفى من التطبيق فلا جلسة قبلها (428 بلا غرض تصعيد):
  /// `must_change_password` · `auth.2fa_required_priv` · غيرها مما يُضاف.
  String? get policy => code == ApiErrorCode.stepUpRequired
      ? details['policy']?.toString()
      : null;

  /// وجهة الموافقة المصفوفة عند `APPROVAL_REQUIRED` (202): `details.approval`.
  Map<String, dynamic>? get approvalTarget => details['approval'] is Map
      ? (details['approval'] as Map).cast<String, dynamic>()
      : null;

  bool get isAuthError =>
      code == ApiErrorCode.unauthenticated ||
      code == ApiErrorCode.sessionRevoked ||
      code == ApiErrorCode.refreshTokenInvalid;

  @override
  String toString() =>
      'ApiException(${code.wire}${code == ApiErrorCode.unknown ? '/$rawCode' : ''} '
      'http=$httpStatus rid=$requestId)';
}

/// فشل نقل (شبكة/مهلة/انقطاع) — قابل لإعادة المحاولة حيث يكون ذلك آمناً.
class NetworkException implements Exception {
  NetworkException(this.message, {this.cause, this.maybeDone = false});

  /// كتابة خرجت من الجهاز ولم يعد ردها: قد تكون نُفذت.
  final bool maybeDone;
  final String message;
  final Object? cause;

  @override
  String toString() => 'NetworkException: $message';
}
