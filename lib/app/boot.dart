/// الإقلاع: تركيب التطبيق ثم عرضه، وما يعطله يُقال ويُعاد بدل شاشة بيضاء.
library;

import 'package:flutter/material.dart';

import '../core/ui/async_view.dart';
import '../design/theme.dart';
import '../l10n/app_localizations.dart';
import 'di/app_scope.dart';

/// [show] يعرض التطبيق أو شاشة العطل. وعطل سبق إقلاعاً نجح يصل مركز الأخطاء إن
/// كانت له جلسة، من الذاكرة وحدها.
Future<void> bootApp({
  required Future<AppContainer> Function() boot,
  required void Function(Widget app) show,
  required Widget Function(AppContainer c) app,
}) async {
  (Object, StackTrace)? failed;
  Future<void> start() async {
    final AppContainer c;
    try {
      c = await boot();
    } on Object catch (e, s) {
      failed = (e, s);
      // شاشة جديدة لكل محاولة: زرها يعود حياً.
      show(BootFailed(key: UniqueKey(), error: e, onRetry: start));
      return;
    }
    c.faults.listen();
    show(app(c));
    if (failed case (final e, final s)?) c.faults.report(e, s);
  }

  await start();
}

class BootFailed extends StatefulWidget {
  const BootFailed({super.key, required this.error, required this.onRetry});

  final Object error;
  final Future<void> Function() onRetry;

  @override
  State<BootFailed> createState() => _BootFailedState();
}

class _BootFailedState extends State<BootFailed> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    // لغة التطبيق المبدئية: المختارة في إعدادات لم تُقرأ بعد.
    locale: const Locale('ar'),
    theme: lynTheme(Brightness.light),
    darkTheme: lynTheme(Brightness.dark),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SafeArea(
        child: ErrorView(
          error: widget.error,
          onRetry: _busy
              ? null
              : () {
                  setState(() => _busy = true);
                  widget.onRetry();
                },
        ),
      ),
    ),
  );
}

/// مكان جزء لم يُرسم: يُقال ذلك، لا مربع رمادي بلا كلام.
class BrokenPart extends StatelessWidget {
  const BrokenPart({super.key});

  @override
  Widget build(BuildContext context) {
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations);
    if (l == null) return const SizedBox.shrink();
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(l.stateError, maxLines: 3, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
