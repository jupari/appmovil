import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sysworks_talleres/app/app.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart' as di;
import 'package:sysworks_talleres/core/sync/background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ─── Orientación: solo portrait para la app operacional de planta ─────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ─── Estilo de la barra de estado ─────────────────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // ─── Inyección de dependencias ─────────────────────────────────────────────
  await di.init();

  // ─── Tareas de background (WorkManager) ───────────────────────────────────
  await BackgroundService.initialize();

  runApp(const SysWorksApp());
}

