import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:flutter/services.dart';
import 'package:logger/logger.dart';

import 'package:sysworks_talleres/core/storage/secure_storage.dart';

/// Resultado de la autenticación biométrica.
enum BiometricResult {
  success,
  failed,
  notAvailable,
  notEnrolled,
  lockedOut,
  cancelled,
  error,
}

/// Servicio de autenticación biométrica (huella / FaceID).
///
/// Responsabilidades:
/// - Verificar disponibilidad de biometría en el dispositivo.
/// - Autenticar al usuario de forma local.
/// - Gestionar la preferencia de biometría habilitada/deshabilitada.
class BiometricService {
  final LocalAuthentication _auth;
  final SecureStorageService _secureStorage;
  final Logger _logger;

  const BiometricService(this._auth, this._secureStorage, this._logger);

  // ─── Disponibilidad ───────────────────────────────────────────────────

  /// ¿El dispositivo soporta biometría y hay al menos un método enrollado?
  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      if (!canCheck || !isDeviceSupported) return false;

      final enrolled = await _auth.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } catch (e) {
      _logger.w('[Biometrics] Error al verificar disponibilidad: $e');
      return false;
    }
  }

  /// Lista de tipos biométricos disponibles en el dispositivo.
  Future<List<BiometricType>> getAvailableTypes() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  /// ¿Tiene el usuario la biometría habilitada en la app?
  Future<bool> isEnabled() => _secureStorage.isBiometricEnabled();

  // ─── Autenticación ────────────────────────────────────────────────────

  /// Lanza el diálogo nativo de biometría.
  /// Retorna [BiometricResult.success] si el usuario se autentica.
  Future<BiometricResult> authenticate() async {
    if (!await isAvailable()) {
      return BiometricResult.notAvailable;
    }
    if (!await isEnabled()) {
      return BiometricResult.notAvailable;
    }

    try {
      final authenticated = await _auth.authenticate(
        localizedReason:
            'Confirma tu identidad para acceder a SysWorks Talleres',
        options: const AuthenticationOptions(
          biometricOnly: false, // Permite PIN como alternativa
          stickyAuth: true,     // Persiste si la app va a background
          sensitiveTransaction: false,
        ),
      );

      return authenticated ? BiometricResult.success : BiometricResult.failed;
    } on PlatformException catch (e) {
      _logger.w('[Biometrics] Error de plataforma: ${e.code} — ${e.message}');
      return _mapErrorCode(e.code);
    } catch (e) {
      _logger.e('[Biometrics] Error inesperado: $e');
      return BiometricResult.error;
    }
  }

  // ─── Configuración ────────────────────────────────────────────────────

  /// Activa la biometría para futuros logins.
  /// Verificar primero que el usuario puede autenticarse.
  Future<bool> enable() async {
    final result = await authenticate();
    if (result != BiometricResult.success) return false;
    await _secureStorage.setBiometricEnabled(true);
    return true;
  }

  /// Desactiva el login biométrico.
  Future<void> disable() => _secureStorage.setBiometricEnabled(false);

  /// Texto descriptivo del tipo de biometría disponible.
  Future<String> getBiometricLabel() async {
    final types = await getAvailableTypes();
    if (types.contains(BiometricType.face)) return 'Face ID';
    if (types.contains(BiometricType.fingerprint)) return 'Huella digital';
    if (types.contains(BiometricType.iris)) return 'Reconocimiento de iris';
    return 'Biometría';
  }

  /// Ícono representativo del tipo de biometría disponible.
  Future<String> getBiometricIconName() async {
    final types = await getAvailableTypes();
    if (types.contains(BiometricType.face)) return 'face_id';
    return 'fingerprint';
  }

  // ─── Mapeo de errores ─────────────────────────────────────────────────

  BiometricResult _mapErrorCode(String code) => switch (code) {
        auth_error.notAvailable => BiometricResult.notAvailable,
        auth_error.notEnrolled => BiometricResult.notEnrolled,
        auth_error.lockedOut ||
        auth_error.permanentlyLockedOut =>
          BiometricResult.lockedOut,
        auth_error.passcodeNotSet => BiometricResult.notEnrolled,
        _ => BiometricResult.cancelled,
      };
}
