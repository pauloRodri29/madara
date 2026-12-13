import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import '../auth/auth_module.dart';
import 'data/datasources/home_fake_datasource.dart';
import 'data/datasources/home_remote_datasource.dart';
import 'data/repositories/home_repository_impl.dart';
import 'domain/repositories/home_repository.dart';
import 'domain/usecases/get_home_items_usecase.dart';
import 'presentation/home_controller.dart';

/// Monta as peças da feature home.
class HomeModule {
  HomeModule(this._api, this._auth);

  final ApiClient _api;
  final AuthModule _auth;

  late final HomeRepository repository = HomeRepositoryImpl(
    ApiConfig.useFake ? HomeFakeDatasource() : HomeRemoteDatasource(_api),
  );

  /// Um controller novo por tela (a tela o descarta).
  HomeController controller() =>
      HomeController(GetHomeItemsUsecase(repository), _auth.signOut);
}
