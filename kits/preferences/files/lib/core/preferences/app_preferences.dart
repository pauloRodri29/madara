import 'pref_key.dart';
import 'preferences_storage.dart';

export 'app_pref_keys.dart';
export 'pref_key.dart';
export 'preferences_storage.dart';

/// Preferências do app (tema, fonte, idioma…) com chaves tipadas.
///
/// ```dart
/// final prefs = await AppPreferences.open();      // antes do runApp
/// final mode = prefs.get(AppPrefKeys.themeMode);  // String
/// await prefs.set(AppPrefKeys.themeMode, 'dark');
/// ```
///
/// A leitura é síncrona (a box fica em memória depois de aberta); a escrita
/// é assíncrona.
class AppPreferences {
  AppPreferences(this.storage);

  /// Preferências em memória, para testes.
  factory AppPreferences.memory([Map<String, Object>? initial]) =>
      AppPreferences(MemoryPreferencesStorage(initial));

  /// Abre a box do Hive. Chame uma vez, antes do `runApp`.
  static Future<AppPreferences> open() async =>
      AppPreferences(await HivePreferencesStorage.open());

  final PreferencesStorage storage;

  /// Valor de [key], ou o padrão se não houver nada salvo (ou se o salvo
  /// tiver outro tipo).
  T get<T extends Object>(PrefKey<T> key) {
    final value = storage.read(key.name);
    if (value is T) return value;
    if (value is List && <String>[] is T) {
      return value.whereType<String>().toList() as T;
    }
    return key.defaultValue;
  }

  /// Se há um valor salvo para [key].
  bool has(PrefKey<Object> key) => storage.read(key.name) != null;

  Future<void> set<T extends Object>(PrefKey<T> key, T value) =>
      storage.write(key.name, value);

  /// Apaga o valor salvo; [get] volta ao padrão.
  Future<void> remove(PrefKey<Object> key) => storage.delete(key.name);

  /// Apaga tudo (ex.: sair da conta).
  Future<void> clear() => storage.clear();
}
