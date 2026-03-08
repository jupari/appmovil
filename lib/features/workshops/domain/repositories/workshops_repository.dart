import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';

abstract interface class WorkshopsRepository {
  /// Retorna los talleres accesibles por el usuario autenticado.
  /// [forceRefresh] true para forzar llamada al API ignorando la caché.
  Future<Either<Failure, List<Workshop>>> getWorkshops({
    bool forceRefresh = false,
  });

  /// Retorna el detalle de un taller específico.
  Future<Either<Failure, Workshop>> getWorkshopDetail(int workshopId);
}
