import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/activity.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/damage_type.dart';
import 'package:sysworks_talleres/features/catalog/domain/entities/workshop_operator.dart';

abstract interface class CatalogRepository {
  Future<Either<Failure, List<Activity>>> getActivities({
    bool forceRefresh = false,
  });

  Future<Either<Failure, List<WorkshopOperator>>> getOperators({
    bool forceRefresh = false,
  });

  Future<Either<Failure, List<DamageType>>> getDamageTypes({
    bool forceRefresh = false,
  });

  /// Invalida el caché local del catálogo.
  Future<void> clearCache();
}
