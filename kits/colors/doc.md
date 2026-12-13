# Kit colors

## 1. O que é

A fonte única de cores e raios do app. Inclui a paleta (`AppColors`), as cores do tema por papel em claro e escuro (`ThemeCustom`), os tons usados pelos componentes (`AppTone`) e os raios de borda (`AppRadius`).

## 2. Copiar e colar

| De | Para |
|---|---|
| `colors/lib/core/theme/` | `lib/core/theme/` |
| `colors/test/core/theme/` | `test/core/theme/` |

- Nenhum outro kit precisa estar colado antes.
- Registre os temas no `MaterialApp`. Esse passo é opcional (sem ele, `ThemeCustom.of` cai no claro ou no escuro pelo brilho do tema), mas é o que permite trocar cores por tema:

```dart
import 'core/theme/colors.dart';

MaterialApp(
  theme: ThemeData(extensions: const [ThemeCustom.light]),
  darkTheme: ThemeData(brightness: Brightness.dark, extensions: const [ThemeCustom.dark]),
)
```

## 3. Como usar

```dart
final theme = ThemeCustom.of(context);

Container(
  color: theme.surface,
  decoration: BoxDecoration(
    border: Border.all(color: theme.border),
    borderRadius: AppRadius.mdAll,
  ),
)

Text('Erro', style: TextStyle(color: theme.danger));
Container(color: theme.soft(theme.warning));          // fundo suave (15%)

// Tons: o "quê" da cor, para componentes próprios
final tone = AppTone.success;
Container(color: tone.color(theme), child: Icon(Icons.check, color: tone.onColor(theme)));
```

| Papel (`ThemeCustom`) | Uso |
|---|---|
| `background` | fundo da tela |
| `surface` | campos, cards, botões secundários |
| `border` | bordas e divisórias |
| `text` / `hint` | texto principal / apagado |
| `inverseText` | texto sobre um fundo `text` |
| `primary` | ação principal, seleção |
| `info`, `success`, `confirmed`, `warning`, `danger`, `critical` | status, iguais nos dois temas e com texto branco por cima |

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Flag na geração | Efeito |
|---|---|---|---|
| `lib/core/theme/app_colors.dart` | `primary` | `--primary "#RRGGBB"` | botões primários, seleção. O texto por cima vira branco ou preto pelo brilho da cor |
| `lib/core/theme/app_colors.dart` | `info`, `success`, `confirmed`, `warning`, `danger`, `critical` | `--info`, `--success`… | cores de status. Mantenha contraste de 4.5:1 com branco (o teste do kit confere) |
| `lib/core/theme/app_colors.dart` | `light*` e `dark*` | — | neutros de cada tema |
| `lib/core/theme/app_radius.dart` | `md` | `--radius <n>` | raio padrão; `sm` (2/3) e `lg` (4/3) acompanham |

Para uma cor que só muda num tema, use `ThemeCustom.light.copyWith(...)` no registro do `MaterialApp`.

## 5. Por sua conta (estrutura)

- `theme_custom.dart`: os papéis, `of`, `soft`, `copyWith` e `lerp`. Se você criar um papel novo, adicione-o nos três métodos.
- `app_tone.dart`: a lista de tons e a regra de cor do conteúdo (`onColor`).
- `colors.dart`: o barrel.
