import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/auth/domain/entities/user.dart';

/// Contrato del repositorio de autenticación.
/// La capa de dominio solo conoce esta interfaz, nunca la implementación.
abstract interface class AuthRepository {
  /// Autenticar con email y contraseña. Retorna el usuario autenticado.
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  /// Cerrar sesión: invalida tokens en servidor y limpia sesión local.
  Future<Either<Failure, void>> logout();

  /// Obtener el usuario de la sesión actual (desde caché local).
  Future<Either<Failure, User>> getCurrentUser();

  /// Refrescar el token de acceso.
  Future<Either<Failure, String>> refreshToken();

  /// Verificar si hay una sesión activa válida.
  Future<bool> hasActiveSession();
}
