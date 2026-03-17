import 'package:equatable/equatable.dart';

/// Jerarquía de Failures para el dominio.
/// Cada falla tiene un mensaje legible para el coordinador.
sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

// ─── Autenticación ────────────────────────────────────────────────────────────
final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure()
      : super('Tu sesión ha expirado. Inicia sesión nuevamente.');
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure()
      : super('No tienes permiso para realizar esta acción.');
}

// ─── Red ──────────────────────────────────────────────────────────────────────
final class NetworkFailure extends Failure {
  const NetworkFailure()
      : super('Sin conexión a internet. Trabajando en modo offline.');
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Error en el servidor. Intenta más tarde.']);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure()
      : super('La solicitud tardó demasiado. Verifica tu conexión.');
}

// ─── Almacenamiento local ─────────────────────────────────────────────────────
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Error al acceder a datos locales.']);
}

// ─── Validación ───────────────────────────────────────────────────────────────
final class ValidationFailure extends Failure {
  final Map<String, List<String>>? errors;
  const ValidationFailure(super.message, {this.errors});

  @override
  List<Object?> get props => [message, errors];
}

// ─── Negocio ──────────────────────────────────────────────────────────────────
final class WorkshopNotAuthorizedFailure extends Failure {
  const WorkshopNotAuthorizedFailure()
      : super('Este taller no está autorizado en el sistema principal.');
}

final class DeviceNotEnrolledFailure extends Failure {
  const DeviceNotEnrolledFailure()
      : super('Este dispositivo no está enrolado. Vincúlalo por QR para continuar.');
}

final class DeviceRevokedFailure extends Failure {
  const DeviceRevokedFailure()
      : super('Dispositivo revocado o inactivo. Contacta a tu administrador para reactivar el acceso.');
}

final class OrderClosedFailure extends Failure {
  const OrderClosedFailure()
      : super('Esta orden de producción ya fue cerrada.');
}

final class SyncFailure extends Failure {
  const SyncFailure([super.message = 'Error al sincronizar datos con el servidor.']);
}

// ─── Permisos ─────────────────────────────────────────────────────────────────
final class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure(super.message);
}

// ─── Genérico ─────────────────────────────────────────────────────────────────
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Ocurrió un error inesperado.']);
}
