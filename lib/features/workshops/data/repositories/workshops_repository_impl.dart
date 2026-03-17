import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/network/network_info.dart';
import 'package:sysworks_talleres/core/storage/secure_storage.dart';
import 'package:sysworks_talleres/core/constants/app_constants.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';
import 'package:sysworks_talleres/features/workshops/domain/repositories/workshops_repository.dart';
import 'package:sysworks_talleres/features/workshops/data/datasources/workshops_local_datasource.dart';
import 'package:sysworks_talleres/features/workshops/data/datasources/workshops_remote_datasource.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/device_status.dart';
import 'package:uuid/uuid.dart';

class WorkshopsRepositoryImpl implements WorkshopsRepository {
  final WorkshopsRemoteDataSource _remote;
  final WorkshopsLocalDataSource _local;
  final NetworkInfo _networkInfo;
  final SecureStorageService _secureStorage;

  static const _uuid = Uuid();

  const WorkshopsRepositoryImpl({
    required WorkshopsRemoteDataSource remote,
    required WorkshopsLocalDataSource local,
    required NetworkInfo networkInfo,
    required SecureStorageService secureStorage,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo,
        _secureStorage = secureStorage;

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
    } on DeviceRevokedException {
      return const Left(DeviceRevokedFailure());
    } on DeviceNotEnrolledException {
      return const Left(DeviceNotEnrolledFailure());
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
    } on DeviceRevokedException {
      return const Left(DeviceRevokedFailure());
    } on DeviceNotEnrolledException {
      return const Left(DeviceNotEnrolledFailure());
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

  @override
  Future<Either<Failure, void>> pairDeviceByToken(String pairingToken) async {
    if (pairingToken.trim().isEmpty) {
      return const Left(ValidationFailure('Token de vinculación inválido.'));
    }

    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) return const Left(NetworkFailure());

    try {
      final deviceUuid = await _getOrCreateDeviceUuid();

      await _remote.pairDevice(
        pairingToken: pairingToken.trim(),
        deviceUuid: deviceUuid,
        deviceName: AppConstants.appName,
        platform: 'android',
        appVersion: AppConstants.appVersion,
      );

      return const Right(null);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, errors: e.errors));
    } on UnauthorizedException {
      return const Left(UnauthorizedFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(UnexpectedFailure('No se pudo vincular el dispositivo.'));
    }
  }

  Future<String> _getOrCreateDeviceUuid() async {
    final existing = await _secureStorage.getDeviceUuid();
    if (existing != null && existing.isNotEmpty) return existing;

    final generated = _uuid.v4();
    await _secureStorage.saveDeviceUuid(generated);
    return generated;
  }

  @override
  Future<Either<Failure, DeviceStatus>> checkDeviceStatus() async {
    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) return const Left(NetworkFailure());

    try {
      final result = await _remote.checkDeviceStatus();
      return Right(result);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
