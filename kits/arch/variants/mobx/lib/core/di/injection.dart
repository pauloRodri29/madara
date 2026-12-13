import 'package:get_it/get_it.dart';

import '../../features/auth/auth_module.dart';
import '../../features/home/home_module.dart';
import '../network/api_client.dart';

/// Contêiner de dependências (get_it).
final GetIt getIt = GetIt.instance;

/// Registra tudo. Chame uma vez no `main`, antes do `runApp`.
///
/// Feature nova: adicione `PedidosModule.register(getIt);` aqui e a rota no
/// `app_router.dart`.
void setupInjection() {
  getIt.registerLazySingleton<ApiClient>(ApiClient.new);
  AuthModule.register(getIt);
  HomeModule.register(getIt);
}
