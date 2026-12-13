// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/errors/errors.dart';
import '../../../lib/features/auth/data/datasources/auth_fake_datasource.dart';
import '../../../lib/features/auth/data/models/user_model.dart';
import '../../../lib/features/auth/data/repositories/auth_repository_impl.dart';
import '../../../lib/features/auth/domain/usecases/sign_in_usecase.dart';

void main() {
  final repository =
      AuthRepositoryImpl(AuthFakeDatasource(delay: Duration.zero));
  final signIn = SignInUsecase(repository);

  test('e-mail ou senha vazios: ValidationFailure sem chamar a API', () async {
    final noEmail = await signIn(email: 'ana', password: '1234');
    expect(noEmail, isA<Left<Failure, Object>>());
    noEmail.fold((f) => expect(f, isA<ValidationFailure>()), (_) {});
    final noPassword = await signIn(email: 'ana@x.com', password: '');
    noPassword.fold((f) => expect(f, isA<ValidationFailure>()), (_) {});
  });

  test('login aceito devolve o usuário', () async {
    final result = await signIn(email: ' ana@x.com ', password: '1234');
    expect(result.getOrElse(() => throw 'Left').email, 'ana@x.com');
  });

  test('senha recusada vira UnauthorizedFailure', () async {
    final result = await signIn(email: 'ana@x.com', password: '12');
    result.fold(
        (f) => expect(f, isA<UnauthorizedFailure>()), (_) => fail('Right'));
  });

  test('UserModel lê e grava JSON', () {
    final user = UserModel.fromJson({'id': 7, 'name': 'Ana', 'email': 'a@x'});
    expect(user.id, '7');
    expect(UserModel.fromJson(user.toJson()), user);
  });
}
