/// الدخول + MFA (§32 §33) — تدفق العقد الفعلي، والتفريع على `code` حصراً.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/di/app_scope.dart';
import '../../core/auth/auth_repository.dart';
import '../../core/auth/recovery_code.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/writing.dart';
import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.initialEmail, this.justActivated = false});

  /// تعبئة مسبقة بعد تفعيل الحساب (§13) — البريد فقط، لا كلمة أبداً.
  final String? initialEmail;
  final bool justActivated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail ?? '');
  final _password = TextEditingController();
  final _code = TextEditingController();

  /// رمز الاسترداد: يعيش هنا حتى يُرسل، ويُمحى حين تُغادر خانته.
  final _spare = TextEditingController();

  bool _busy = false;
  bool _visible = false;
  String? _error;

  /// الحساب صحيح وينقصه ما لا يُستوفى إلا على الويب: ما هو، وأين.
  String? _policy;
  LoginMfaChallenge? _challenge;

  /// ليس معه هاتفه: خانة رمز الاسترداد بدل رمز التطبيق.
  bool _noPhone = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    _spare.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    final l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
      _policy = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final c = AppScope.of(context);
    try {
      final LoginOutcome outcome;
      if (_challenge == null) {
        outcome = await c.auth.login(
          email: _email.text.trim(),
          password: _password.text,
          locale: Localizations.localeOf(context).languageCode,
          timezone: DateTime.now().timeZoneName,
        );
      } else {
        outcome = await c.auth.mfaVerify(
          challengeId: _challenge!.challengeId,
          code: _noPhone ? _spare.text : _code.text.trim(),
        );
      }
      if (!mounted) return;
      switch (outcome) {
        case final LoginMfaChallenge challenge:
          setState(() => _challenge = challenge);
        case LoginSession(:final tokens, :final recoveryLeft):
          _code.clear();
          _spare.clear();
          await c.session.adopt(tokens);
          // الجاهزية تطلق تسجيل الدفع عبر PushCoordinator، للدخول وللجلسة
          // المستعادة معاً (§74).
          await c.launch.onSignedIn();
          // خارج هذه الشاشة وقد غادرها: كم بقي له، ليجدد قائمته قبل أن تنفد.
          if (recoveryLeft != null) {
            messenger.showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 12),
                showCloseIcon: true,
                content: Text(l.mfaRecoveryLeft(recoveryLeft)),
              ),
            );
          }
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _refused(e));
    } on NetworkException {
      if (mounted) setState(() => _error = l.errNetwork);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// رفض الخادم بكوده: أيبقى في خطوة الرمز أم يعيد الدخول؟
  void _refused(ApiException e) {
    final l = AppLocalizations.of(context)!;
    final challenge = _challenge;
    if (e.policy != null) {
      _password.clear(); // تتغير على الويب، أو يُدخل بها من جديد
      _restart(switch (e.policy) {
        'must_change_password' => l.loginMustChange,
        'auth.2fa_required_priv' => l.loginMust2fa,
        _ => e.message.isNotEmpty ? e.message : l.errServer,
      });
      _policy = e.policy;
      return;
    }
    if (challenge == null) {
      _error = describeError(context, e);
      return;
    }
    switch (e.code) {
      case ApiErrorCode.mfaRequired:
        final left = challenge.refused(e);
        if (left == null) return _restart(l.mfaExpired);
        _challenge = left;
        _error = _noPhone
            ? l.mfaRecoveryBad
            : e.message.isNotEmpty
            ? e.message
            : l.mfaHint;
      case ApiErrorCode.unauthenticated:
        _restart(l.mfaExpired);
      case ApiErrorCode.accountRestricted || ApiErrorCode.lockdown:
        _restart(describeError(context, e));
      default:
        // خنق أو عطل: لم يُحكم على الرمز، والتحدي حي.
        _error = describeError(context, e);
    }
  }

  void _restart(String why) {
    _challenge = null;
    _switch(noPhone: false);
    _error = why;
  }

  void _switch({required bool noPhone}) {
    _noPhone = noPhone;
    _error = null;
    _code.clear();
    _spare.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final mfa = _challenge != null;
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, box) {
          // لوحي/عرضي: الهوية بجانب النموذج؛ هاتف: فوقه.
          final wide = box.maxWidth >= 840;
          final intro = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LynMark(size: 64, onDark: true),
              const SizedBox(height: Gap.l),
              Text(
                mfa ? l.mfaTitle : l.loginTitle,
                style: context.text.headlineMedium!.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: Gap.xs),
              Text(
                !mfa
                    ? l.loginSubtitle
                    : _noPhone
                    ? l.mfaRecoveryHint
                    : l.mfaHint,
                style: context.text.bodyLarge!.copyWith(
                  color: const Color(0xFFB9BBC4),
                ),
              ),
            ],
          );
          final form = _fields(context, l, mfa);
          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Gap.xl),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 960 : 440),
                  child: wide
                      ? Row(
                          children: [
                            Expanded(child: intro),
                            const SizedBox(width: Gap.xxl),
                            Expanded(child: form),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            intro,
                            const SizedBox(height: Gap.xl),
                            form,
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _fields(BuildContext context, AppLocalizations l, bool mfa) => Form(
    key: _form,
    child: Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.justActivated && !mfa) ...[
            NoticeBar(
              l.activationDone,
              tone: Tone.ok,
              icon: LynIcons.circleCheck,
            ),
          ],
          if (!mfa) ...[
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(labelText: l.loginEmail),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return l.loginRequired;
                }
                if (!v.contains('@')) {
                  return l.loginInvalidEmail;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: !_visible,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                labelText: l.loginPassword,
                suffixIcon: IconButton(
                  tooltip: l.loginShowPassword,
                  isSelected: _visible,
                  icon: const Icon(LynIcons.eye),
                  onPressed: () => setState(() => _visible = !_visible),
                ),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? l.loginRequired : null,
              onFieldSubmitted: (_) => _submit(),
            ),
          ] else if (_noPhone) ...[
            TextFormField(
              key: const ValueKey('recovery'),
              controller: _spare,
              autofocus: true,
              // لا تتعلمه لوحة المفاتيح ولا تصححه، ولا يعرض الجهاز حفظه.
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              textCapitalization: TextCapitalization.characters,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              inputFormatters: [latinDigits, RecoveryCode.formatter],
              decoration: InputDecoration(
                labelText: l.mfaRecovery,
                hintText: RecoveryCode.shape,
              ),
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              validator: (v) =>
                  RecoveryCode.complete(v ?? '') ? null : l.mfaRecoveryShort,
              onFieldSubmitted: (_) => _submit(),
            ),
          ] else ...[
            TextFormField(
              key: const ValueKey('code'),
              controller: _code,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [latinDigits],
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              autofillHints: const [AutofillHints.oneTimeCode],
              decoration: InputDecoration(labelText: l.mfaCode),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l.loginRequired : null,
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: Gap.m),
            NoticeBar(
              _error!,
              tone: _policy == null ? Tone.bad : Tone.warn,
              icon: _policy == null ? LynIcons.circleAlert : LynIcons.lock,
            ),
            if (_policy != null)
              OutlinedButton.icon(
                onPressed: () => launchUrl(
                  AppScope.of(context).env.apiRoot,
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(LynIcons.externalLink, size: 18),
                label: Text(l.loginOpenWeb),
              ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    !mfa
                        ? l.actionLogin
                        : _noPhone
                        ? l.mfaRecoverySubmit
                        : l.actionConfirm,
                  ),
          ),
          if (_challenge?.hasRecovery ?? false) ...[
            const SizedBox(height: Gap.s),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() => _switch(noPhone: !_noPhone)),
              child: Text(_noPhone ? l.mfaUseApp : l.mfaNoPhone),
            ),
          ],
        ],
      ),
    ),
  );
}
