import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/routes/app_routes.dart';
import 'home_store.dart';
import 'widgets/home_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeStore _store = getIt<HomeStore>()..load();

  Future<void> _signOut() async {
    await _store.signOut();
    if (mounted) context.go(AppRoutes.auth);
  }

  @override
  Widget build(BuildContext context) => Observer(
        builder: (context) => HomeView(
          items: _store.items,
          loading: _store.loading,
          error: _store.error,
          onRefresh: _store.load,
          onSignOut: _signOut,
        ),
      );
}
