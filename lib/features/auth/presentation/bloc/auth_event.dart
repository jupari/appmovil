import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Verificar si hay sesión activa al abrir la app.
final class AuthCheckSessionEvent extends AuthEvent {
  const AuthCheckSessionEvent();
}

/// Login con credenciales de correo y contraseña.
final class AuthLoginEvent extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginEvent({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

/// Login usando biometría (huella / FaceID).
/// Solo autentica localmente — no llama al servidor.
/// Requiere sesión previa con credenciales.
final class AuthBiometricLoginEvent extends AuthEvent {
  const AuthBiometricLoginEvent();
}

/// Cerrar sesión: limpia datos locales e invalida tokens en servidor.
final class AuthLogoutEvent extends AuthEvent {
  const AuthLogoutEvent();
}

/// Disparado por el [AuthInterceptor] cuando el refresh token falla.
/// Las operaciones offline guardadas en SQLite se conservan.
final class AuthSessionExpiredEvent extends AuthEvent {
  const AuthSessionExpiredEvent();
}

/// Habilitar o deshabilitar el login biométrico desde Perfil.
final class AuthToggleBiometricEvent extends AuthEvent {
  final bool enable;
  const AuthToggleBiometricEvent({required this.enable});

  @override
  List<Object> get props => [enable];
}
