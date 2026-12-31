/// مدير الجلسة — رمز الوصول في الذاكرة، والتحديث **عملية واحدة متسلسلة** (§36).
///
/// رمز التحديث الخادمي **يستهلك لمرة** ويتدور: خمسة طلبات تصادف 401 معاً يجب أن
/// تنتظر تدويراً واحداً لا أن ترسل خمسة تحديثات بالرمز نفسه (إعادة استعمال رمز
/// مدوَّر = إشارة هجوم تبطل العائلة كلها خادمياً). التسلسل هنا بنيوي:
/// [refreshNow] يشارك Future واحداً لكل المنتظرين.
///
/// بعد نجاح التدوير يُستبدل الزوج المخزن ذرياً (§37). `REFRESH_TOKEN_INVALID`
/// أو `SESSION_REVOKED` ⇒ مسح الاعتماد والعودة للمصادقة — لا يُعاد الرمز القديم.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../errors/api_exception.dart';
import '../security/redacting_logger.dart';
import 'session_tokens.dart';
import 'token_store.dart';

enum SessionEndReason { loggedOut, expired, revoked, restricted }

/// منفذ نداء التحديث الفعلي — يحقنه التوصيل (AuthRepository عبر ApiClient بلا
/// اعتراض مصادقة) لكسر الدور بين المدير والعميل.
typedef RefreshExecutor = Future<SessionTokens> Function(String refreshToken);

class SessionManager extends ChangeNotifier {
  SessionManager({required SessionTokenStore tokenStore, RedactingLogger? log})
    : _store = tokenStore,
      _log = log ?? RedactingLogger();

  final SessionTokenStore _store;
  final RedactingLogger _log;

  RefreshExecutor? refreshExecutor;

  SessionTokens? _tokens;
  Future<void>? _inflightRefresh;
  final _ends = StreamController<SessionEndReason>.broadcast();

  /// نهايات الجلسة (انتهاء/إبطال/خروج) — يستمع لها الموجه لإعادة التوجيه.
  Stream<SessionEndReason> get endEvents => _ends.stream;

  /// قُرئ المخزن أول مرة: قبلها لا يُعرف أله جلسة أم لا.
  Future<void> get restored => _restored.future;
  bool get isRestored => _restored.isCompleted;
  final _restored = Completer<void>();

  /// يتغير متى انتهت الجلسة أو بدأت غيرها، لا بالتدوير: طلب بدأ قبله ليس لمن دخل بعده.
  int get epoch => _epoch;
  int _epoch = 0;

  bool get hasSession => _tokens != null;
  String? get accessToken => _tokens?.accessToken;
  String? get sessionId => _tokens?.sessionId;

  /// كتابات المخزن واحدة بعد واحدة: محو الخروج لا تسبقه كتابة بدأت قبله.
  Future<void>? _storing;
  Future<T> _stored<T>(Future<T> Function() op) async {
    final before = _storing, mine = Completer<void>();
    _storing = mine.future;
    if (before != null) await before;
    try {
      return await op();
    } finally {
      if (identical(_storing, mine.future)) _storing = null;
      mine.complete();
    }
  }

  /// جلسة غير التي كانت: ما بدأته الأولى، والتدوير منه، ليس للثانية.
  void _turn() {
    _epoch++;
    _tokens = null;
    _inflightRefresh = null;
  }

  /// تبني زوجاً جديداً (دخول/MFA): استبدال ذري في المخزن الآمن ثم الذاكرة.
  Future<void> adopt(SessionTokens t) {
    _turn();
    return _replace(t, _epoch);
  }

  /// يكتب الزوج لجلسته وحدها: إن انتهت قبل كتابته أو أثناءها لم يعد.
  Future<void> _replace(SessionTokens t, int epoch) => _stored(() async {
    if (_epoch != epoch) throw ApiException.sessionGone();
    final rotated = _tokens != null;
    // المُدوَّر استُهلك سلفه: يحل محله في الذاكرة ولو تعذرت كتابته، فإعادة
    // السلف تُبطل العائلة كلها.
    if (rotated) _tokens = t;
    try {
      await _store.replace(t);
    } on Object {
      if (!rotated) rethrow;
      _log.warn('تعذر حفظ الجلسة المدوَّرة');
    }
    if (_epoch != epoch) throw ApiException.sessionGone();
    _tokens = t;
    notifyListeners();
  });

  /// استرجاع الجلسة عند الإقلاع البارد.
  Future<bool> restore() async {
    final epoch = _epoch;
    final read = await _stored(_store.read);
    if (_epoch == epoch) _tokens = read;
    if (!_restored.isCompleted) _restored.complete();
    return _tokens != null;
  }

  /// رمز وصول صالح للطلب القادم — يجدد استباقياً إن كان منتهياً.
  Future<String?> freshAccessToken() async {
    final t = _tokens;
    if (t == null) return null;
    if (!t.accessExpired()) return t.accessToken;
    await refreshNow();
    return _tokens?.accessToken;
  }

  /// التدوير المتسلسل: مشاركة عملية واحدة بين كل المتزامنين (§36).
  Future<void> refreshNow() {
    final inflight = _inflightRefresh;
    if (inflight != null) return inflight;
    late final Future<void> run;
    run = _doRefresh().whenComplete(() {
      if (identical(_inflightRefresh, run)) _inflightRefresh = null;
    });
    _inflightRefresh = run;
    return run;
  }

  /// انتهى التدوير الدائر إن كان، نجح أو لم ينجح.
  Future<void> get settled async {
    try {
      await _inflightRefresh;
    } on Object {
      // يقوله من بدأه.
    }
  }

  Future<void> _doRefresh() async {
    final t = _tokens, epoch = _epoch;
    final exec = refreshExecutor;
    if (t == null || exec == null) {
      throw StateError('لا جلسة أو لا منفذ تحديث');
    }
    try {
      final fresh = await exec(t.refreshToken);
      await _replace(fresh, epoch); // §37: استبدال ذري — القديم مات
      _log.info('تدوير جلسة ناجح');
    } on ApiException catch (e) {
      if (_epoch != epoch) rethrow; // رفض رمز من خرج لا يُخرج من دخل بعده
      if (e.code == ApiErrorCode.refreshTokenInvalid ||
          e.code == ApiErrorCode.sessionRevoked ||
          e.code == ApiErrorCode.unauthenticated ||
          e.policy != null) {
        // والسياسة غير المستوفاة أبطلت الجلسة خادمياً: الدخول يقول سببها.
        // §37/§38: لا إعادة للرمز القديم — مسح والعودة للمصادقة.
        await end(
          e.policy != null
              ? SessionEndReason.restricted
              : e.code == ApiErrorCode.sessionRevoked
              ? SessionEndReason.revoked
              : SessionEndReason.expired,
        );
      }
      rethrow;
    }
  }

  /// إنهاء الجلسة محلياً (بعد logout خادمي أو حكم إبطال) وبث السبب.
  Future<void> end(SessionEndReason reason) async {
    _turn();
    await _stored(_store.clear);
    _ends.add(reason);
    notifyListeners();
  }

  @override
  void dispose() {
    _ends.close();
    super.dispose();
  }
}
