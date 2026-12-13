import 'package:get/get.dart';

import '../../core/network/api_config.dart';
import '../auth/auth_module.dart';
import '../auth/domain/usecases/sign_out_usecase.dart';
import 'data/datasources/home_fake_datasource.dart';
import 'data/datasources/home_remote_datasource.dart';
import 'data/repositories/home_repository_impl.dart';
import 'domain/repositories/home_repository.dart';
import 'domain/usecases/get_home_items_usecase.dart';
import 'presentation/home_controller.dart';

/// Bindings da feature home (ligado à rota em `app_pages.dart`).
class HomeModule extends Bindings {
  @override
  void dependencies() {
    AuthModule.registerRepository();
    Get.lazyPut<HomeRepository>(
      () => HomeRepositoryImpl(ApiConfig.useFake
          ? HomeFakeDatasource()
          : HomeRemoteDatasource(Get.find())),
      fenix: true,
    );
    Get.lazyPut(() => HomeController(
          GetHomeItemsUsecase(Get.find()),
          SignOutUsecase(Get.find()),
        ));
  }
}
