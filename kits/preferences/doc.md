# Kit preferences

## 1. O que é

As preferências do app (tema, fonte, idioma e as suas) guardadas no Hive, com chaves tipadas: `AppPreferences` lê e grava, `PrefKey<T>` define nome, tipo e valor padrão, e `AppPrefKeys` é o registro central das chaves.

## 2. Copiar e colar

| De | Para |
|---|---|
| `preferences/lib/core/preferences/` | `lib/core/preferences/` |
| `preferences/test/core/preferences/` | `test/core/preferences/` |

- Nenhum outro kit precisa estar colado antes.
- Pacotes: `hive_ce` e `hive_ce_flutter` (o fork mantido do Hive, com a mesma API). O madara já tentou instalar; se ficou pendente, veja `madara_kit/README.md`.
- Abra as preferências **antes** do `runApp`:

```dart
import 'package:flutter/material.dart';

import 'core/preferences/app_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await AppPreferences.open();
  runApp(MyApp(prefs: prefs));
}
```

## 3. Como usar

```dart
final mode = prefs.get(AppPrefKeys.themeMode);   // String, padrão 'system'
await prefs.set(AppPrefKeys.themeMode, 'dark');
await prefs.remove(AppPrefKeys.themeMode);       // volta ao padrão
await prefs.clear();                             // tudo (ex.: sair da conta)
```

Uma chave nova vai no `AppPrefKeys`, nunca como string solta:

```dart
static const onboardingDone = PrefKey<bool>('onboarding_done', false);
```

Tipos aceitos sem adaptador: `String`, `int`, `double`, `bool` e `List<String>`. Para um enum, guarde o `name`. Valor salvo com outro tipo cai no padrão da chave.

Nos testes, use `AppPreferences.memory()` (sem Hive, sem disco).

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/preferences/app_pref_keys.dart` | as chaves e os padrões | o que o app guarda e o valor inicial de cada coisa |
| `lib/core/preferences/preferences_storage.dart` | `HivePreferencesStorage.boxName` | nome da box (arquivo `.hive`). Mudar perde o que já foi salvo |

## 5. Por sua conta (estrutura)

- `AppPreferences`: a leitura tipada (`get`) e a conversão de listas.
- `PreferencesStorage`: a interface; troque a implementação se um dia sair do Hive.
- Nunca reaproveite o nome de uma chave antiga para outro conteúdo: o valor velho continua no disco dos usuários.
