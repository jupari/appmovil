import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/features/auth/domain/entities/user.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial mientras se verifica la sesión
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Verificando sesión guardada
final class AuthCheckingSession extends AuthState {
  const AuthCheckingSession();
}

/// Login en progreso
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Sesión activa y autenticado
final class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated(this.user);

  @override
  List<Object> get props => [user];
}

/// No hay sesión — debe ir al Login
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Error durante el login
final class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object> get props => [message];
}

/// Sesión expirada
final class AuthSessionExpired extends AuthState {
  const AuthSessionExpired();
}
