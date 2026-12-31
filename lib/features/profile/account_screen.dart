/// حسابي (§78) — الهوية، سياق العرض، الجلسات، الأمان، التفضيلات، الخروج.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app.dart';
import '../../core/push/push_registrar.dart';
import '../../core/ui/context_x.dart';
import '../../design/icons.dart';
import '../../design/shapes.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../launch/app_config_repository.dart';
import '../launch/bootstrap_repository.dart';
import '../shell/app_shell.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _biometricEnabled = false;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _loadBiometricPref();
  }

  Future<void> _loadBiometricPref() async {
    final c = context.hub;
    final enabled = await c.biometricPref.enabled;
    final available = await c.biometricGate.available;
    if (mounted) {
      setState(() {
        _biometricEnabled = enabled;
        _biometricAvailable = available;
      });
    }
  }

  Future<void> _pickContext({required bool company}) async {
    final l = context.l;
    final c = context.hub;
    final dim = company
        ? c.account.bootstrap?.companies
        : c.account.bootstrap?.clients;
    if (dim == null) return;

    final choice = await showModalBottomSheet<({String? id, String? name})>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(l.accountContextAll),
              leading: const Icon(LynIcons.boxes),
              onTap: () => Navigator.pop(ctx, (id: null, name: null)),
            ),
            for (final item in dim.items)
              ListTile(
                title: Text(item.name),
                leading: const Icon(LynIcons.building2),
                selected: item.id == dim.active,
                onTap: () => Navigator.pop(ctx, (id: item.id, name: item.name)),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    // تبديل السياق (§43): ترويسات + إبطال + إعادة جلب.
    if (company) {
      await c.account.switchCompany(choice.id, name: choice.name);
    } else {
      await c.account.switchClient(choice.id, name: choice.name);
    }
  }

  bool _leaving = false;

  Future<void> _logout({required bool everywhere}) async {
    final l = context.l;
    if (!await lynConfirm(
          context,
          title: everywhere ? l.actionLogoutAll : l.actionLogout,
          body: everywhere ? l.confirmLogoutAll : l.confirmLogout,
          action: everywhere ? l.actionLogoutAll : l.actionLogout,
          cancel: l.actionCancel,
          danger: true,
        ) ||
        !mounted) {
      return;
    }
    setState(() => _leaving = true);
    final hub = context.hub, tracked = hub.trackingSession.active;
    // ما يُقال بعده يُقال ولو غادر الشاشة، أو نقله الخروج إلى الدخول.
    final top = Navigator.of(context, rootNavigator: true);
    void say(String text) {
      if (top.mounted) lynToast(top.context, text, error: true);
    }

    try {
      if (await hub.signOut(everywhere: everywhere)) {
        say(l.logoutTrackingUnsent);
      }
    } on Object {
      // لم يؤكد الخادم الخروج الشامل، وصاحبه ما زال داخلاً. وما تعذر من محو
      // الخبيئة بعد خروجه ليس هذا.
      if (hub.session.hasSession) {
        say(
          tracked
              ? '${l.logoutAllFailed}\n${l.logoutAllTrackingStopped}'
              : l.logoutAllFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _leaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.hub;
    final account = c.account;
    // نمط الحساب يقود العرض: لا سياق شركات ولا أدوات داخلية لحساب العميل،
    // ومسارات القشرة (الجلسات/التشخيص) تتبع قشرته (§10 §12).
    final isClient = account.isClient;
    final accountBase = isClient ? '/portal/account' : '/account';

    return Scaffold(
      appBar: AppBar(
        title: Text(l.accountTitle),
        actions: isClient ? null : shellHeaderActions(context),
      ),
      body: ListenableBuilder(
        listenable: account,
        builder: (context, _) {
          final user = account.user;
          final bootstrap = account.bootstrap;
          return TwoPane(
            first: [
              // الهوية بطاقة شخص لا سطر إعداد.
              HueHero(
                hue: nameHue(user?.name ?? ''),
                child: Row(
                  children: [
                    LynAvatar(user?.name ?? '', size: 76),
                    const SizedBox(width: Gap.l),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HueText(
                            user?.name ?? '',
                            context.text.headlineSmall,
                            lines: 2,
                          ),
                          if (user?.role != null)
                            HueText(user!.role!, context.text.titleSmall),
                          HueText(
                            user?.email ?? '',
                            context.text.bodySmall,
                            lines: 1,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // سياق العرض (§42) — مفهوم داخلي؛ نطاق العميل عضويته الخادمية.
              if (!isClient) ...[
                SectionHead(l.accountContext),
                LynRow(
                  icon: LynIcons.building2,
                  hue: Hue.petrol,
                  title: c.viewContext.companyName ?? l.accountContextAll,
                  subtitle: l.accountContextCompany,
                  onTap: () => _pickContext(company: true),
                ),
                if (_hasClients(bootstrap))
                  LynRow(
                    icon: LynIcons.handshake,
                    hue: Hue.petrol,
                    title: c.viewContext.clientName ?? l.accountContextAll,
                    subtitle: l.accountContextClient,
                    onTap: () => _pickContext(company: false),
                  ),
              ],
              // المظهر واللغة (تفضيل محلي §79).
              SectionHead(l.accountAppearance),
              Segmented<ThemeMode>(
                items: [
                  (ThemeMode.system, l.accountThemeSystem),
                  (ThemeMode.light, l.accountThemeLight),
                  (ThemeMode.dark, l.accountThemeDark),
                ],
                value: context.appThemeMode,
                onChanged: (m) {
                  context.setAppThemeMode(m);
                  setState(() {});
                },
              ),
              const SizedBox(height: Gap.m),
              Segmented<String>(
                items: const [('ar', 'العربية'), ('en', 'English')],
                value: Localizations.localeOf(context).languageCode,
                onChanged: (v) => context.setAppLocale(Locale(v)),
              ),
            ],
            second: [
              // الأمان والجلسات (§39 §40)
              SectionHead(l.accountSecurity),
              LynRow(
                icon: LynIcons.smartphone,
                title: l.accountSessions,
                onTap: () => context.go('$accountBase/sessions'),
              ),
              if (_biometricAvailable)
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: Gap.m),
                  secondary: const IconTile(icon: LynIcons.fingerprint),
                  title: Text(l.biometricPrefTitle),
                  subtitle: Text(l.biometricPrefSubtitle),
                  value: _biometricEnabled,
                  onChanged: (v) async {
                    await c.biometricPref.setEnabled(v);
                    if (mounted) setState(() => _biometricEnabled = v);
                  },
                ),
              LynRow(
                icon: LynIcons.bell,
                title: l.accountPushStatus,
                subtitle: switch (c.push.status) {
                  PushSetupStatus.registered => l.pushRegistered,
                  PushSetupStatus.ready => l.pushAwaitingToken,
                  PushSetupStatus.permissionDenied => l.pushPermissionDenied,
                  PushSetupStatus.notConfigured => l.pushNotConfigured,
                },
              ),
              // التتبع قدرة ميدانية داخلية (خارج قائمة العميل البيضاء).
              if (!isClient || kDebugMode) ...[
                SectionHead(l.accountTools),
                if (!isClient)
                  LynRow(
                    icon: LynIcons.pin,
                    title: l.pinsTitle,
                    onTap: () => context.push('/pins'),
                  ),
                if (!isClient)
                  LynRow(
                    icon: LynIcons.mapPin,
                    title: l.trackingTitle,
                    onTap: () => context.push('/tracking'),
                  ),
                if (kDebugMode)
                  LynRow(
                    icon: LynIcons.bug,
                    title: l.diagnosticsTitle,
                    onTap: () => context.go('$accountBase/diagnostics'),
                  ),
              ],
              // الإصدار والدعم (§46) — من `app-config`، ولا سطر لما لم يُهيأ.
              SectionHead(l.accountAbout),
              ListenableBuilder(
                listenable: c.launch,
                builder: (context, _) => _About(config: c.launch.appConfig),
              ),
              // الخروج (§39)
              SectionHead(l.accountLeave),
              OutlinedButton.icon(
                onPressed: _leaving ? null : () => _logout(everywhere: false),
                icon: const Icon(LynIcons.logOut, size: 18),
                label: Text(l.actionLogout),
              ),
              const SizedBox(height: Gap.s),
              TextButton(
                onPressed: _leaving ? null : () => _logout(everywhere: true),
                child: Text(l.actionLogoutAll),
              ),
            ],
          );
        },
      ),
    );
  }

  bool _hasClients(Bootstrap? b) => (b?.clients.items.isNotEmpty ?? false);
}

class _About extends StatelessWidget {
  const _About({required this.config});

  final AppConfig? config;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final info = context.hub.api.appInfo;
    final platform =
        info?.platform ??
        (Theme.of(context).platform == TargetPlatform.iOS ? 'ios' : 'android');
    final newer =
        config?.softUpdateAvailable(
          platform: platform,
          current: info?.version,
        ) ??
        false;
    final store = config?.storeUrlFor(platform);
    final support = config?.supportUri;
    void open(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
    return Column(
      children: [
        LynRow(
          icon: LynIcons.info,
          title: l.appVersionTitle,
          subtitle: info == null
              ? '—'
              : '\u2066${info.version} (${info.build})\u2069',
        ),
        if (newer)
          LynRow(
            key: const Key('account-update-available'),
            icon: LynIcons.download,
            title: l.updateAvailableTitle,
            subtitle: store == null
                ? l.updateStoreNotConfigured
                : l.updateAvailableBody,
            onTap: store == null ? null : () => open(Uri.parse(store)),
          ),
        if (support != null)
          LynRow(
            key: const Key('account-support'),
            icon: LynIcons.lifeBuoy,
            title: l.supportTitle,
            onTap: () => open(support),
          ),
      ],
    );
  }
}
