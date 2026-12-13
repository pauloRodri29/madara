import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../core/di/injection.dart';
import 'sample_item_store.dart';
import 'widgets/sample_item_view.dart';

class SampleItemPage extends StatefulWidget {
  const SampleItemPage({super.key});

  /// Caminho da rota (registre no `app_router.dart`).
  static const String path = '/sample-item';

  @override
  State<SampleItemPage> createState() => _SampleItemPageState();
}

class _SampleItemPageState extends State<SampleItemPage> {
  final SampleItemStore _store = getIt<SampleItemStore>()..load();

  @override
  Widget build(BuildContext context) => Observer(
        builder: (context) => SampleItemView(
          items: _store.items,
          loading: _store.loading,
          error: _store.error,
          onRefresh: _store.load,
        ),
      );
}
