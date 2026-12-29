/// الدخول + MFA (§32 §33) — تدفق العقد الفعلي، والتفريع على `code` حصراً.
library;

import 'package:flutter/material.dart';

import '../../design/icons.dart';

import '../../app/di/app_scope.dart';
import '../../core/auth/auth_repository.dart';
import '../../core/errors/api_exception.dart';
import '../../core/ui/async_view.dart';
import '../../design/art.dart';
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

  bool _busy = false;
  bool _visible = false;
  String? _error;
  LoginMfaChallenge? _challenge;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context)!;
    if (_challenge == null && !(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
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
          code: _code.text.trim(),
        );
      }
      if (!mounted) return;
      switch (outcome) {
        case final LoginMfaChallenge challenge:
          setState(() => _challenge = challenge);
        case LoginSession(:final tokens):
          final platform = Theme.of(context).platform == TargetPlatform.iOS
              ? 'ios'
              : 'android';
          await c.session.adopt(tokens);
          await c.launch.onSignedIn();
          // تسجيل الدفع إن كان المزود مهيأ — صامت وصادق (§74).
          await c.push.registerIfPossible(platform: platform);
      }
    } on ApiException catch (e) {
      setState(() {
        if (_challenge != null && e.code == ApiErrorCode.mfaRequired) {
          // رمز خاطئ ضمن التحدي الحي — يبقى في شاشة الرمز.
          _error = e.message.isNotEmpty ? e.message : l.mfaHint;
        } else if (_challenge != null) {
          // انتهت مهلة التحدي — عودة لبيانات الدخول.
          _challenge = null;
          _error = l.mfaExpired;
        } else {
          _error = describeError(context, e);
        }
      });
    } on NetworkException {
      setState(() => _error = l.errNetwork);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final mfa = _challenge != null;
    final c = context.lyn;
    return Scaffold(
      backgroundColor: c.petrol,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Gap.l),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LynMark(size: 64, onDark: true),
                    ),
                    const SizedBox(height: Gap.l),
                    Text(
                      mfa ? l.mfaTitle : l.loginTitle,
                      style: context.text.headlineSmall!.copyWith(
                        color: c.onPetrol,
                      ),
                    ),
                    Text(
                      mfa ? l.mfaHint : l.loginSubtitle,
                      style: context.text.bodyMedium!.copyWith(
                        color: c.onPetrolSoft,
                      ),
                    ),
                    const SizedBox(height: Gap.xl),
                    Panel(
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
                              decoration: InputDecoration(
                                labelText: l.loginEmail,
                              ),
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
                                  onPressed: () =>
                                      setState(() => _visible = !_visible),
                                ),
                              ),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? l.loginRequired
                                  : null,
                              onFieldSubmitted: (_) => _submit(),
                            ),
                          ] else ...[
                            TextFormField(
                              controller: _code,
                              autofocus: true,
                              keyboardType: TextInputType.number,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.center,
                              autofillHints: const [AutofillHints.oneTimeCode],
                              decoration: InputDecoration(labelText: l.mfaCode),
                              onFieldSubmitted: (_) => _submit(),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: Gap.m),
                            NoticeBar(
                              _error!,
                              tone: Tone.bad,
                              icon: LynIcons.circleAlert,
                            ),
                          ],
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _busy ? null : _submit,
                            child: _busy
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(mfa ? l.actionConfirm : l.actionLogin),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
