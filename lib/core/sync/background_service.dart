import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import 'package:sysworks_talleres/core/constants/app_constants.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/core/sync/sync_manager.dart';

/// Punto de entrada del dispatcher de Workmanager.
/// Se ejecuta en un isolate separado — debe ser top-level function.
///
/// IMPORTANTE: Este callback corre en un contexto de Flutter aislado.
/// No tiene acceso al BuildContext ni al árbol de widgets principal.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    // Reinicializar DI porque corremos en un isolate nuevo
    WidgetsFlutterBinding.ensureInitialized();
    await init();

    switch (taskName) {
      case AppConstants.syncTaskName:
        return _executeSyncTask();
      case AppConstants.evidenceUploadTaskName:
        return _executeEvidenceUploadTask();
      default:
        return Future.value(false);
    }
  });
}

Future<bool> _executeSyncTask() async {
  try {
    final result = await sl<SyncManager>().processQueue();
    debugPrint(
      '[WorkManager] Sync OK — synced=${result.synced}, failed=${result.failed}',
    );
    return true;
  } catch (e) {
    debugPrint('[WorkManager] Error en sync task: $e');
    return false;
  }
}

Future<bool> _executeEvidenceUploadTask() async {
  try {
    debugPrint('[WorkManager] Evidence upload task ejecutada');
    return true;
  } catch (e) {
    debugPrint('[WorkManager] Error en evidence upload task: $e');
    return false;
  }
}

/// Servicio de configuración de tareas en background.
/// Se inicializa una vez en main.dart y registra las tareas periódicas.
class BackgroundService {
  const BackgroundService._();

  /// Inicializa Workmanager y registra todas las tareas periódicas.
  /// Debe llamarse después de DI init() en main().
  static Future<void> initialize() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false, // true solo en desarrollo si necesitas logs
    );
    await _registerPeriodicTasks();
  }

  static Future<void> _registerPeriodicTasks() async {
    // ─── Sincronización periódica ────────────────────────────────────────
    await Workmanager().registerPeriodicTask(
      AppConstants.syncTaskName,
      AppConstants.syncTaskName,
      frequency: AppConstants.backgroundSyncInterval,
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: false, // sync debe ejecutarse incluso con batería baja
      ),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 1),
      tag: 'sync',
    );

    // ─── Upload de evidencias fotográficas ───────────────────────────────
    await Workmanager().registerPeriodicTask(
      AppConstants.evidenceUploadTaskName,
      AppConstants.evidenceUploadTaskName,
      frequency: const Duration(minutes: 30),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresStorageNotLow: true,
      ),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      tag: 'evidence',
    );
  }

  /// Dispara una sincronización inmediata (se usa cuando el app vuelve al frente).
  static Future<void> triggerImmediateSync() async {
    await Workmanager().registerOneOffTask(
      '${AppConstants.syncTaskName}_immediate',
      AppConstants.syncTaskName,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.replace,
      tag: 'sync_immediate',
    );
  }

  /// Cancela todas las tareas registradas (se llama en logout).
  static Future<void> cancelAll() async {
    await Workmanager().cancelAll();
  }
}
