import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/utils/usecase.dart';
import 'package:sysworks_talleres/features/auth/domain/entities/user.dart';
import 'package:sysworks_talleres/features/auth/domain/repositories/auth_repository.dart';

final class GetCurrentUserUseCase implements UseCaseNoParams<User> {
  final AuthRepository _repository;

  const GetCurrentUserUseCase(this._repository);

  @override
  Future<Either<Failure, User>> call() => _repository.getCurrentUser();
}
