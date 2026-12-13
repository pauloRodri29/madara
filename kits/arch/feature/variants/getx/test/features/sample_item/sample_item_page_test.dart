// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../../../lib/features/sample_item/presentation/sample_item_page.dart';
import '../../../lib/features/sample_item/sample_item_module.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('a tela carrega e mostra os dados', (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      initialRoute: SampleItemPage.path,
      getPages: [
        GetPage(
          name: SampleItemPage.path,
          page: () => const SampleItemPage(),
          binding: SampleItemModule(),
        ),
      ],
    ));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsWidgets);
  });
}
