import '../models/user_model.dart';

/// Fonte dos dados de autenticação. Lança `AppException` quando falha.
abstract interface class AuthDatasource {
  Future<UserModel> signIn({required String email, required String password});

  Future<void> signOut();
}
