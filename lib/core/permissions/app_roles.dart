/// Roles del sistema SysWorks-Talleres.
/// Deben coincidir con los roles configurados en Laravel.
abstract final class AppRoles {
  /// Coordinador de planta — rol principal de la app móvil
  static const String coordinator = 'coordinator';

  /// Coordinador senior con acceso a múltiples plantas
  static const String seniorCoordinator = 'senior_coordinator';

  /// Supervisor de área — acceso de lectura extendido
  static const String supervisor = 'supervisor';

  /// Administrador del sistema — acceso total (solo web)
  static const String admin = 'admin';
}
