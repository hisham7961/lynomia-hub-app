/// زوج رموز جلسة الجوال كما تعيده `auth/login`/`auth/mfa/verify`/`auth/refresh`.
library;

class SessionTokens {
  const SessionTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.sessionId,
    required this.installationId,
    this.accessExpiresAt,
    this.refreshExpiresAt,
    this.refreshAttempt,
  });

  factory SessionTokens.fromJson(Map<String, dynamic> json) => SessionTokens(
    accessToken: json['access_token'] as String,
    refreshToken: json['refresh_token'] as String,
    sessionId: json['session_id']?.toString() ?? '',
    installationId: json['installation_id']?.toString() ?? '',
    // المدة قبل الموعد: ساعة جهاز متقدمة تجعل كل رمز منتهياً فيُدوَّر كل طلب.
    accessExpiresAt: switch (json['access_expires_in']) {
      final num s => DateTime.now().add(Duration(seconds: s.toInt())),
      _ => DateTime.tryParse(json['access_expires_at']?.toString() ?? ''),
    },
    refreshExpiresAt: DateTime.tryParse(
      json['refresh_expires_at']?.toString() ?? '',
    ),
    refreshAttempt: json['refresh_attempt'] as String?,
  );

  final String accessToken;
  final String refreshToken;
  final String sessionId;
  final String installationId;
  final DateTime? accessExpiresAt;
  final DateTime? refreshExpiresAt;

  /// سر محاولة تدوير هذا الزوج، يُكتب قبل إرسالها ويزول مع الزوج: إن ضاع ردها
  /// أُعيدت به هو نفسه فيعرف الخادم أنها هي، لا سارق يعيد رمزاً مستهلكاً.
  final String? refreshAttempt;

  SessionTokens trying(String attempt) => SessionTokens(
    accessToken: accessToken,
    refreshToken: refreshToken,
    sessionId: sessionId,
    installationId: installationId,
    accessExpiresAt: accessExpiresAt,
    refreshExpiresAt: refreshExpiresAt,
    refreshAttempt: attempt,
  );

  bool accessExpired({Duration slack = const Duration(seconds: 20)}) {
    final exp = accessExpiresAt;
    if (exp == null) return false;
    return DateTime.now().toUtc().add(slack).isAfter(exp.toUtc());
  }
}
