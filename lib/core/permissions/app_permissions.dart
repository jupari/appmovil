/// Constantes de permisos del sistema SysWorks-Talleres.
/// Deben coincidir exactamente con los permisos asignados en el backend Laravel.
/// Se usan en PermissionChecker, PermissionWidget y route guards.
abstract final class AppPermissions {
  // ─── Operaciones ──────────────────────────────────────────────────────────
  /// Registrar nuevas operaciones en una orden
  static const String operationsCreate = 'operations.create';

  /// Consultar operaciones registradas
  static const String operationsRead = 'operations.read';

  /// Actualizar una operación ya registrada
  static const String operationsUpdate = 'operations.update';

  // ─── Prendas dañadas ──────────────────────────────────────────────────────
  /// Registrar prendas dañadas
  static const String damagedCreate = 'damaged.create';

  /// Consultar prendas dañadas
  static const String damagedRead = 'damaged.read';

  // ─── Órdenes de producción ────────────────────────────────────────────────
  /// Ver órdenes de producción asignadas al taller
  static const String ordersRead = 'orders.read';

  /// Cambiar el estado de una orden (pausar, reanudar, cerrar)
  static const String ordersUpdateStatus = 'orders.update_status';

  // ─── Talleres ─────────────────────────────────────────────────────────────
  /// Ver información del taller y sus operarios
  static const String workshopsRead = 'workshops.read';

  /// Solicitar autorización de un taller
  static const String workshopsRequestAuth = 'workshops.request_auth';

  // ─── Reportes ─────────────────────────────────────────────────────────────
  /// Ver reportes de costos y productividad
  static const String reportsRead = 'reports.read';

  /// Exportar reportes (PDF, Excel — feature futura)
  static const String reportsExport = 'reports.export';

  // ─── Evidencias ───────────────────────────────────────────────────────────
  /// Subir evidencias fotográficas
  static const String evidenceCreate = 'evidence.create';

  /// Ver evidencias de otras operaciones
  static const String evidenceRead = 'evidence.read';

  // ─── Perfil ───────────────────────────────────────────────────────────────
  /// Ver estado de cuenta del taller
  static const String profileRead = 'profile.read';

  // ─── Conjuntos de permisos comunes ────────────────────────────────────────

  /// Permisos mínimos para el modo operacional básico
  static const List<String> operationalMinimum = [
    operationsCreate,
    operationsRead,
    ordersRead,
    workshopsRead,
  ];

  /// Permisos de coordinador completo
  static const List<String> fullCoordinator = [
    operationsCreate,
    operationsRead,
    operationsUpdate,
    damagedCreate,
    damagedRead,
    ordersRead,
    ordersUpdateStatus,
    workshopsRead,
    workshopsRequestAuth,
    reportsRead,
    evidenceCreate,
    evidenceRead,
    profileRead,
  ];
}
