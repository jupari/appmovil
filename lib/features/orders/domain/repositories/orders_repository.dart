import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';

abstract interface class OrdersRepository {
  /// Retorna las órdenes de producción de un taller.
  Future<Either<Failure, List<ProductionOrder>>> getOrdersByWorkshop(
    int workshopId, {
    bool forceRefresh = false,
  });

  /// Retorna el detalle de una orden específica.
  Future<Either<Failure, ProductionOrder>> getOrderDetail(int orderId);
}
