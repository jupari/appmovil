import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/damage_type.dart';
import 'package:sysworks_talleres/features/catalog/domain/repositories/catalog_repository.dart';

class GetDamageTypesUseCase {
  final CatalogRepository _repo;

  GetDamageTypesUseCase(this._repo);

  Future<Either<Failure, List<DamageType>>> call({
    bool forceRefresh = false,
  }) =>
      _repo.getDamageTypes(forceRefresh: forceRefresh);
}
