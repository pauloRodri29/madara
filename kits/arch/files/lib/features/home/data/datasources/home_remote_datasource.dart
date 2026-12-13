import '../../../../core/network/api_client.dart';
import '../models/home_item_model.dart';
import 'home_datasource.dart';

/// Itens pela API. Espera `GET /items` → `[{"id", "title", "subtitle"}]`.
class HomeRemoteDatasource implements HomeDatasource {
  HomeRemoteDatasource(this._api);

  final ApiClient _api;

  @override
  Future<List<HomeItemModel>> getItems() async {
    final json = await _api.get('/items') as List<Object?>;
    return [
      for (final item in json)
        HomeItemModel.fromJson(item as Map<String, Object?>),
    ];
  }
}
