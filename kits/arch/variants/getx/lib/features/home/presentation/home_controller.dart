import 'package:get/get.dart';

import '../../auth/domain/usecases/sign_out_usecase.dart';
import '../domain/entities/home_item_entity.dart';
import '../domain/usecases/get_home_items_usecase.dart';

class HomeController extends GetxController {
  HomeController(this._getItems, this._signOut);

  final GetHomeItemsUsecase _getItems;
  final SignOutUsecase _signOut;

  final items = <HomeItemEntity>[].obs;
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
    final result = await _getItems();
    loading.value = false;
    result.fold((failure) => error.value = failure.message, items.assignAll);
  }

  Future<void> signOut() async => _signOut();
}
