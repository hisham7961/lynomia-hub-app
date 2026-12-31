/// جذر التطبيق — عربي RTL أولاً (§23 §24): الاتجاه يقوده locale لا قسر.
library;

import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../core/auth/session_manager.dart';
import '../core/links/deep_link.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import '../l10n/app_localizations.dart';
import '../features/launch/launch_gate_screen.dart';
import 'bootstrap/launch_controller.dart';
import 'bootstrap/push_coordinator.dart';
import 'di/app_scope.dart';
import 'router/app_router.dart';

class LynomiaApp extends StatefulWidget {
  const LynomiaApp({
    super.key,
    required this.container,
    this.listenAppLinks = true,
  });

  final AppContainer container;

  /// تعطيل الاستماع في الاختبارات (لا قناة منصة).
  final bool listenAppLinks;

  @override
  State<LynomiaApp> createState() => _LynomiaAppState();
}

class _LynomiaAppState extends State<LynomiaApp> {
  late final GoRouter _router = buildRouter(widget.container);
  late final _back = _GatedBack(widget.container.launch);
  StreamSubscription<PushBanner>? _bannerSub;
  StreamSubscription<Uri>? _linkSub;
  StreamSubscription<SessionEndReason>? _sessionSub;
  final _messages = GlobalKey<ScaffoldMessengerState>();
  Locale _locale = const Locale('ar');
  ThemeMode _themeMode = ThemeMode.system;
  static final _light = lynTheme(Brightness.light);
  static final _dark = lynTheme(Brightness.dark);

  @override
  void initState() {
    super.initState();
    registerLynomiaLicenses();
    // أرقام التواريخ كأرقام المبالغ والأعداد — خانة واحدة في الشاشة كلها.
    DateFormat.useNativeDigitsByDefaultFor('ar', false);
    final c = widget.container;
    c.faults.screenOf = () => screenTemplate(_router);
    c.launch
      ..addListener(_activate)
      ..start();
    // الإقلاع والاستئناف: صحة مقيدة، شارة حية، مزامنة القابل للتخبئة (§45 §60).
    c.resume.attach();
    _restorePrefs();
    // الملاحة الواردة (رابط/إشعار) تُسلَّم بعد الجاهزية.
    c.inbox.attachNavigator(_openLocation);
    _bannerSub = c.pushCoordinator.banners.listen(_showBanner);
    unawaited(c.pushCoordinator.attach());
    if (widget.listenAppLinks) _wireDeepLinks();
    // انتهاء/إبطال الجلسة أثناء الاستخدام ⇒ عودة للدخول (§38 §90).
    _sessionSub = c.session.endEvents.listen((reason) {
      // رسالة عائمة قد تسمي ملفاً أو سجلاً: لا تبقى لمن يدخل بعده.
      _messages.currentState?.clearSnackBars();
      if (reason != SessionEndReason.loggedOut) unawaited(c.onSessionLost());
    });
  }

  @override
  void dispose() {
    widget.container.launch.removeListener(_activate);
    widget.container.resume.detach();
    widget.container.pushCoordinator.detach();
    _bannerSub?.cancel();
    _linkSub?.cancel();
    _sessionSub?.cancel();
    super.dispose();
  }

