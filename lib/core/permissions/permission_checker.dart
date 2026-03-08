import 'package:sysworks_talleres/features/auth/domain/entities/user.dart';
import 'package:sysworks_talleres/core/permissions/app_permissions.dart';

/// Servicio de verificación de permisos y roles.
///
/// Mantiene en memoria los permisos del usuario autenticado para
/// verificaciones síncronas y rápidas en widgets y guards.
///
/// Se actualiza cuando el [AuthBloc] emite [AuthAuthenticated]
/// y se limpia cuando emite [AuthUnauthenticated] o [AuthSessionExpired].
///
/// Diseño: NO depende de Flutter, IO ni BLoC — es Dart puro,
/// lo que facilita el testing y el uso en capas de datos.
class PermissionChecker {
  User? _currentUser;

  // ─── Actualización desde AuthBloc ─────────────────────────────────────────

  /// Llamado cuando el usuario se autentica exitosamente.
  void setUser(User user) {
    _currentUser = user;
  }

  /// Llamado en logout o sesión expirada.
  void clear() {
    _currentUser = null;
  }

  // ─── Estado de sesión ─────────────────────────────────────────────────────

  bool get isAuthenticated => _currentUser != null;

  User? get currentUser => _currentUser;

  // ─── Roles ────────────────────────────────────────────────────────────────

  /// Verifica si el usuario tiene exactamente el rol especificado.
  bool hasRole(String role) => _currentUser?.role == role;

  /// Verifica si el usuario tiene alguno de los roles especificados.
  bool hasAnyRole(List<String> roles) =>
      _currentUser != null && roles.contains(_currentUser!.role);

  // ─── Permisos ─────────────────────────────────────────────────────────────

  /// Verifica si el usuario tiene un permiso específico.
  bool hasPermission(String permission) =>
      _currentUser?.hasPermission(permission) ?? false;

  /// Verifica si el usuario tiene TODOS los permisos indicados.
  bool hasAllPermissions(List<String> permissions) =>
      _currentUser != null &&
      permissions.every(_currentUser!.hasPermission);

  /// Verifica si el usuario tiene AL MENOS UNO de los permisos indicados.
  bool hasAnyPermission(List<String> permissions) =>
      _currentUser != null && permissions.any(_currentUser!.hasPermission);

  // ─── Acceso a talleres ────────────────────────────────────────────────────

  /// Verifica si el usuario tiene acceso al taller indicado.
  bool hasWorkshopAccess(int workshopId) =>
      _currentUser?.hasWorkshopAccess(workshopId) ?? false;

  /// IDs de talleres a los que tiene acceso.
  List<int> get accessibleWorkshopIds => _currentUser?.workshopIds ?? [];

  bool get hasAnyWorkshopAccess => accessibleWorkshopIds.isNotEmpty;

  // ─── Shortcuts de permisos frecuentes ────────────────────────────────────

  bool get canCreateOperations =>
      hasPermission(AppPermissions.operationsCreate);

  bool get canReadOperations =>
      hasPermission(AppPermissions.operationsRead);

  bool get canCreateDamaged =>
      hasPermission(AppPermissions.damagedCreate);

  bool get canReadOrders =>
      hasPermission(AppPermissions.ordersRead);

  bool get canUpdateOrderStatus =>
      hasPermission(AppPermissions.ordersUpdateStatus);

  bool get canReadReports =>
      hasPermission(AppPermissions.reportsRead);

  bool get canCreateEvidence =>
      hasPermission(AppPermissions.evidenceCreate);
}
