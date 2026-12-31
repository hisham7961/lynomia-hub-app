/// حاوية التبعيات (§13) — توصيل واحد صريح، كل شيء قابل للحقن والاستبدال باختبار.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../core/api/api_client.dart';
import '../../core/api/connectivity_monitor.dart';
import '../../core/api/view_context.dart';
import '../../core/auth/auth_repository.dart';
import '../../core/auth/installation_id.dart';
import '../../core/auth/session_manager.dart';
import '../../core/auth/token_store.dart';
import '../../core/config/app_env.dart';
import '../../core/push/delivered_notifications.dart';
import '../../core/push/firebase_push_boot.dart';
import '../../core/push/push_registrar.dart';
import '../../core/security/biometric_gate.dart';
import '../../core/security/redacting_logger.dart';
import '../../core/storage/encrypted_cache.dart';
import '../../core/storage/prefs_store.dart';
import '../../core/storage/secure_store.dart';
import '../../core/sync/sync_engine.dart';
import '../../core/telemetry/app_info.dart';
import '../../core/telemetry/fault_reporter.dart';
import '../../core/telemetry/native_crashes.dart';
import '../../features/approvals/approval_repository.dart';
import '../../features/comments/comment_repository.dart';
import '../../features/files/file_repository.dart';
import '../../features/files/file_source.dart';
import '../../features/home/home_repository.dart';
import '../../features/launch/app_config_repository.dart';
import '../../features/activation/activation_repository.dart';
import '../../features/launch/bootstrap_repository.dart';
import '../../features/members/client_members_repository.dart';
import '../../features/messages/dm_repository.dart';
import '../../features/modules/module_repository.dart';
import '../../features/modules/sync_scheduler.dart';
import '../../features/notifications/notification_repository.dart';
import '../../features/portal/portal_repository.dart';
import '../../features/profile/prefs_repository.dart';
import '../../features/law/law_repository.dart';
import '../../features/ops/ops_repository.dart';
import '../../features/workday/work_repository.dart';
import '../../features/channels/channel_repository.dart';
import '../../features/ask/ask_repository.dart';
import '../../features/inventory/inventory_repository.dart';
import '../../features/records/record_extras_repository.dart';
import '../../features/scanner/identity_repository.dart';
import '../../features/search/search_repository.dart';
import '../../features/tracking/location_source.dart';
import '../../features/tracking/tracking_repository.dart';
import '../../features/tracking/tracking_session.dart';
import '../bootstrap/account_state.dart';
import '../bootstrap/launch_controller.dart';
import '../bootstrap/navigation_inbox.dart';
import '../bootstrap/push_coordinator.dart';
import '../bootstrap/resume_coordinator.dart';

class AppContainer {
  AppContainer._({
    required this.env,
    required this.log,
    required this.secureStore,
    required this.prefs,
    required this.cache,
    required this.installation,
    required this.session,
    required this.viewContext,
    required this.api,
    required this.connectivity,
    required this.biometricGate,
    required this.biometricPref,
    PushTokenProvider pushProvider = const NotConfiguredPushProvider(),
    this.delivered = const NoDeliveredNotifications(),
    this.location = const GeolocatorLocationSource(),
    this.fileSource = const DeviceFileSource(),
    NativeCrashSource crashSource = const NoNativeCrashes(),
  }) {
    auth = AuthRepository(api: api, installation: installation);
    // كسر الدور: التدوير ينفذه AuthRepository عبر العميل نفسه بلا اعتراض مصادقة.
    session.refreshExecutor = auth.refreshCall;

    appConfig = AppConfigRepository(api);
    bootstrap = BootstrapRepository(api);
    modules = ModuleRepository(api);
    home = HomeRepository(api);
    search = SearchRepository(api);
    approvals = ApprovalRepository(api);
    notifications = NotificationRepository(api);
    dm = DmRepository(api);
    comments = CommentRepository(api);
    portal = PortalRepository(api);
    activation = ActivationRepository(api);
    clientMembers = ClientMembersRepository(api);
    files = FileRepository(api);
    identity = IdentityRepository(api);
    tracking = TrackingRepository(api);
    trackingSession = TrackingSession(repo: tracking, location: location);
    serverPrefs = PrefsRepository(api);
    ops = OpsRepository(api);
    law = LawRepository(api);
    work = WorkRepository(api);
    channels = ChannelRepository(api);
    ask = AskRepository(api);
    inventory = InventoryRepository(api);
    extras = RecordExtrasRepository(api);
    faults = FaultReporter(api: api, userOf: () => account.user?.id);
    crashes = NativeCrashReporter(
      api: api,
      source: crashSource,
      prefs: prefs,
      installation: installation,
    );
    push = PushRegistrar(api: api, provider: pushProvider);
    account = AccountState(
      bootstrapRepo: bootstrap,
      viewContext: viewContext,
      cache: cache,
    );
    sync = SyncEngine(
      api: api,
      cache: cache,
      viewContext: viewContext,
      userIdOf: () => account.user?.id ?? '-',
    );
    syncScheduler = SyncScheduler(
      engine: sync,
      modules: modules,
      iaOf: () => account.ia,
    );
    launch = LaunchController(
      env: env,
      appConfigRepo: appConfig,
      bootstrapRepo: bootstrap,
      session: session,
      account: account,
      viewContext: viewContext,
      biometricPref: biometricPref,
      biometricGate: biometricGate,
    );
    resume = ResumeCoordinator(
      launch: launch,
      account: account,
      appConfigRepo: appConfig,
      notifications: notifications,
      syncScheduler: syncScheduler,
      crashes: crashes,
    );
    inbox = NavigationInbox(launch: launch);
    pushCoordinator = PushCoordinator(
      launch: launch,
      account: account,
      registrar: push,
      provider: pushProvider,
      notifications: notifications,
      inbox: inbox,
      log: log,
    );
  }

