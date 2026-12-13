import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../home_module.dart';
import 'home_controller.dart';
import 'widgets/home_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.module});

  final HomeModule module;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeController _controller = widget.module.controller()..load();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    await _controller.signOut();
    if (mounted) context.go(AppRoutes.auth);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => HomeView(
          items: _controller.items,
          loading: _controller.loading,
          error: _controller.error,
          onRefresh: _controller.load,
          onSignOut: _signOut,
        ),
      );
}
