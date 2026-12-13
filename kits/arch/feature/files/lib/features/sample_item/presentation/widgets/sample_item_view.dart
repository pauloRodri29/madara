import 'package:flutter/material.dart';

import '../../domain/entities/sample_item_entity.dart';

/// Tela da feature sem gerência de estado: recebe o estado e avisa as ações.
class SampleItemView extends StatelessWidget {
  const SampleItemView({
    super.key,
    required this.items,
    required this.loading,
    required this.error,
    required this.onRefresh,
  });

  final List<SampleItemEntity> items;
  final bool loading;
  final String? error;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sample item')),
      body: _body(),
    );
  }

  Widget _body() {
    if (items.isEmpty && loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty && error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!),
            TextButton(
                onPressed: onRefresh, child: const Text('Tentar de novo')),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) =>
            ListTile(title: Text(items[index].title)),
      ),
    );
  }
}
