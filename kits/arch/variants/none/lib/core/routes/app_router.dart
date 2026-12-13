import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../di/injection.dart';
import 'app_routes.dart';

GoRouter buildRouter(AppDependencies deps) => GoRouter(
      initialLocation: AppRoutes.initial,
      routes: [
        GoRoute(
          path: AppRoutes.auth,
          builder: (context, state) => AuthPage(module: deps.auth),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => HomePage(module: deps.home),
        ),
      ],
    );
