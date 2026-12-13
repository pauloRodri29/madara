import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import 'data/datasources/auth_fake_datasource.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/sign_in_usecase.dart';
import 'domain/usecases/sign_out_usecase.dart';
import 'presentation/auth_controller.dart';

/// Monta as peças da feature auth.
class AuthModule {
  AuthModule(this._api);

  final ApiClient _api;

  late final AuthRepository repository = AuthRepositoryImpl(
    ApiConfig.useFake ? AuthFakeDatasource() : AuthRemoteDatasource(_api),
  );

  SignOutUsecase get signOut => SignOutUsecase(repository);

  /// Um controller novo por tela (a tela o descarta).
  AuthController controller() => AuthController(SignInUsecase(repository));
}
