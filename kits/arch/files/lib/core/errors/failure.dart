import 'package:flutter/foundation.dart';

import 'app_exception.dart';

/// O erro que chega à tela, sempre dentro de um `Left` do `Either`.
@immutable
abstract class Failure {
  const Failure(this.message);

  /// Mensagem para mostrar ao usuário.
  final String message;

  /// Converte qualquer erro em [Failure]. Erros que não são [AppException]
  /// (ex.: JSON num formato inesperado) viram [UnexpectedFailure].
  factory Failure.from(Object error) => switch (error) {
        Failure() => error,
        NetworkException(:final message) => NetworkFailure(message),
        UnauthorizedException(:final message) => UnauthorizedFailure(message),
        ServerException(:final message, :final statusCode) =>
          ServerFailure(message, statusCode: statusCode),
        CacheException(:final message) => CacheFailure(message),
        AppException(:final message) => UnexpectedFailure(message),
        _ => const UnexpectedFailure(),
      };

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is Failure &&
      other.message == message;

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @override
  String toString() => '$runtimeType($message)';
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sem conexão com o servidor.']);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Sessão inválida ou expirada.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Não foi possível ler os dados salvos.']);
}

/// Dado inválido digitado pelo usuário (o usecase recusa antes de chamar o
/// repositório).
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Algo deu errado. Tente de novo.']);
}
