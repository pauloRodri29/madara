import 'package:flutter/foundation.dart';

import '../domain/entities/sample_item_entity.dart';
import '../domain/usecases/get_sample_item_list_usecase.dart';

class SampleItemController extends ChangeNotifier {
  SampleItemController(this._getAll);

  final GetSampleItemListUsecase _getAll;

  List<SampleItemEntity> _items = const [];
  bool _loading = false;
  String? _error;

  List<SampleItemEntity> get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    final result = await _getAll();
    _loading = false;
    result.fold(
        (failure) => _error = failure.message, (items) => _items = items);
    notifyListeners();
  }
}
