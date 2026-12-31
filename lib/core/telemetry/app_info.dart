/// هوية العميل للترويسات التليمترية (§30) — منصة/إصدار/بناء.
///
/// **وسم لا تخويل:** الخادم لا يثق بشيء منها؛ بوابة الإصدار تُحسب عليها عرضاً.
library;

import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppInfo {
  const AppInfo({
    required this.platform,
    required this.version,
    required this.build,
    this.deviceModel,
    this.osVersion,
  });

  /// `ios` أو `android` (عقد `X-Lynomia-App-Platform`).
  final String platform;
  final String version;
  final String build;

  /// طراز الجهاز ورقم نظامه، ليعرف صاحب الحساب أجهزته في «أين حسابك مفتوح».
  /// اسم الجهاز نفسه («هاتف فلان») لا يُقرأ.
  final String? deviceModel;
  final String? osVersion;

  static Future<AppInfo> load() async {
    final info = await PackageInfo.fromPlatform();
    String? model, os;
    try {
      final device = DeviceInfoPlugin();
      if (Platform.isIOS) {
        final i = await device.iosInfo;
        (model, os) = (i.modelName, i.systemVersion);
      } else {
        final a = await device.androidInfo;
        (model, os) = ('${a.manufacturer} ${a.model}', a.version.release);
      }
    } on Object {
      // وسم يغيب ولا يمنع: الخادم يقبل الدخول بدونه.
    }
    return AppInfo(
      platform: Platform.isIOS ? 'ios' : 'android',
      version: info.version,
      build: info.buildNumber,
      deviceModel: model,
      osVersion: os,
    );
  }
}
