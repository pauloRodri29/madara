import '../../../../core/errors/errors.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Entrar: confere o formulário e chama o repositório.
class SignInUsecase {
  const SignInUsecase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
  }) async {
    final e = email.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      return const Left(ValidationFailure('Informe um e-mail válido.'));
    }
    if (password.isEmpty) {
      return const Left(ValidationFailure('Informe a senha.'));
    }
    return _repository.signIn(email: e, password: password);
  }
}
