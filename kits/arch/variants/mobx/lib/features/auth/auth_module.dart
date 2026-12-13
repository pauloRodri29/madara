import 'package:get_it/get_it.dart';

import '../../core/network/api_config.dart';
import 'data/datasources/auth_datasource.dart';
import 'data/datasources/auth_fake_datasource.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/sign_in_usecase.dart';
import 'domain/usecases/sign_out_usecase.dart';
import 'presentation/auth_store.dart';

/// Registra as peças da feature auth no get_it.
abstract final class AuthModule {
  static void register(GetIt getIt) {
    getIt
      ..registerLazySingleton<AuthDatasource>(() => ApiConfig.useFake
          ? AuthFakeDatasource()
          : AuthRemoteDatasource(getIt()))
      ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt()))
      ..registerFactory(() => SignInUsecase(getIt()))
      ..registerFactory(() => SignOutUsecase(getIt()))
      // Um store novo por tela.
      ..registerFactory(() => AuthStore(getIt()));
  }
}
