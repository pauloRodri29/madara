# Kit i18n

## 1. O que é

As traduções do app com `easy_localization`: um JSON por idioma, o catálogo `AppLanguage` (código, nome e bandeira), os acessores tipados `AppTranslations` e o `LanguageStore`, que guarda o idioma escolhido nas preferências.

## 2. Copiar e colar

| De | Para |
|---|---|
| `i18n/lib/core/localization/` | `lib/core/localization/` |
| `i18n/assets/translations/` | `assets/translations/` |
| `i18n/test/core/localization/` | `test/core/localization/` |

- Requer `preferences` colado antes.
<!-- state:mobx -->
- Gerência de estado: **MobX**. Depois de colar, gere o `language_store.g.dart`: `dart run build_runner build -d`.
<!-- /state -->
<!-- state:getx -->
- Gerência de estado: **GetX** (`GetxController`).
<!-- /state -->
<!-- state:none -->
- Gerência de estado: **nenhuma** (`ChangeNotifier`).
<!-- /state -->
- Pacote: `easy_localization`.
- Declare os JSONs no `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/translations/
```

- No `main`, envolva o app no `EasyLocalization` com o idioma salvo:

```dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'core/localization/app_language.dart';
import 'core/preferences/app_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await AppPreferences.open();
  final languageStore = LanguageStore(prefs);

  runApp(EasyLocalization(
    supportedLocales: AppLanguage.locales,
    path: AppLanguage.translationsPath,
    fallbackLocale: AppLanguage.fallback.locale,
    startLocale: languageStore.locale,
    saveLocale: false,          // quem salva é o LanguageStore (Hive)
    child: MyApp(languageStore: languageStore),
  ));
}

// No MaterialApp:
MaterialApp(
  localizationsDelegates: context.localizationDelegates,
  supportedLocales: context.supportedLocales,
  locale: context.locale,
)
```

## 3. Como usar

```dart
Text(AppTranslations.commonConfirm)

// Trocar o idioma: o store salva, o EasyLocalization troca o texto
Future<void> changeLanguage(BuildContext context, AppLanguage l) async {
  await languageStore.change(l);
  if (context.mounted) await context.setLocale(l.locale);
}

for (final l in AppLanguage.values)
  ListTile(leading: Text(l.flag), title: Text(l.label), onTap: () => changeLanguage(context, l));
```

Os textos dos componentes (kit `modal`) não dependem do i18n. Para traduzi-los, preencha o `AppComponentLabels` depois de trocar o idioma (ex.: `AppComponentLabels.confirm = AppTranslations.commonConfirm`).

### Chaves novas

1. Adicione a chave em **todos** os JSONs de `assets/translations/` (o teste do kit falha se um idioma ficar diferente).
2. Rode `madara i18n sync` na raiz do projeto: ele gera `madara_kit/i18n/lib/core/localization/app_translations.dart` com um acessor por chave e avisa das chaves faltando.
3. Substitua o `app_translations.dart` do projeto pelo gerado.

| No JSON | Acessor gerado |
|---|---|
| `"home": {"title": "Início"}` | `AppTranslations.homeTitle` |
| `"hello": "Olá, {name}"` | `AppTranslations.hello(name: 'Ana')` |
| `"items": {"one": "{count} item", "other": "{count} itens"}` | `AppTranslations.items(3)` |

### Idioma novo

```
madara i18n add-lang es-ES
```

Gera `madara_kit/i18n/assets/translations/es-ES.json` com as chaves do idioma padrão (valores `TODO:`) e imprime a linha para colar no `AppLanguage`. Traduza, copie o JSON para `assets/translations/` e cole a linha.

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Flag na geração | Efeito |
|---|---|---|---|
| `lib/core/localization/app_language.dart` | as linhas do enum | `--langs pt-BR,en-US` | os idiomas do app; o primeiro é o `fallback` (padrão e reserva) |
| `assets/translations/<tag>.json` | os textos | — | as traduções |

## 5. Por sua conta (estrutura)

- `app_translations.dart`: gerado. Não edite à mão; mude os JSONs e rode `madara i18n sync`.
- `language_store.dart`: o store na gerência escolhida.
- `app_language.dart` exporta `app_translations.dart` e `language_store.dart`.
