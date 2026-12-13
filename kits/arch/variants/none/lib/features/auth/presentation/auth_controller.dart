import 'package:flutter/foundation.dart';

import '../domain/entities/user_entity.dart';
import '../domain/usecases/sign_in_usecase.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._signIn);

  final SignInUsecase _signIn;

  bool _loading = false;
  String? _error;
  UserEntity? _user;

  bool get loading => _loading;
  String? get error => _error;
  UserEntity? get user => _user;

  /// `true` se entrou.
  Future<bool> signIn(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    final result = await _signIn(email: email, password: password);
    _loading = false;
    result.fold((failure) => _error = failure.message, (user) => _user = user);
    notifyListeners();
    return result.isRight();
  }
}
