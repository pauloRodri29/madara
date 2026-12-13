import '../../../../core/errors/app_exception.dart';
import '../models/user_model.dart';
import 'auth_datasource.dart';

/// Autenticação em memória, para rodar sem backend (sem `API_URL`). Aceita
/// qualquer e-mail com senha de 4 caracteres ou mais.
class AuthFakeDatasource implements AuthDatasource {
  AuthFakeDatasource({this.delay = const Duration(milliseconds: 400)});

  /// Simula a rede.
  final Duration delay;

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (password.length < 4) {
      throw const UnauthorizedException('E-mail ou senha inválidos.');
    }
    final name = email.split('@').first;
    return UserModel(id: '1', name: name, email: email);
  }

  @override
  Future<void> signOut() => Future<void>.delayed(delay);
}
