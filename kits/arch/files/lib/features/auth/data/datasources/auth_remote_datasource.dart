import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';
import 'auth_datasource.dart';

/// Autenticação pela API. Ajuste os caminhos e o formato ao seu backend.
///
/// Espera `POST /auth/login` → `{"token": "...", "user": {"id", "name", "email"}}`.
class AuthRemoteDatasource implements AuthDatasource {
  AuthRemoteDatasource(this._api);

  final ApiClient _api;

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final json = await _api.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    ) as Map<String, Object?>;
    _api.token = json['token'] as String?;
    return UserModel.fromJson(json['user'] as Map<String, Object?>);
  }

  @override
  Future<void> signOut() async => _api.token = null;
}
