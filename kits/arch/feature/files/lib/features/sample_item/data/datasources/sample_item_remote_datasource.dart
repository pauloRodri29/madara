import '../../../../core/network/api_client.dart';
import '../models/sample_item_model.dart';
import 'sample_item_datasource.dart';

/// Dados pela API. Ajuste o caminho e o formato ao seu backend.
class SampleItemRemoteDatasource implements SampleItemDatasource {
  SampleItemRemoteDatasource(this._api);

  final ApiClient _api;

  @override
  Future<List<SampleItemModel>> getAll() async {
    final json = await _api.get('/sample-item') as List<Object?>;
    return [
      for (final item in json)
        SampleItemModel.fromJson(item as Map<String, Object?>),
    ];
  }
}
