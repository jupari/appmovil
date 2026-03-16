import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sysworks_talleres/app/app.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart' as di;
import 'package:sysworks_talleres/core/sync/background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('[main] ▶ inicio');

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  debugPrint('[main] ▶ iniciando DI...');
  await di.init();
  debugPrint('[main] ✓ DI listo');

  // BackgroundService se inicializa DESPUÉS de runApp, sin bloquear el arranque.
  // Si falla o tarda, la app ya está visible.
  debugPrint('[main] ▶ runApp');
  runApp(const SysWorksApp());

  // Fire-and-forget: no bloquea el arranque de la app
  _initBackgroundService();
}

Future<void> _initBackgroundService() async {
  try {
    await BackgroundService.initialize()
        .timeout(const Duration(seconds: 10));
    debugPrint('[main] ✓ BackgroundService listo');
  } catch (e) {
    debugPrint('[BackgroundService] init failed/timeout: $e');
  }
}

