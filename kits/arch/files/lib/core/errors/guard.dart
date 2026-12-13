import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import 'failure.dart';

/// Roda [run] e devolve `Right(resultado)`, ou `Left(Failure)` se ele lançar.
/// É o `try/catch` de todo repositório:
///
/// ```dart
/// Future<Either<Failure, UserEntity>> signIn(...) =>
///     guard(() => datasource.signIn(...));
/// ```
Future<Either<Failure, T>> guard<T>(Future<T> Function() run) async {
  try {
    return Right(await run());
  } catch (error, stack) {
    final failure = Failure.from(error);
    if (failure is UnexpectedFailure) {
      debugPrint('guard: erro inesperado: $error\n$stack');
    }
    return Left(failure);
  }
}
