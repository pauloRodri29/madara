import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/di/injection.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
        title: 'App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.dark,
        ),
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.initial,
        getPages: AppPages.pages,
      );
}
