import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/utils/usecase.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';
import 'package:sysworks_talleres/features/workshops/domain/repositories/workshops_repository.dart';

class GetWorkshopDetailUseCase implements UseCase<Workshop, int> {
  final WorkshopsRepository _repository;
  const GetWorkshopDetailUseCase(this._repository);

  @override
  Future<Either<Failure, Workshop>> call(int workshopId) =>
      _repository.getWorkshopDetail(workshopId);
}