  /// التركيب الحقيقي (منصة) — الاختبارات تبني البدائل يدوياً.
  static Future<AppContainer> boot({AppEnv? env}) async {
    final resolvedEnv = env ?? AppEnv.fromDefines();
    final log = RedactingLogger();
    final secureStore = PlatformSecureStore();
    final supportDir = await getApplicationSupportDirectory();
    final prefs = PrefsStore(Directory(supportDir.path));
    final cache = EncryptedJsonCache(
      rootDir: Directory(supportDir.path),
      keyStore: secureStore,
    );
    final installation = InstallationId(secureStore);
    final session = SessionManager(
      tokenStore: SessionTokenStore(secureStore),
      log: log,
    );
    final viewContext = ViewContext();
    final api = ApiClient(
      env: resolvedEnv,
      httpClient: http.Client(),
      session: session,
      viewContext: viewContext,
      installation: installation,
      log: log,
    );
    final container = AppContainer._(
      env: resolvedEnv,
      log: log,
      secureStore: secureStore,
      prefs: prefs,
      cache: cache,
      installation: installation,
      session: session,
      viewContext: viewContext,
      api: api,
      connectivity: ConnectivityMonitor(),
      biometricGate: LocalAuthBiometricGate(),
      biometricPref: BiometricPreference(prefs),
      // FCM حين تكتمل خيارات Firebase في --dart-define، وإلا NOT_CONFIGURED.
      pushProvider: await bootPushProvider(log),
      delivered: const PlatformDeliveredNotifications(),
      crashSource: const PlatformNativeCrashSource(),
    );
    try {
      api.appInfo = await AppInfo.load();
    } on Object {
      // بيئة اختبار/تشغيل بلا قناة منصة — الترويسات التليمترية تغيب بصدق.
    }
    return container;
  }

  /// تركيب مخصص للاختبارات — كل شيء محقون.
  factory AppContainer.custom({
    required AppEnv env,
    required http.Client transport,
    required SecureStore secureStore,
    required Directory rootDir,
    AppInfo? appInfo,
    BiometricGate? biometricGate,
    PushTokenProvider? pushProvider,
    DeliveredNotifications? delivered,
    LocationSource? location,
    FileSource? fileSource,
    NativeCrashSource? crashSource,
  }) {
    final log = RedactingLogger();
    final prefs = PrefsStore(rootDir);
    final cache = EncryptedJsonCache(rootDir: rootDir, keyStore: secureStore);
    final installation = InstallationId(secureStore);
    final session = SessionManager(
      tokenStore: SessionTokenStore(secureStore),
      log: log,
    );
    final viewContext = ViewContext();
    final api = ApiClient(
      env: env,
      httpClient: transport,
      session: session,
      viewContext: viewContext,
      installation: installation,
      clientInfo: appInfo,
      log: log,
      sleep: (_) async {},
    );
    return AppContainer._(
      env: env,
      log: log,
      secureStore: secureStore,
      prefs: prefs,
      cache: cache,
      installation: installation,
      session: session,
      viewContext: viewContext,
      api: api,
      connectivity: ConnectivityMonitor(source: const Stream.empty()),
      biometricGate: biometricGate ?? _NoBiometrics(),
      biometricPref: BiometricPreference(prefs),
      pushProvider: pushProvider ?? const NotConfiguredPushProvider(),
      delivered: delivered ?? const NoDeliveredNotifications(),
      location: location ?? const GeolocatorLocationSource(),
      fileSource: fileSource ?? const DeviceFileSource(),
      crashSource: crashSource ?? const NoNativeCrashes(),
    );
  }

  final AppEnv env;
  final RedactingLogger log;
  final SecureStore secureStore;
  final PrefsStore prefs;
  final EncryptedJsonCache cache;
  final InstallationId installation;
  final SessionManager session;
  final ViewContext viewContext;
  final ApiClient api;
  final ConnectivityMonitor connectivity;
  final BiometricGate biometricGate;
  final BiometricPreference biometricPref;

