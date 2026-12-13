import 'package:get/get.dart';

import '../domain/entities/sample_item_entity.dart';
import '../domain/usecases/get_sample_item_list_usecase.dart';

class SampleItemController extends GetxController {
  SampleItemController(this._getAll);

  final GetSampleItemListUsecase _getAll;

  final items = <SampleItemEntity>[].obs;
  final loading = false.obs;
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    final result = await _getAll();
    loading.value = false;
    result.fold((failure) => error.value = failure.message, items.assignAll);
  }
}
