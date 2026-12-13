import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'sample_item_controller.dart';
import 'widgets/sample_item_view.dart';

class SampleItemPage extends GetView<SampleItemController> {
  const SampleItemPage({super.key});

  /// Caminho da rota (registre no `app_pages.dart`).
  static const String path = '/sample-item';

  @override
  Widget build(BuildContext context) => Obx(() => SampleItemView(
        items: controller.items.toList(),
        loading: controller.loading.value,
        error: controller.error.value,
        onRefresh: controller.load,
      ));
}
