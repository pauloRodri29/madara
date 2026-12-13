import 'package:mobx/mobx.dart';

import '../preferences/app_preferences.dart';
import 'app_font.dart';

part 'font_store.g.dart';

/// Fonte escolhida, salva nas preferências. Gerência de estado: MobX; escute
/// com `Observer`. Gere o `.g.dart` com `dart run build_runner build -d`.
class FontStore = FontStoreBase with _$FontStore;

abstract class FontStoreBase with Store {
  FontStoreBase(this._prefs)
      : font = AppFont.fromName(_prefs.get(AppPrefKeys.font));

  final AppPreferences _prefs;

  @observable
  AppFont font;

  /// Para o `ThemeData(fontFamily: ...)` / `AppTheme.light(fontFamily: ...)`.
  @computed
  String? get family => font.family;

  @action
  Future<void> change(AppFont font) async {
    if (font == this.font) return;
    this.font = font;
    await _prefs.set(AppPrefKeys.font, font.name);
  }
}
