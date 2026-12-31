import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/boot.dart';
import 'app/di/app_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // في التطوير يبقى المربع الأحمر بخطئه.
  if (!kDebugMode) ErrorWidget.builder = (_) => const BrokenPart();
  await bootApp(
    boot: AppContainer.boot,
    show: runApp,
    app: (c) => LynomiaApp(container: c),
  );
}
