import 'dart:convert';

import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/storage/secure_storage.dart';
import 'package:sysworks_talleres/features/auth/data/models/user_model.dart';

abstract interface class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel> getCachedUser();
  Future<bool> hasSession();
  Future<void> clearSession();
}

final class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorageService _secureStorage;

  const AuthLocalDataSourceImpl(this._secureStorage);

  @override
  Future<void> cacheUser(UserModel user) async {
    await Future.wait([
      _secureStorage.saveUserId(user.id.toString()),
      _secureStorage.saveUserRole(user.role),
      _secureStorage.savePermissions(jsonEncode(user.permissions)),
    ]);
  }

  @override
  Future<UserModel> getCachedUser() async {
    final userId = await _secureStorage.getUserId();
    final role = await _secureStorage.getUserRole();
    final permissionsJson = await _secureStorage.getPermissions();

    if (userId == null || role == null) {
      throw const CacheException('No hay usuario en caché.');
    }

    final permissions = permissionsJson != null
        ? (jsonDecode(permissionsJson) as List).cast<String>()
        : <String>[];

    // Datos mínimos para re-construir el usuario desde caché
    return UserModel(
      id: int.parse(userId),
      name: '', // se recarga en background si hay conexión
      email: '',
      role: role,
      workshopIds: const [],
      permissions: permissions,
    );
  }

  @override
  Future<bool> hasSession() => _secureStorage.hasSession();

  @override
  Future<void> clearSession() => _secureStorage.clearSession();
}
