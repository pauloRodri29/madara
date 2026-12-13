import '../models/sample_item_model.dart';

/// Fonte dos dados da feature. Lança `AppException` quando falha.
abstract interface class SampleItemDatasource {
  Future<List<SampleItemModel>> getAll();
}
