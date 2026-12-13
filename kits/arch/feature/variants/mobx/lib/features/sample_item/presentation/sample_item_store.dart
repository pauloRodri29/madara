import 'package:mobx/mobx.dart';

import '../domain/entities/sample_item_entity.dart';
import '../domain/usecases/get_sample_item_list_usecase.dart';

part 'sample_item_store.g.dart';

/// Gere o `.g.dart` com `dart run build_runner build -d`.
class SampleItemStore = SampleItemStoreBase with _$SampleItemStore;

abstract class SampleItemStoreBase with Store {
  SampleItemStoreBase(this._getAll);

  final GetSampleItemListUsecase _getAll;

  @observable
  List<SampleItemEntity> items = const [];

  @observable
  bool loading = false;

  @observable
  String? error;

  @action
  Future<void> load() async {
    loading = true;
    error = null;
    final result = await _getAll();
    loading = false;
    result.fold((failure) => error = failure.message, (value) => items = value);
  }
}
