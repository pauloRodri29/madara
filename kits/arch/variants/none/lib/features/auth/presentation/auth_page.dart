import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../auth_module.dart';
import 'auth_controller.dart';
import 'widgets/auth_form.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.module});

  final AuthModule module;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late final AuthController _controller = widget.module.controller();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _signIn(String email, String password) async {
    final ok = await _controller.signIn(email, password);
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => AuthForm(
          loading: _controller.loading,
          error: _controller.error,
          onSubmit: _signIn,
        ),
      );
}
