import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/storage/secure_storage.dart';
import 'package:sysworks_talleres/features/auth/domain/entities/user.dart';
import 'package:sysworks_talleres/features/auth/domain/repositories/auth_repository.dart';
import 'package:sysworks_talleres/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:sysworks_talleres/features/auth/data/datasources/auth_remote_datasource.dart';

final class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final SecureStorageService _secureStorage;

  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    required SecureStorageService secureStorage,
  })  : _remote = remote,
        _local = local,
        _secureStorage = secureStorage;

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _remote.login(email: email, password: password);

      // Guardar tokens de forma segura
      await _secureStorage.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );

      // Cachear usuario localmente
      await _local.cacheUser(result.user);

      return Right(result.user);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    } on AppException catch (e) {
      return Left(UnexpectedFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // Primero limpiamos localmente para garantizar el logout
      // aunque el servidor falle
      await _local.clearSession();

      // Luego intentamos invalidar en el servidor (best effort)
      try {
        await _remote.logout();
      } catch (_) {
        // Si el server falla, no es crítico — sesión ya fue limpiada localmente
      }

      return const Right(null);
    } on AppException catch (e) {
      return Left(UnexpectedFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final user = await _local.getCachedUser();
      return Right(user);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, String>> refreshToken() async {
    try {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken == null) return const Left(SessionExpiredFailure());

      final newToken = await _remote.refreshToken(refreshToken);
      await _secureStorage.updateAccessToken(newToken);
      return Right(newToken);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on AppException catch (e) {
      return Left(UnexpectedFailure(e.message));
    }
  }

  @override
  Future<bool> hasActiveSession() => _local.hasSession();
}
