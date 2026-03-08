import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/network/network_info.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';
import 'package:sysworks_talleres/features/workshops/domain/repositories/workshops_repository.dart';
import 'package:sysworks_talleres/features/workshops/data/datasources/workshops_local_datasource.dart';
import 'package:sysworks_talleres/features/workshops/data/datasources/workshops_remote_datasource.dart';

class WorkshopsRepositoryImpl implements WorkshopsRepository {
  final WorkshopsRemoteDataSource _remote;
  final WorkshopsLocalDataSource _local;
  final NetworkInfo _networkInfo;

  const WorkshopsRepositoryImpl({
    required WorkshopsRemoteDataSource remote,
    required WorkshopsLocalDataSource local,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<Workshop>>> getWorkshops({
    bool forceRefresh = false,
  }) async {
    // Retornar caché si está vigente y no se fuerza refresh
    if (!forceRefresh) {
      final cached = _local.getCachedWorkshops();
      if (cached != null && cached.isNotEmpty) {
        return Right(cached);
      }
    }

    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) {
      final cached = _local.getCachedWorkshops();
      if (cached != null) return Right(cached);
      return const Left(NetworkFailure());
    }

    try {
      final workshops = await _remote.getWorkshops();
      await _local.cacheWorkshops(workshops);
      return Right(workshops);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on UnauthorizedException {
      return const Left(UnauthorizedFailure());
    } on AppException catch (e) {
      // En error de red, ceder a caché si existe
      final cached = _local.getCachedWorkshops();
      if (cached != null && cached.isNotEmpty) return Right(cached);
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Workshop>> getWorkshopDetail(int workshopId) async {
    // Intentar caché primero
    final cached = _local.getCachedWorkshopDetail(workshopId);
    if (cached != null) {
      // Refrescar en background si hay conexión (fire & forget)
      _refreshDetailInBackground(workshopId);
      return Right(cached);
    }

    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) return const Left(NetworkFailure());

    try {
      final workshop = await _remote.getWorkshopDetail(workshopId);
      await _local.cacheWorkshopDetail(workshop);
      return Right(workshop);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on UnauthorizedException {
      return const Left(WorkshopNotAuthorizedFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  void _refreshDetailInBackground(int workshopId) {
    _networkInfo.isConnected.then((connected) {
      if (connected) {
        _remote.getWorkshopDetail(workshopId).then(
          (w) => _local.cacheWorkshopDetail(w),
          onError: (_) {}, // Silencioso — el caché es suficiente
        );
      }
    });
  }
}