  /// مصدر الموقع — جلسة التتبع الصريحة فقط (§71).
  final LocationSource location;

  /// إشعارات هذا الحساب الظاهرة في الجهاز.
  final DeliveredNotifications delivered;

  /// الكاميرا ومكتبة الصور والمستندات (§68).
  final FileSource fileSource;

  late final AuthRepository auth;
  late final AppConfigRepository appConfig;
  late final BootstrapRepository bootstrap;
  late final ModuleRepository modules;
  late final HomeRepository home;
  late final SearchRepository search;
  late final ApprovalRepository approvals;
  late final NotificationRepository notifications;
  late final DmRepository dm;
  late final CommentRepository comments;
  late final PortalRepository portal;
  late final ActivationRepository activation;
  late final ClientMembersRepository clientMembers;
  late final FileRepository files;
  late final IdentityRepository identity;
  late final TrackingRepository tracking;

  /// جلسة التتبع الواحدة — تبقى بنقاطها المعلقة بين زيارتين للشاشة.
  late final TrackingSession trackingSession;
  late final PrefsRepository serverPrefs;
  late final OpsRepository ops;
  late final LawRepository law;
  late final WorkRepository work;
  late final ChannelRepository channels;
  late final AskRepository ask;
  late final InventoryRepository inventory;
  late final RecordExtrasRepository extras;
  late final FaultReporter faults;

  /// أعطال أغلقت التطبيق من قبل، من سجل النظام.
  late final NativeCrashReporter crashes;
  late final PushRegistrar push;
  late final AccountState account;
  late final SyncEngine sync;
  late final SyncScheduler syncScheduler;
  late final LaunchController launch;
  late final ResumeCoordinator resume;

  /// الملاحة الواردة (رابط/نقرة إشعار) المؤجلة حتى الجاهزية.
  late final NavigationInbox inbox;
  late final PushCoordinator pushCoordinator;

  /// الجلسة أُبطلت أو انتهت (لا خروج بإرادة صاحبها): الجهاز يفقد ما خُبئ له
  /// كما يفقده بالخروج، ثم شاشة الدخول.
  Future<void> onSessionLost() async {
    trackingSession.forget();
    syncScheduler.reset();
    modules.invalidateSchema();
    inbox.clear();
    unawaited(delivered.clear().catchError((Object _) {}));
    try {
      await account.clearOnLogout();
    } finally {
      launch.onSignedOut();
    }
  }

  /// خروج كامل (§39): خادمياً ثم محلياً — دفع، رموز، خبيئة، سياق. وخادم لا يرد
  /// لا يؤخر محو الرموز: لكل نداء مهلته.
  ///
  /// و[everywhere] بيد الخادم وحده: إن لم يؤكده رُمي خطؤه وبقي صاحبه داخلاً،
  /// فلا يُظن أن أجهزته الأخرى خرجت، وبيده أن يعيد.
  ///
  /// يعيد `true` إن سقطت بالخروج نقاط تتبع لم يؤكد الخادم وصولها.
  Future<bool> signOut({bool everywhere = false}) async {
    final epoch = session.epoch;
    // التتبع يُنهى أولاً: بعد الخروج لا يقبل الخادم نقاطاً ولا إنهاء. وما تعذر
    // إنهاؤه يبقى بنقاطه إن بقي صاحبه داخلاً.
    await trackingSession.finish();
    if (session.epoch != epoch) return false;
    if (everywhere) {
      try {
        await auth.logoutAll(); // ويُسقط رموز الدفع معها
      } on Object {
        if (session.epoch == epoch) rethrow;
      }
    } else {
      // أُبطلت أثناء خروجه ودخل غيره: لا يُنهى ما ليس له، هنا ولا على الخادم.
      for (final farewell in [push.unregisterQuietly, auth.logout]) {
        if (session.epoch != epoch) return false;
        try {
          await farewell().timeout(const Duration(seconds: 5));
        } on Object {
          // الخروج المحلي لا يُحجب بفشل شبكة — الخادم يبطل بالمهلة.
        }
      }
    }
    if (session.epoch != epoch) return false;
    final unsent = trackingSession.pending > 0;
    try {
      await session.end(SessionEndReason.loggedOut);
    } finally {
      await onSessionLost();
    }
    return unsent;
  }
}

class _NoBiometrics implements BiometricGate {
  @override
  Future<bool> get available async => false;

  @override
  Future<bool> authenticate(String reason) async => false;
}

/// تمرير الحاوية في الشجرة.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.container, required super.child});

  final AppContainer container;

  /// الحاوية ثابتة لعمر التطبيق — قراءة بلا تسجيل تبعية، فتصح من initState.
  static AppContainer of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.container;

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      container != oldWidget.container;
}
