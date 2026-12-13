import 'package:mobx/mobx.dart';

import '../../auth/domain/usecases/sign_out_usecase.dart';
import '../domain/entities/home_item_entity.dart';
import '../domain/usecases/get_home_items_usecase.dart';

part 'home_store.g.dart';

/// Gere o `.g.dart` com `dart run build_runner build -d`.
class HomeStore = HomeStoreBase with _$HomeStore;

abstract class HomeStoreBase with Store {
  HomeStoreBase(this._getItems, this._signOut);

  final GetHomeItemsUsecase _getItems;
  final SignOutUsecase _signOut;

  @observable
  List<HomeItemEntity> items = const [];

  @observable
  bool loading = false;

  @observable
  String? error;

  @action
  Future<void> load() async {
    loading = true;
    error = null;
    final result = await _getItems();
    loading = false;
    result.fold((failure) => error = failure.message, (value) => items = value);
  }

  Future<void> signOut() async => _signOut();
}
