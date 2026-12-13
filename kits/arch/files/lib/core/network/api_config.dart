/// Configuração da API, por `--dart-define`:
///
/// ```
/// flutter run --dart-define=API_URL=<endereço da API>
/// ```
///
/// Sem `API_URL`, os módulos usam os datasources falsos (dados em memória):
/// o app roda sem backend.
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment('API_URL');

  /// Usar os datasources falsos (sem `API_URL`).
  static bool get useFake => baseUrl.isEmpty;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
