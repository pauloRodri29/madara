import 'package:get/get.dart';

import '../domain/entities/user_entity.dart';
import '../domain/usecases/sign_in_usecase.dart';

class AuthController extends GetxController {
  AuthController(this._signIn);

  final SignInUsecase _signIn;

  final loading = false.obs;
  final error = RxnString();
  final user = Rxn<UserEntity>();

  /// `true` se entrou.
  Future<bool> signIn(String email, String password) async {
    loading.value = true;
    error.value = null;
    final result = await _signIn(email: email, password: password);
    loading.value = false;
    result.fold((failure) => error.value = failure.message,
        (value) => user.value = value);
    return result.isRight();
  }
}
