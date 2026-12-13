import 'package:get/get.dart';

import '../preferences/app_preferences.dart';
import 'app_font.dart';

/// Fonte escolhida, salva nas preferências. Gerência de estado: GetX; escute
/// com `Obx`.
class FontStore extends GetxController {
  FontStore(this._prefs)
      : _font = AppFont.fromName(_prefs.get(AppPrefKeys.font)).obs;

  final AppPreferences _prefs;
  final Rx<AppFont> _font;

  AppFont get font => _font.value;

  /// Para o `ThemeData(fontFamily: ...)` / `AppTheme.light(fontFamily: ...)`.
  String? get family => font.family;

  Future<void> change(AppFont font) async {
    if (font == _font.value) return;
    _font.value = font;
    await _prefs.set(AppPrefKeys.font, font.name);
  }
}
