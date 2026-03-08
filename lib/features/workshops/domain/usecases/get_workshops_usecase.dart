import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/utils/usecase.dart';
import 'package:sysworks_talleres/features/workshops/domain/entities/workshop.dart';
import 'package:sysworks_talleres/features/workshops/domain/repositories/workshops_repository.dart';

class GetWorkshopsParams {
  final bool forceRefresh;
  const GetWorkshopsParams({this.forceRefresh = false});
}

class GetWorkshopsUseCase
    implements UseCase<List<Workshop>, GetWorkshopsParams> {
  final WorkshopsRepository _repository;
  const GetWorkshopsUseCase(this._repository);

  @override
  Future<Either<Failure, List<Workshop>>> call(GetWorkshopsParams params) =>
      _repository.getWorkshops(forceRefresh: params.forceRefresh);
}
