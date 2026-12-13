import 'package:get/get.dart';

import '../../core/network/api_config.dart';
import 'data/datasources/auth_fake_datasource.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/sign_in_usecase.dart';
import 'presentation/auth_controller.dart';

/// Bindings da feature auth (ligado à rota em `app_pages.dart`).
class AuthModule extends Bindings {
  /// O repositório fica vivo enquanto o app roda: outras features usam
  /// (ex.: sair, na home).
  static void registerRepository() {
    if (Get.isRegistered<AuthRepository>()) return;
    Get.put<AuthRepository>(
      AuthRepositoryImpl(ApiConfig.useFake
          ? AuthFakeDatasource()
          : AuthRemoteDatasource(Get.find())),
      permanent: true,
    );
  }

  @override
  void dependencies() {
    registerRepository();
    Get.lazyPut(() => AuthController(SignInUsecase(Get.find())));
  }
}
