import 'package:get/get.dart';

import '../../features/auth/auth_module.dart';
import '../../features/auth/presentation/auth_page.dart';
import '../../features/home/home_module.dart';
import '../../features/home/presentation/home_page.dart';
import 'app_routes.dart';

/// Rotas do GetX: tela + Bindings (o `<feature>_module.dart`).
abstract final class AppPages {
  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.auth,
      page: () => const AuthPage(),
      binding: AuthModule(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      binding: HomeModule(),
    ),
  ];
}
