import 'package:get/get.dart';

import '../../core/network/api_config.dart';
import 'data/datasources/sample_item_fake_datasource.dart';
import 'data/datasources/sample_item_remote_datasource.dart';
import 'data/repositories/sample_item_repository_impl.dart';
import 'domain/repositories/sample_item_repository.dart';
import 'domain/usecases/get_sample_item_list_usecase.dart';
import 'presentation/sample_item_controller.dart';

/// Bindings da feature. Ligue à rota em `core/routes/app_pages.dart`.
class SampleItemModule extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SampleItemRepository>(
      () => SampleItemRepositoryImpl(ApiConfig.useFake
          ? SampleItemFakeDatasource()
          : SampleItemRemoteDatasource(Get.find())),
      fenix: true,
    );
    Get.lazyPut(
        () => SampleItemController(GetSampleItemListUsecase(Get.find())));
  }
}
