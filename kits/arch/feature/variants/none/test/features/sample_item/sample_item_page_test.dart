// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/network/api_client.dart';
import '../../../lib/features/sample_item/presentation/sample_item_page.dart';
import '../../../lib/features/sample_item/sample_item_module.dart';

void main() {
  testWidgets('a tela carrega e mostra os dados', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SampleItemPage(module: SampleItemModule(ApiClient())),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsWidgets);
  });
}
