import '../models/sample_item_model.dart';
import 'sample_item_datasource.dart';

/// Dados em memória, para rodar sem backend (sem `API_URL`).
class SampleItemFakeDatasource implements SampleItemDatasource {
  SampleItemFakeDatasource({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  @override
  Future<List<SampleItemModel>> getAll() async {
    await Future<void>.delayed(delay);
    return const [
      SampleItemModel(id: '1', title: 'Sample item 1'),
      SampleItemModel(id: '2', title: 'Sample item 2'),
    ];
  }
}
