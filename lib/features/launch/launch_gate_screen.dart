/// بوابة الإقلاع (§28 §46 §94) — كل حالة فشل صريحة، لا شاشة انتظار أبدية،
/// وتمييز صادق: صيانة ≠ انقطاع شبكة ≠ قفل ≠ تحديث إلزامي.
library;

import 'package:flutter/material.dart';

import '../../design/art.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../app/bootstrap/launch_controller.dart';
import '../../app/di/app_scope.dart';
import '../../l10n/app_localizations.dart';

class LaunchGateScreen extends StatelessWidget {
  const LaunchGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final launch = AppScope.of(context).launch;
    final l = AppLocalizations.of(context)!;
    // رابط الدعم حين يهيئه الخادم — على بوابات الحجب وحدها (§46).
    Widget? support() {
      final uri = launch.appConfig?.supportUri;
      if (uri == null) return null;
      return TextButton.icon(
        key: const Key('launch-support'),
        onPressed: () => launchUrl(uri, mode: LaunchMode.externalApplication),
        icon: const Icon(LynIcons.lifeBuoy),
        label: Text(l.supportTitle),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: launch,
        builder: (context, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: switch (launch.state) {
              LaunchLoading() || LaunchReady() || LaunchLoggedOut() => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LynMark(size: 84, onDark: true),
                  const SizedBox(height: Gap.xl),
                  Text(
                    l.launchPreparing,
                    style: context.text.bodyMedium!.copyWith(
                      color: const Color(0xFFB9BBC4),
                    ),
                  ),
                ],
              ),
              LaunchConfigError(:final message) => _Gate(
                icon: LynIcons.settings,
                title: l.stateError,
                body: message,
              ),
              LaunchOffline() => _Gate(
                icon: LynIcons.cloudOff,
                title: l.serverUnavailable,
                body: l.errNetwork,
                support: support(),
                action: FilledButton(
                  onPressed: launch.start,
                  child: Text(l.actionRetry),
                ),
              ),
              LaunchMaintenance(:final message, :final lockdown) => _Gate(
                icon: lockdown ? LynIcons.lock : LynIcons.settings,
                support: support(),
                title: lockdown ? l.lockdownTitle : l.maintenanceTitle,
                body: (message?.isNotEmpty ?? false)
                    ? message!
                    : (lockdown ? l.lockdownBody : l.maintenanceBody),
                action: OutlinedButton(
                  onPressed: launch.start,
                  child: Text(l.actionRetry),
                ),
              ),
              LaunchUpdateRequired(:final config) => _Gate(
                icon: LynIcons.download,
                title: l.updateRequiredTitle,
                body: l.updateRequiredBody,
                support: support(),
                action: _StoreAction(
                  // لا يُدَّعى وجود متجر لم يُهيأ (§46).
                  iosUrl: config.storeUrlIos,
                  androidUrl: config.storeUrlAndroid,
                ),
              ),
              LaunchLocked() => _Gate(
                icon: LynIcons.fingerprint,
                title: l.biometricUnlockTitle,
                body: l.biometricUnlockReason,
                action: FilledButton.icon(
                  onPressed: () => launch.unlock(l.biometricUnlockReason),
                  icon: const Icon(LynIcons.lockOpen),
                  label: Text(l.actionOpen),
                ),
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// حالة إقلاع محجوبة — لوح واحد يقول ما حدث وما الذي يفتح الطريق.
class _Gate extends StatelessWidget {
  const _Gate({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.support,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action, support;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Panel(
      padding: const EdgeInsets.all(Gap.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconTile(icon: icon, tone: Tone.warn, size: 52),
          ),
          const SizedBox(height: Gap.l),
          Text(title, style: context.text.titleLarge),
          const SizedBox(height: Gap.s),
          Text(body, style: context.text.bodyMedium),
          if (action != null) ...[const SizedBox(height: Gap.xl), action!],
          if (support != null) ...[const SizedBox(height: Gap.s), support!],
        ],
      ),
    ),
  );
}

class _StoreAction extends StatelessWidget {
  const _StoreAction({this.iosUrl, this.androidUrl});

  final String? iosUrl;
  final String? androidUrl;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final url = switch (theme.platform) {
      TargetPlatform.iOS => iosUrl,
      _ => androidUrl,
    };
    if (url == null || url.isEmpty) {
      // NOT_CONFIGURED صادقة — رسالة دعم حقيقية لا زر ميت (§46 §144).
      return Text(
        l.updateStoreNotConfigured,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall,
      );
    }
    return FilledButton.icon(
      onPressed: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      icon: const Icon(LynIcons.externalLink),
      label: Text(l.updateStoreButton),
    );
  }
}
