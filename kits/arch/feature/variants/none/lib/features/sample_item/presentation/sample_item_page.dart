import 'package:flutter/material.dart';

import '../sample_item_module.dart';
import 'sample_item_controller.dart';
import 'widgets/sample_item_view.dart';

class SampleItemPage extends StatefulWidget {
  const SampleItemPage({super.key, required this.module});

  /// Caminho da rota (registre no `app_router.dart`).
  static const String path = '/sample-item';

  final SampleItemModule module;

  @override
  State<SampleItemPage> createState() => _SampleItemPageState();
}

class _SampleItemPageState extends State<SampleItemPage> {
  late final SampleItemController _controller = widget.module.controller()
    ..load();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => SampleItemView(
          items: _controller.items,
          loading: _controller.loading,
          error: _controller.error,
          onRefresh: _controller.load,
        ),
      );
}
