import '../../features/auth/auth_module.dart';
import '../../features/home/home_module.dart';
import '../network/api_client.dart';

/// As dependências do app, montadas à mão (sem pacote de injeção). Cada
/// feature tem um `<feature>_module.dart` que monta as próprias peças.
///
/// Feature nova: adicione `late final pedidos = PedidosModule(api);` aqui e
/// a rota no `app_router.dart`.
class AppDependencies {
  AppDependencies({ApiClient? api}) : api = api ?? ApiClient();

  final ApiClient api;

  late final AuthModule auth = AuthModule(api);
  late final HomeModule home = HomeModule(api, auth);
}
