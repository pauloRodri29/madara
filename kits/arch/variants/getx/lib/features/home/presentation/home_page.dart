import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import 'home_controller.dart';
import 'widgets/home_view.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  Future<void> _signOut() async {
    await controller.signOut();
    await Get.offAllNamed<void>(AppRoutes.auth);
  }

  @override
  Widget build(BuildContext context) => Obx(() => HomeView(
        items: controller.items.toList(),
        loading: controller.loading.value,
        error: controller.error.value,
        onRefresh: controller.load,
        onSignOut: _signOut,
      ));
}
