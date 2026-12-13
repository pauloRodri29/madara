# Kit theme

## 1. O que é

O tema do app: `AppTheme` monta o `ThemeData` claro e escuro a partir das cores do kit `colors`, `AppThemeMode` é a escolha do usuário (claro, escuro ou sistema) e `ThemeStore` guarda essa escolha nas preferências.

## 2. Copiar e colar

| De | Para |
|---|---|
| `theme/lib/core/theme/` | `lib/core/theme/` (junto com os arquivos do `colors`) |
| `theme/test/core/theme/` | `test/core/theme/` |

- Requer `colors` e `preferences` colados antes.
<!-- state:mobx -->
- Gerência de estado: **MobX**. Depois de colar, gere o `theme_store.g.dart`: `dart run build_runner build -d`.
<!-- /state -->
<!-- state:getx -->
- Gerência de estado: **GetX** (`GetxController`).
<!-- /state -->
<!-- state:none -->
- Gerência de estado: **nenhuma** (`ChangeNotifier`).
<!-- /state -->
- Ligue o store ao `MaterialApp`:

<!-- state:none -->
```dart
import 'core/preferences/app_preferences.dart';
import 'core/theme/app_theme.dart';

final themeStore = ThemeStore(prefs);   // prefs: AppPreferences.open() no main

ListenableBuilder(
  listenable: themeStore,
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: themeStore.themeMode,
    home: const HomePage(),
  ),
)
```
<!-- /state -->
<!-- state:getx -->
```dart
import 'package:get/get.dart';

import 'core/preferences/app_preferences.dart';
import 'core/theme/app_theme.dart';

final themeStore = Get.put(ThemeStore(prefs));   // prefs: AppPreferences.open() no main

Obx(() => MaterialApp(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: themeStore.themeMode,
  home: const HomePage(),
))
```
<!-- /state -->
<!-- state:mobx -->
```dart
import 'package:flutter_mobx/flutter_mobx.dart';

import 'core/preferences/app_preferences.dart';
import 'core/theme/app_theme.dart';

final themeStore = ThemeStore(prefs);   // prefs: AppPreferences.open() no main

Observer(
  builder: (_) => MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: themeStore.themeMode,
    home: const HomePage(),
  ),
)
```
<!-- /state -->

Com o kit `font`, passe a família: `AppTheme.light(fontFamily: fontStore.family)`.

## 3. Como usar

```dart
await themeStore.change(AppThemeMode.dark);    // troca na hora e salva
themeStore.mode;                               // AppThemeMode.dark

// Escolha numa lista
for (final m in AppThemeMode.values)
  RadioListTile(value: m, groupValue: themeStore.mode, onChanged: (v) => themeStore.change(v!), title: Text(m.name));

// Está escuro agora? (considera o sistema)
themeStore.mode.isDark(MediaQuery.platformBrightnessOf(context));
```

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/theme/app_theme.dart` | o `ColorScheme` e os campos do `ThemeData` em `build` | aparência dos widgets do Material (cores, divisórias, fundo) |
| `lib/core/theme/app_theme_mode.dart` | `fallback` | o tema de quem ainda não escolheu (padrão: sistema) |
| `lib/core/preferences/app_pref_keys.dart` | `themeMode` | nome e padrão da preferência |

As cores em si ficam no kit `colors` (`AppColors`, `ThemeCustom`). Para um tema com cores próprias, passe `custom:` (ex.: `AppTheme.light(custom: ThemeCustom.light.copyWith(primary: ...))`).

## 5. Por sua conta (estrutura)

- `theme_store.dart`: o store na gerência escolhida.
- `app_theme.dart` exporta `app_theme_mode.dart` e `theme_store.dart`: um import só basta.
