import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/utils/usecase.dart';
import 'package:sysworks_talleres/features/auth/domain/repositories/auth_repository.dart';

final class LogoutUseCase implements UseCaseNoParams<void> {
  final AuthRepository _repository;

  const LogoutUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call() => _repository.logout();
}