  Future<void> _restorePrefs() async {
    final prefs = widget.container.prefs;
    final locale = await prefs.get('locale');
    final theme = await prefs.get('theme');
    if (!mounted) return;
    setState(() {
      if (locale is String && locale.isNotEmpty) _locale = Locale(locale);
      _themeMode = switch (theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    });
  }

  /// روابط عالمية/عميقة من حالة باردة وحية (§76 §90). التيار وحده: يبدأ
  /// بالرابط الذي أطلق التطبيق، وقراءته أيضاً بـ`getInitialLink` تفتحه مرتين.
  void _wireDeepLinks() {
    _linkSub = AppLinks().uriLinkStream.listen(openLink, onError: (_) {});
  }

  /// غير المطابق يُتجاهل. التفعيل عام يسبق الدخول فيُفتح فوراً، وما سواه
  /// ينتظر الجاهزية في الصندوق كي لا تبتلعه إعادة التوجيه للدخول.
  @visibleForTesting
  void openLink(Uri uri) {
    final location = foldDeepLink(uri);
    if (location == null) return;
    if (location.startsWith('/activate/')) {
      _activation = location;
      _activate();
    } else {
      widget.container.inbox.deliverLocation(location);
    }
  }

  /// رابط تفعيل ينتظر رفع البوابة: تحتها لا يُرى، والخادم لا يجيبه.
  String? _activation;
  void _activate() {
    final location = _activation;
    if (location == null || widget.container.launch.covered) return;
    _activation = null;
    _router.go(location);
  }

  /// دفعٌ فوق الوجهة الحالية كي يبقى الرجوع ممكناً. حساب العميل له قشرته:
  /// رابط داخلي لا يُدفع فوقها (إعادة توجيهه تكرر القشرة) بل يعيده إلى بيته.
  void _openLocation(String location) {
    if (widget.container.account.isClient && location != '/notifications') {
      _router.go('/portal');
    } else {
      _router.push(location);
    }
  }

  /// شريط الإشعار داخل التطبيق: نصه من الحمولة العامة للخادم، و«فتح» حين
  /// للإشعار وجهة.
  void _showBanner(PushBanner banner) {
    final ctx = _router.routerDelegate.navigatorKey.currentContext;
    if (ctx == null) return;
    final l = AppLocalizations.of(ctx)!;
    final p = banner.payload;
    final title = p.isTest
        ? l.pushTestReceived
        : (p.title?.trim().isNotEmpty ?? false)
        ? p.title!
        : l.pushBannerDefaultTitle;
    final body = p.isTest ? '' : p.body?.trim() ?? '';
    lynToast(
      ctx,
      body.isEmpty ? title : '$title\n$body',
      action: banner.openable
          ? SnackBarAction(
              label: l.pushBannerOpen,
              onPressed: () => widget.container.pushCoordinator.open(p),
            )
          : null,
    );
  }

  /// تبديل لغة/مظهر من شاشة الحساب (تفضيل محلي §79).
  void applyLocale(Locale locale) {
    setState(() => _locale = locale);
    widget.container.prefs.set('locale', locale.languageCode);
  }

  void applyThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    widget.container.prefs.set('theme', switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
  }

  @override
  Widget build(BuildContext context) => AppScope(
    container: widget.container,
    child: _AppSettings(
      state: this,
      child: MaterialApp.router(
        scaffoldMessengerKey: _messages,
        title: 'Lynomia Hub',
        routeInformationProvider: _router.routeInformationProvider,
        routeInformationParser: _router.routeInformationParser,
        routerDelegate: _router.routerDelegate,
        backButtonDispatcher: _back,
        builder: (context, child) => _Covered(widget.container.launch, child!),
        locale: _locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: _themeMode,
        theme: _light,
        darkTheme: _dark,
      ),
    ),
  );
}

/// بوابة الصيانة والانقطاع فوق الشاشات لا بدلها: ما كُتب تحتها يبقى.
class _Covered extends StatelessWidget {
  const _Covered(this.launch, this.child);

  final LaunchController launch;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: launch,
    child: child,
    builder: (context, child) {
      final covered = launch.covered;
      return Stack(
        fit: StackFit.expand,
        children: [
          ExcludeFocus(
            excluding: covered,
            child: ExcludeSemantics(excluding: covered, child: child),
          ),
          if (covered) const LaunchGateScreen(),
        ],
      );
    },
  );
}

/// الرجوع والبوابة ظاهرة لا يغلق ما تحتها.
class _GatedBack extends RootBackButtonDispatcher {
  _GatedBack(this.launch);

  final LaunchController launch;

  @override
  Future<bool> didPopRoute() =>
      launch.covered ? Future.value(true) : super.didPopRoute();
}

/// وصول شاشات الإعدادات لتبديل اللغة/المظهر.
class _AppSettings extends InheritedWidget {
  const _AppSettings({required this.state, required super.child});

  final _LynomiaAppState state;

  @override
  bool updateShouldNotify(_AppSettings oldWidget) => false;
}

extension AppSettingsX on BuildContext {
  /// الاختيار المحفوظ نفسه — لا يُستنتج من سطوع الجهاز.
  ThemeMode get appThemeMode =>
      getInheritedWidgetOfExactType<_AppSettings>()!.state._themeMode;

  void setAppLocale(Locale locale) =>
      dependOnInheritedWidgetOfExactType<_AppSettings>()!.state.applyLocale(
        locale,
      );

  void setAppThemeMode(ThemeMode mode) =>
      dependOnInheritedWidgetOfExactType<_AppSettings>()!.state.applyThemeMode(
        mode,
      );
}
