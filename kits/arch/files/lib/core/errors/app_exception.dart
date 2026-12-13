/// Erro das camadas de dados (datasource, `ApiClient`). O repositório
/// converte em `Failure` com `guard`, e a tela só vê `Failure`.
abstract class AppException implements Exception {
  const AppException(this.message);

  /// Mensagem para mostrar ao usuário.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Sem conexão, tempo esgotado ou requisição cancelada.
class NetworkException extends AppException {
  const NetworkException([super.message = 'Sem conexão com o servidor.']);
}

/// O servidor respondeu com erro (4xx/5xx que não seja de autenticação).
class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});

  final int? statusCode;
}

/// 401/403, ou login recusado.
class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Sessão inválida ou expirada.']);
}

/// Falha ao ler ou gravar dados locais.
class CacheException extends AppException {
  const CacheException(
      [super.message = 'Não foi possível ler os dados salvos.']);
}
