import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_page.dart';
import '../../features/home/presentation/home_page.dart';
import 'app_routes.dart';

GoRouter buildRouter() => GoRouter(
      initialLocation: AppRoutes.initial,
      routes: [
        GoRoute(
          path: AppRoutes.auth,
          builder: (context, state) => const AuthPage(),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomePage(),
        ),
      ],
    );
