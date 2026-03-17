/// Excepciones lanzadas en la capa de datos.
/// Se convierten en Failures en los repositorios.
sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);
}

final class AuthException extends AppException {
  const AuthException([super.message = 'Error de autenticación.']);
}

final class SessionExpiredException extends AppException {
  const SessionExpiredException()
      : super('Sesión expirada.');
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException()
      : super('Sin autorización.');
}

final class DeviceNotEnrolledException extends AppException {
  const DeviceNotEnrolledException()
      : super('Dispositivo no enrolado en el taller.');
}

final class DeviceRevokedException extends AppException {
  const DeviceRevokedException()
      : super('Dispositivo revocado o inactivo. Contacta a tu administrador.');
}

final class NetworkException extends AppException {
  const NetworkException()
      : super('Sin conexión a internet.');
}

final class ServerException extends AppException {
  final int? statusCode;
  const ServerException([super.message = 'Error del servidor.', this.statusCode]);
}

final class TimeoutException extends AppException {
  const TimeoutException()
      : super('Tiempo de espera agotado.');
}

final class CacheException extends AppException {
  const CacheException([super.message = 'Error de caché local.']);
}

final class ValidationException extends AppException {
  final Map<String, List<String>>? errors;
  const ValidationException(super.message, {this.errors});
}

final class WorkshopNotAuthorizedException extends AppException {
  const WorkshopNotAuthorizedException()
      : super('Taller no autorizado.');
}

final class ConflictException extends AppException {
  final String entityType;
  final String entityId;
  const ConflictException(this.entityType, this.entityId)
      : super('Conflicto de sincronización.');
}
