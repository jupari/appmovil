import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/activity.dart';
import 'package:sysworks_talleres/features/catalog/domain/repositories/catalog_repository.dart';

class GetActivitiesUseCase {
  final CatalogRepository _repo;

  GetActivitiesUseCase(this._repo);

  Future<Either<Failure, List<Activity>>> call({
    bool forceRefresh = false,
  }) =>
      _repo.getActivities(forceRefresh: forceRefresh);
}
