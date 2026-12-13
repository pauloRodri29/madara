import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import 'auth_controller.dart';
import 'widgets/auth_form.dart';

class AuthPage extends GetView<AuthController> {
  const AuthPage({super.key});

  Future<void> _signIn(String email, String password) async {
    if (await controller.signIn(email, password)) {
      await Get.offAllNamed<void>(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) => Obx(() => AuthForm(
        loading: controller.loading.value,
        error: controller.error.value,
        onSubmit: _signIn,
      ));
}
