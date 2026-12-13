# Kit font

## 1. O que é

A fonte do app e a troca dela em tempo de execução: `AppFont` é a lista de fontes que o usuário pode escolher (a do app e a da plataforma), e `FontStore` guarda a escolha nas preferências.

## 2. Copiar e colar

| De | Para |
|---|---|
| `font/lib/core/font/` | `lib/core/font/` |
| `font/test/core/font/` | `test/core/font/` |

- Requer `preferences` colado antes.
<!-- state:mobx -->
- Gerência de estado: **MobX**. Depois de colar, gere o `font_store.g.dart`: `dart run build_runner build -d`.
<!-- /state -->
<!-- state:getx -->
- Gerência de estado: **GetX** (`GetxController`).
<!-- /state -->
<!-- state:none -->
- Gerência de estado: **nenhuma** (`ChangeNotifier`).
<!-- /state -->
- **O madara não traz os arquivos da fonte.** Coloque os `.ttf` em `assets/fonts/` e declare a família no `pubspec.yaml`, com o mesmo nome do `appFontFamily` (a flag `--font` da geração):

```yaml
flutter:
  fonts:
    - family: Inter              # = appFontFamily
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
        - asset: assets/fonts/Inter-Medium.ttf
          weight: 500
        - asset: assets/fonts/Inter-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Inter-Bold.ttf
          weight: 700
```

Sem isso, o Flutter usa a fonte padrão da plataforma (o app funciona, só sem a fonte).

## 3. Como usar

Ligue a família ao tema (com o kit `theme`):

<!-- state:none -->
```dart
ListenableBuilder(
  listenable: Listenable.merge([themeStore, fontStore]),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light(fontFamily: fontStore.family),
    darkTheme: AppTheme.dark(fontFamily: fontStore.family),
    themeMode: themeStore.themeMode,
  ),
)
```
<!-- /state -->
<!-- state:getx -->
```dart
Obx(() => MaterialApp(
  theme: AppTheme.light(fontFamily: fontStore.family),
  darkTheme: AppTheme.dark(fontFamily: fontStore.family),
  themeMode: themeStore.themeMode,
))
```
<!-- /state -->
<!-- state:mobx -->
```dart
Observer(
  builder: (_) => MaterialApp(
    theme: AppTheme.light(fontFamily: fontStore.family),
    darkTheme: AppTheme.dark(fontFamily: fontStore.family),
    themeMode: themeStore.themeMode,
  ),
)
```
<!-- /state -->

Sem o kit `theme`: `ThemeData(fontFamily: fontStore.family)`.

```dart
await fontStore.change(AppFont.system);    // troca na hora e salva
for (final f in AppFont.values) ListTile(title: Text(f.label), onTap: () => fontStore.change(f));
```

Para oferecer outra fonte: declare a família no `pubspec.yaml` e adicione uma linha ao `AppFont` (ex.: `manrope('Manrope')`).

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Flag na geração | Efeito |
|---|---|---|---|
| `lib/core/font/app_font.dart` | `appFontFamily` | `--font <família>` | a fonte do app (padrão: `Roboto`, a do Material) |
| `lib/core/font/app_font.dart` | os valores do `AppFont` e `fallback` | — | as fontes que o usuário pode escolher e a inicial |

Os pesos usados pelos textos estão no `AppFontWeight` (kit `text`); declare no `pubspec.yaml` os pesos que você usa.

## 5. Por sua conta (estrutura)

- `font_store.dart`: o store na gerência escolhida.
- `app_font.dart` exporta `font_store.dart`.
