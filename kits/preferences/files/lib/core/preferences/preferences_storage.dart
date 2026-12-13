import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Onde as preferências ficam. O app usa [HivePreferencesStorage]; os testes,
/// [MemoryPreferencesStorage].
abstract interface class PreferencesStorage {
  Object? read(String key);
  Future<void> write(String key, Object value);
  Future<void> delete(String key);
  Future<void> clear();
}

/// Uma box do Hive. Abra com [open] antes do `runApp`.
class HivePreferencesStorage implements PreferencesStorage {
  HivePreferencesStorage(this.box);

  /// Nome da box (arquivo `<nome>.hive` no disco, IndexedDB na web).
  static const boxName = 'preferences';

  final Box<Object> box;

  /// Inicializa o Hive (uma vez por app) e abre a box.
  static Future<HivePreferencesStorage> open() async {
    await Hive.initFlutter();
    return HivePreferencesStorage(await Hive.openBox<Object>(boxName));
  }

  @override
  Object? read(String key) => box.get(key);

  @override
  Future<void> write(String key, Object value) => box.put(key, value);

  @override
  Future<void> delete(String key) => box.delete(key);

  @override
  Future<void> clear() => box.clear();
}

/// Em memória, para testes e para rodar sem disco.
class MemoryPreferencesStorage implements PreferencesStorage {
  MemoryPreferencesStorage([Map<String, Object>? initial])
      : values = {...?initial};

  final Map<String, Object> values;

  @override
  Object? read(String key) => values[key];

  @override
  Future<void> write(String key, Object value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<void> clear() async => values.clear();
}
