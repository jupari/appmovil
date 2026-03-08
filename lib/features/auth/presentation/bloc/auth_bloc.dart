import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sysworks_talleres/core/auth/biometric_service.dart';
import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/auth/domain/repositories/auth_repository.dart';
import 'package:sysworks_talleres/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:sysworks_talleres/features/auth/domain/usecases/login_usecase.dart';
import 'package:sysworks_talleres/features/auth/domain/usecases/logout_usecase.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_event.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_state.dart';
import 'package:sysworks_talleres/core/sync/background_service.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final AuthRepository _authRepository;
  final BiometricService _biometricService;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required AuthRepository authRepository,
    required BiometricService biometricService,
  })  : _loginUseCase = loginUseCase,
        _logoutUseCase = logoutUseCase,
        _getCurrentUserUseCase = getCurrentUserUseCase,
        _authRepository = authRepository,
        _biometricService = biometricService,
        super(const AuthInitial()) {
    on<AuthCheckSessionEvent>(_onCheckSession);
    on<AuthLoginEvent>(_onLogin);
    on<AuthBiometricLoginEvent>(_onBiometricLogin);
    on<AuthLogoutEvent>(_onLogout);
    on<AuthSessionExpiredEvent>(_onSessionExpired);
    on<AuthToggleBiometricEvent>(_onToggleBiometric);
  }

  // ─── Check Session ────────────────────────────────────────────────────

  Future<void> _onCheckSession(
    AuthCheckSessionEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthCheckingSession());

    final hasSession = await _authRepository.hasActiveSession();
    if (!hasSession) {
      emit(const AuthUnauthenticated());
      return;
    }

    final result = await _getCurrentUserUseCase();
    result.fold(
      (failure) => emit(const AuthUnauthenticated()),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  // ─── Login con credenciales ───────────────────────────────────────────

  Future<void> _onLogin(
    AuthLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _loginUseCase(
      LoginParams(email: event.email, password: event.password),
    );

    result.fold(
      (failure) => emit(AuthError(_mapFailureToMessage(failure))),
      (user) {
        emit(AuthAuthenticated(user));
        // Iniciar sync en background al autenticarse
        BackgroundService.triggerImmediateSync();
      },
    );
  }

  // ─── Login biométrico ─────────────────────────────────────────────────

  Future<void> _onBiometricLogin(
    AuthBiometricLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    // La biometría solo autentica localmente — restauramos la sesión desde caché
    final result = await _biometricService.authenticate();

    switch (result) {
      case BiometricResult.success:
        emit(const AuthLoading());
        final userResult = await _getCurrentUserUseCase();
        userResult.fold(
          // Sin datos en caché → sesión expirada, debe hacer login con credenciales
          (failure) => emit(const AuthError(
            'No se encontró sesión activa. Inicia sesión con tu correo y contraseña.',
          )),
          (user) {
            emit(AuthAuthenticated(user));
            BackgroundService.triggerImmediateSync();
          },
        );

      case BiometricResult.cancelled:
        // No hacer nada — el usuario canceló voluntariamente
        break;

      case BiometricResult.lockedOut:
        emit(const AuthError(
          'Demasiados intentos fallidos. Usa tu contraseña para acceder.',
        ));

      case BiometricResult.notAvailable:
      case BiometricResult.notEnrolled:
        emit(const AuthError(
          'Biometría no disponible. Actívala en Ajustes del dispositivo.',
        ));

      case BiometricResult.failed:
      case BiometricResult.error:
        emit(const AuthError('No se pudo verificar tu identidad.'));
    }
  }

  // ─── Toggle biometría ─────────────────────────────────────────────────

  Future<void> _onToggleBiometric(
    AuthToggleBiometricEvent event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AuthAuthenticated) return;

    if (event.enable) {
      final enabled = await _biometricService.enable();
      if (!enabled) {
        emit(const AuthError(
          'No se pudo activar la biometría. Intenta de nuevo.',
        ));
        // Restaurar estado previo
        emit(currentState);
      }
    } else {
      await _biometricService.disable();
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────

  Future<void> _onLogout(
    AuthLogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    // Cancelar tareas de sync en background al cerrar sesión
    await BackgroundService.cancelAll();
    await _logoutUseCase();
    emit(const AuthUnauthenticated());
  }

  // ─── Sesión expirada ──────────────────────────────────────────────────

  void _onSessionExpired(
    AuthSessionExpiredEvent event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthSessionExpired());
  }

  // ─── Helpers ──────────────────────────────────────────────────────────

  /// Convierte un [Failure] en un mensaje legible para el usuario.
  /// No expone detalles técnicos ni stack traces.
  String _mapFailureToMessage(Failure failure) => switch (failure) {
        AuthFailure() => 'Correo o contraseña incorrectos.',
        SessionExpiredFailure() => 'Tu sesión ha expirado. Por favor inicia sesión de nuevo.',
        NetworkFailure() =>
          'Sin conexión a internet. Verifica tu red e intenta de nuevo.',
        ValidationFailure(errors: final errors) =>
          errors?.values.expand((e) => e).join('\n') ??
              failure.message,
        UnauthorizedFailure() =>
          'No tienes autorización para acceder. Contacta a tu administrador.',
        ServerFailure() =>
          'El servidor no responde. Intenta más tarde.',
        TimeoutFailure() =>
          'La conexión tardó demasiado. Intenta de nuevo.',
        _ => 'Ocurrió un error inesperado. Intenta de nuevo.',
      };
}
