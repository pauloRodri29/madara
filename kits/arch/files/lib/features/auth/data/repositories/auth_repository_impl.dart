import '../../../../core/errors/errors.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._datasource);

  final AuthDatasource _datasource;

  @override
  Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
  }) =>
      guard(() => _datasource.signIn(email: email, password: password));

  @override
  Future<Either<Failure, Unit>> signOut() => guard(() async {
        await _datasource.signOut();
        return unit;
      });
}
