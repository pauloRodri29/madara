import 'package:mobx/mobx.dart';

import '../domain/entities/user_entity.dart';
import '../domain/usecases/sign_in_usecase.dart';

part 'auth_store.g.dart';

/// Gere o `.g.dart` com `dart run build_runner build -d`.
class AuthStore = AuthStoreBase with _$AuthStore;

abstract class AuthStoreBase with Store {
  AuthStoreBase(this._signIn);

  final SignInUsecase _signIn;

  @observable
  bool loading = false;

  @observable
  String? error;

  @observable
  UserEntity? user;

  /// `true` se entrou.
  @action
  Future<bool> signIn(String email, String password) async {
    loading = true;
    error = null;
    final result = await _signIn(email: email, password: password);
    loading = false;
    result.fold((failure) => error = failure.message, (value) => user = value);
    return result.isRight();
  }
}
