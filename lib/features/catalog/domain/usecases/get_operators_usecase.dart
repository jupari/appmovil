import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/workshop_operator.dart';
import 'package:sysworks_talleres/features/catalog/domain/repositories/catalog_repository.dart';

class GetOperatorsUseCase {
  final CatalogRepository _repo;

  GetOperatorsUseCase(this._repo);

  Future<Either<Failure, List<WorkshopOperator>>> call({
    bool forceRefresh = false,
  }) =>
      _repo.getOperators(forceRefresh: forceRefresh);
}
