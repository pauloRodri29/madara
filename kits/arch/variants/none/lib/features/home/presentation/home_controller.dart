import 'package:flutter/foundation.dart';

import '../../auth/domain/usecases/sign_out_usecase.dart';
import '../domain/entities/home_item_entity.dart';
import '../domain/usecases/get_home_items_usecase.dart';

class HomeController extends ChangeNotifier {
  HomeController(this._getItems, this._signOut);

  final GetHomeItemsUsecase _getItems;
  final SignOutUsecase _signOut;

  List<HomeItemEntity> _items = const [];
  bool _loading = false;
  String? _error;

  List<HomeItemEntity> get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    final result = await _getItems();
    _loading = false;
    result.fold(
        (failure) => _error = failure.message, (items) => _items = items);
    notifyListeners();
  }

  Future<void> signOut() async => _signOut();
}
