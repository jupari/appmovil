import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:sysworks_talleres/core/constants/app_constants.dart';

/// Wrapper sobre FlutterSecureStorage para manejo centralizado
/// de tokens, credenciales y datos sensibles de sesión.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  const SecureStorageService(this._storage);

  // ─── Tokens ───────────────────────────────────────────────────────────────
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: AppConstants.kAccessToken, value: accessToken),
      _storage.write(key: AppConstants.kRefreshToken, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() =>
      _storage.read(key: AppConstants.kAccessToken);

  Future<String?> getRefreshToken() =>
      _storage.read(key: AppConstants.kRefreshToken);

  Future<void> updateAccessToken(String token) =>
      _storage.write(key: AppConstants.kAccessToken, value: token);

  // ─── Sesión ───────────────────────────────────────────────────────────────
  Future<void> saveUserId(String userId) =>
      _storage.write(key: AppConstants.kUserId, value: userId);

  Future<String?> getUserId() => _storage.read(key: AppConstants.kUserId);

  Future<void> saveUserRole(String role) =>
      _storage.write(key: AppConstants.kUserRole, value: role);

  Future<String?> getUserRole() => _storage.read(key: AppConstants.kUserRole);

  Future<void> savePermissions(String permissionsJson) =>
      _storage.write(key: AppConstants.kUserPermissions, value: permissionsJson);

  Future<String?> getPermissions() =>
      _storage.read(key: AppConstants.kUserPermissions);

    // ─── Dispositivo ─────────────────────────────────────────────────────────
    Future<void> saveDeviceUuid(String uuid) =>
      _storage.write(key: AppConstants.kDeviceUuid, value: uuid);

    Future<String?> getDeviceUuid() =>
      _storage.read(key: AppConstants.kDeviceUuid);

  // ─── Sync ─────────────────────────────────────────────────────────────────
  Future<void> saveLastSyncAt(String isoDate) =>
      _storage.write(key: AppConstants.kLastSyncAt, value: isoDate);

  Future<String?> getLastSyncAt() =>
      _storage.read(key: AppConstants.kLastSyncAt);

  // ─── Biometría ────────────────────────────────────────────────────────────
  Future<void> setBiometricEnabled(bool enabled) =>
      _storage.write(
        key: AppConstants.kBiometricEnabled,
        value: enabled.toString(),
      );

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: AppConstants.kBiometricEnabled);
    return value == 'true';
  }

  // ─── Limpieza al cerrar sesión ────────────────────────────────────────────
  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: AppConstants.kAccessToken),
      _storage.delete(key: AppConstants.kRefreshToken),
      _storage.delete(key: AppConstants.kUserId),
      _storage.delete(key: AppConstants.kUserRole),
      _storage.delete(key: AppConstants.kUserPermissions),
      _storage.delete(key: AppConstants.kLastSyncAt),
      _storage.delete(key: AppConstants.kDeviceUuid),
    ]);
  }

  /// Verifica si existe una sesión guardada (token presente)
  Future<bool> hasSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
