import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'package:sysworks_talleres/core/error/failures.dart';
import 'package:sysworks_talleres/core/utils/usecase.dart';
import 'package:sysworks_talleres/features/auth/domain/entities/user.dart';
import 'package:sysworks_talleres/features/auth/domain/repositories/auth_repository.dart';

final class LoginUseCase implements UseCase<User, LoginParams> {
  final AuthRepository _repository;

  const LoginUseCase(this._repository);

  @override
  Future<Either<Failure, User>> call(LoginParams params) =>
      _repository.login(email: params.email, password: params.password);
}

final class LoginParams extends Equatable {
  final String email;
  final String password;

  const LoginParams({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}
