import 'package:flutter/material.dart';

import '../../domain/entities/home_item_entity.dart';

/// Tela inicial sem gerência de estado: recebe o estado e avisa as ações.
class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.items,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.onSignOut,
  });

  final List<HomeItemEntity> items;
  final bool loading;
  final String? error;
  final Future<void> Function() onRefresh;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Início'),
        actions: [
          IconButton(
            key: const Key('home.signOut'),
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: onSignOut,
          ),
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (items.isEmpty && loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty && error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, key: const Key('home.error')),
            TextButton(
                onPressed: onRefresh, child: const Text('Tentar de novo')),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            title: Text(item.title),
            subtitle: item.subtitle == null ? null : Text(item.subtitle!),
          );
        },
      ),
    );
  }
}
