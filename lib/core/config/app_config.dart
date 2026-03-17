/// Configuración del ambiente de ejecución.
///
/// Los valores se inyectan via `--dart-define` en tiempo de compilación.
/// Nunca se leen en runtime desde .env ni archivos externos, lo que
/// garantiza que los valores queden compilados en el binario.
///
/// Uso local:
///   flutter run --dart-define-from-file=dart-define.dev.json
///
/// Uso en CI/CD:
///   flutter build apk \
///     --dart-define=APP_ENV=production \
///     --dart-define=API_BASE_URL=https://api.sysworks.com/api/v1
library;

enum AppEnvironment { development, staging, production }

abstract final class AppConfig {
  // ─── Ambiente ─────────────────────────────────────────────────────────────
  static const String _envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static AppEnvironment get environment => switch (_envName) {
        'production' => AppEnvironment.production,
        'staging' => AppEnvironment.staging,
        _ => AppEnvironment.development,
      };

  static bool get isDevelopment => environment == AppEnvironment.development;
  static bool get isStaging => environment == AppEnvironment.staging;
  static bool get isProduction => environment == AppEnvironment.production;

  // ─── API ──────────────────────────────────────────────────────────────────
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1', // localhost para emulador
  );

  // ─── Timeouts (ms) ────────────────────────────────────────────────────────
  static const int connectTimeoutMs = int.fromEnvironment(
    'CONNECT_TIMEOUT_MS',
    defaultValue: 15000,
  );

  static const int receiveTimeoutMs = int.fromEnvironment(
    'RECEIVE_TIMEOUT_MS',
    defaultValue: 30000,
  );

  // ─── Features flags ───────────────────────────────────────────────────────

  /// Activa logger HTTP en consola. Siempre false en producción.
  static bool get enableHttpLogs => !isProduction;

  /// Activa pantalla de debug / info técnica en perfil.
  static bool get enableDebugMenu => isDevelopment;

  /// Permite usar IA (cuando esté implementada). Off por defecto.
  static const bool enableAiFeatures = bool.fromEnvironment(
    'ENABLE_AI_FEATURES',
    defaultValue: false,
  );

  /// Modo mock: usa datasources falsos sin backend real.
  /// Útil para desarrollo de UI sin servidor disponible.
  static const bool enableMockMode = bool.fromEnvironment(
    'ENABLE_MOCK_MODE',
    defaultValue: false,
  );

  /// Habilita vinculación de dispositivo por QR de taller.
  /// OFF por defecto para no romper flujos existentes.
  static const bool enableWorkshopPairing = bool.fromEnvironment(
    'ENABLE_WORKSHOP_PAIRING',
    defaultValue: false,
  );

  // ─── Nombre visible del ambiente ──────────────────────────────────────────
  static String get displayName => switch (environment) {
        AppEnvironment.development => 'DEV',
        AppEnvironment.staging => 'STAGING',
        AppEnvironment.production => '',
      };

  /// Banner de ambiente para mostrar en AppBar en no-producción.
  static String get appTitle => isProduction
      ? 'SysWorks Talleres'
      : 'SysWorks Talleres ($displayName)';
}
