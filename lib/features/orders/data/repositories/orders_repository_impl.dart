import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/network/network_info.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/workshop_operator.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';
import 'package:sysworks_talleres/features/orders/domain/repositories/orders_repository.dart';
import 'package:sysworks_talleres/features/orders/data/datasources/orders_local_datasource.dart';
import 'package:sysworks_talleres/features/orders/data/datasources/orders_remote_datasource.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersRemoteDataSource _remote;
  final OrdersLocalDataSource _local;
  final NetworkInfo _networkInfo;

  const OrdersRepositoryImpl({
    required OrdersRemoteDataSource remote,
    required OrdersLocalDataSource local,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<ProductionOrder>>> getOrdersByWorkshop(
    int workshopId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _local.getCachedOrders(workshopId);
      if (cached != null && cached.isNotEmpty) return Right(cached);
    }

    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) {
      final cached = _local.getCachedOrders(workshopId);
      if (cached != null) return Right(cached);
      return const Left(NetworkFailure());
    }

    try {
      final orders = await _remote.getOrdersByWorkshop(workshopId);
      await _local.cacheOrders(workshopId, orders);
      return Right(orders);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on DeviceRevokedException {
      return const Left(DeviceRevokedFailure());
    } on DeviceNotEnrolledException {
      return const Left(DeviceNotEnrolledFailure());
    } on UnauthorizedException {
      return const Left(UnauthorizedFailure());
    } on AppException catch (e) {
      final cached = _local.getCachedOrders(workshopId);
      if (cached != null && cached.isNotEmpty) return Right(cached);
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, ProductionOrder>> getOrderDetail(int orderId) async {
    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) return const Left(NetworkFailure());

    try {
      final order = await _remote.getOrderDetail(orderId);
      return Right(order);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on DeviceRevokedException {
      return const Left(DeviceRevokedFailure());
    } on DeviceNotEnrolledException {
      return const Left(DeviceNotEnrolledFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, ProductionOrder>> updateOrderStatus(
    int orderId,
    String status,
  ) async {
    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) return const Left(NetworkFailure());

    try {
      final order = await _remote.updateStatus(orderId, status);
      return Right(order);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on DeviceNotEnrolledException {
      return const Left(DeviceNotEnrolledFailure());
    } on ValidationException catch (e) {
      return Left(ServerFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<WorkshopOperator>>> getWorkshopOperators(
    int workshopId,
  ) async {
    final isConnected = await _networkInfo.isConnected;
    if (!isConnected) return const Left(NetworkFailure());

    try {
      final operators = await _remote.getWorkshopOperators(workshopId);
      return Right(operators);
    } on SessionExpiredException {
      return const Left(SessionExpiredFailure());
    } on DeviceNotEnrolledException {
      return const Left(DeviceNotEnrolledFailure());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
