# Kit text

## 1. O que é

O `AppText`: texto do app por papel (título, subtítulo, corpo, rótulo, legenda), com tamanho, peso e cor do tema já resolvidos e `*negrito*` inline. Vem com a escala `AppFontSize` e os pesos `AppFontWeight`.

## 2. Copiar e colar

| De | Para |
|---|---|
| `text/lib/core/text/` | `lib/core/text/` |
| `text/test/core/text/` | `test/core/text/` |

- Requer o kit `colors` colado antes (as cores vêm do `ThemeCustom`).
- A família da fonte é a do `ThemeData` (`fontFamily`). O kit `font` vai gerenciar isso.

## 3. Como usar

```dart
import 'core/text/text.dart';

AppText.title('Pedidos')                         // 38, negrito, até 2 linhas
AppText.subtitle('Escolha um para continuar')    // 14.5, cor apagada, até 5 linhas
AppText.body('Total de *3 itens* no carrinho')   // 16; *...* em negrito
AppText.label('Nome')                            // 14.5, semi-negrito
AppText.caption('Atualizado agora')              // 12, cor apagada

// Ajustes pontuais vencem o papel
AppText.body('Aviso', color: ThemeCustom.of(context).danger, maxLines: 1)

// Texto que pode conter * (ex.: vindo do usuário)
AppText.body(comentario, boldMarkup: false)

// O estilo resolvido, para usar fora do AppText (ex.: TextField)
final style = const AppText.label('').resolveStyle(context);
```

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/text/app_font_size.dart` | a escala (`xs` a `display`) | muda todo texto que usa aquele tamanho |
| `lib/core/text/app_text.dart` | o `switch` em `resolveStyle` | tamanho, peso e cor de cada papel |
| `lib/core/text/app_font_weight.dart` | pesos | só se a sua fonte não tiver algum peso |

## 5. Por sua conta (estrutura)

- `AppText.boldSpans`: o parser do `*negrito*`.
- Os construtores por papel e as linhas padrão (`_defaultMaxLines`).
- `text.dart`: o barrel.
