import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/utils/usecase.dart';
import 'package:sysworks_talleres/features/orders/domain/entities/production_order.dart';
import 'package:sysworks_talleres/features/orders/domain/repositories/orders_repository.dart';

class GetOrdersByWorkshopParams {
  final int workshopId;
  final bool forceRefresh;
  const GetOrdersByWorkshopParams({
    required this.workshopId,
    this.forceRefresh = false,
  });
}

class GetOrdersByWorkshopUseCase
    implements UseCase<List<ProductionOrder>, GetOrdersByWorkshopParams> {
  final OrdersRepository _repository;
  const GetOrdersByWorkshopUseCase(this._repository);

  @override
  Future<Either<Failure, List<ProductionOrder>>> call(
    GetOrdersByWorkshopParams params,
  ) =>
      _repository.getOrdersByWorkshop(
        params.workshopId,
        forceRefresh: params.forceRefresh,
      );
}
