import 'package:flutter/foundation.dart';

import '../preferences/app_preferences.dart';
import 'app_font.dart';

/// Fonte escolhida, salva nas preferências. Gerência de estado: nenhuma
/// (`ChangeNotifier`); escute com `ListenableBuilder`.
class FontStore extends ChangeNotifier {
  FontStore(this._prefs)
      : _font = AppFont.fromName(_prefs.get(AppPrefKeys.font));

  final AppPreferences _prefs;
  AppFont _font;

  AppFont get font => _font;

  /// Para o `ThemeData(fontFamily: ...)` / `AppTheme.light(fontFamily: ...)`.
  String? get family => _font.family;

  Future<void> change(AppFont font) async {
    if (font == _font) return;
    _font = font;
    notifyListeners();
    await _prefs.set(AppPrefKeys.font, font.name);
  }
}
