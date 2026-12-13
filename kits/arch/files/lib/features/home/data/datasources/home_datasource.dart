import '../models/home_item_model.dart';

/// Fonte dos itens da home. Lança `AppException` quando falha.
abstract interface class HomeDatasource {
  Future<List<HomeItemModel>> getItems();
}
