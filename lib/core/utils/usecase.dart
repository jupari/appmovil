import 'package:dartz/dartz.dart';

import 'package:sysworks_talleres/core/error/failures.dart';

/// Contrato base para todos los UseCase que retornan un resultado.
/// [Type] = tipo de retorno exitoso
/// [Params] = parámetros de entrada
abstract interface class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// UseCase sin parámetros
abstract interface class UseCaseNoParams<Type> {
  Future<Either<Failure, Type>> call();
}

/// Clase vacía para UseCases que no necesitan parámetros
final class NoParams {
  const NoParams();
}
