import 'package:get/get.dart';

import '../network/api_client.dart';

/// O que o app inteiro usa, registrado na abertura. O resto vem pelo
/// `<feature>_module.dart` (Bindings) de cada rota em `app_pages.dart`.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiClient>(ApiClient(), permanent: true);
  }
}
