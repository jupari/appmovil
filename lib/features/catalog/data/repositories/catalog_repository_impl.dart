import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/network/network_info.dart';

import 'package:sysworks_talleres/features/catalog/domain/entities/activity.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/damage_type.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/workshop_operator.dart';
import 'package:sysworks_talleres/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:sysworks_talleres/features/catalog/data/datasources/catalog_local_datasource.dart';
import 'package:sysworks_talleres/features/catalog/data/datasources/catalog_remote_datasource.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  final CatalogRemoteDataSource _remote;
  final CatalogLocalDataSource _local;
  final NetworkInfo _networkInfo;

  const CatalogRepositoryImpl({
    required CatalogRemoteDataSource remote,
    required CatalogLocalDataSource local,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<Activity>>> getActivities({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _local.getCachedActivities();
      if (cached != null && cached.isNotEmpty) return Right(cached);
    }

    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) {
      final cached = _local.getCachedActivities();
      if (cached != null) return Right(cached);
      return const Left(NetworkFailure());
    }

    try {
      final models = await _remote.getActivities();
      await _local.cacheActivities(models);
      return Right(models);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on AppException catch (e) {
      final cached = _local.getCachedActivities();
      if (cached != null && cached.isNotEmpty) return Right(cached);
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<WorkshopOperator>>> getOperators({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _local.getCachedOperators();
      if (cached != null && cached.isNotEmpty) return Right(cached);
    }

    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) {
      final cached = _local.getCachedOperators();
      if (cached != null) return Right(cached);
      return const Left(NetworkFailure());
    }

    try {
      final models = await _remote.getOperators();
      await _local.cacheOperators(models);
      return Right(models);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on AppException catch (e) {
      final cached = _local.getCachedOperators();
      if (cached != null && cached.isNotEmpty) return Right(cached);
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<DamageType>>> getDamageTypes({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _local.getCachedDamageTypes();
      if (cached != null && cached.isNotEmpty) return Right(cached);
    }

    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) {
      final cached = _local.getCachedDamageTypes();
      if (cached != null) return Right(cached);
      return const Left(NetworkFailure());
    }

    try {
      final models = await _remote.getDamageTypes();
      await _local.cacheDamageTypes(models);
      return Right(models);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on AppException catch (e) {
      final cached = _local.getCachedDamageTypes();
      if (cached != null && cached.isNotEmpty) return Right(cached);
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<void> clearCache() => _local.clearCache();
}
