import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/routes/app_routes.dart';
import 'auth_store.dart';
import 'widgets/auth_form.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final AuthStore _store = getIt();

  Future<void> _signIn(String email, String password) async {
    final ok = await _store.signIn(email, password);
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) => Observer(
        builder: (context) => AuthForm(
          loading: _store.loading,
          error: _store.error,
          onSubmit: _signIn,
        ),
      );
}
