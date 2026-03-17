// ─── Constantes de la aplicación ─────────────────────────────────────────────

abstract final class AppConstants {
  // Nombre de la app
  static const String appName = 'SysWorks Talleres';
  static const String appVersion = '1.0.0';

  // ─── Claves para almacenamiento seguro ───────────────────────────────────
  static const String kAccessToken = 'access_token';
  static const String kRefreshToken = 'refresh_token';
  static const String kUserId = 'user_id';
  static const String kUserRole = 'user_role';
  static const String kUserPermissions = 'user_permissions';
  static const String kLastSyncAt = 'last_sync_at';
  static const String kBiometricEnabled = 'biometric_enabled';
  static const String kDeviceUuid = 'device_uuid';

  // ─── Claves para SharedPreferences ───────────────────────────────────────
  static const String kSelectedWorkshopId = 'selected_workshop_id';
  static const String kThemeMode = 'theme_mode';
  static const String kOnboardingDone = 'onboarding_done';

  // ─── Sincronización ───────────────────────────────────────────────────────
  static const int syncRetryMaxAttempts = 3;
  static const Duration syncRetryDelay = Duration(seconds: 5);
  static const Duration backgroundSyncInterval = Duration(minutes: 15);

  // ─── Cache local ─────────────────────────────────────────────────────────
  static const String cachePrefix = 'sw_cache_';
  static const int ordersCacheDays = 30;
  static const int operationsCacheDays = 7;
  static const int maxEvidencePerOperation = 5;

  // ─── Imágenes ─────────────────────────────────────────────────────────────
  static const int imageMaxWidth = 800;
  static const int imageMaxHeight = 800;
  static const int imageQuality = 75;

  // ─── Sesión ───────────────────────────────────────────────────────────────
  static const Duration sessionTimeout = Duration(hours: 8);
  static const Duration tokenRefreshThreshold = Duration(minutes: 2);

  // ─── Nombres de tareas background ─────────────────────────────────────────
  static const String syncTaskName = 'sysworks_sync_task';
  static const String evidenceUploadTaskName = 'sysworks_evidence_upload';

  // ─── Nombres de Hive boxes ────────────────────────────────────────────────
  static const String workshopsBox = 'workshops_box';
  static const String catalogBox = 'catalog_box';
}
