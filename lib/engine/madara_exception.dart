/// Erro esperado do madara: a mensagem vai para o usuário e o processo sai
/// com [exitCode] (1 por padrão), sem stack trace.
class MadaraException implements Exception {
  const MadaraException(this.message, {this.exitCode = 1});

  final String message;
  final int exitCode;

  @override
  String toString() => message;
}
