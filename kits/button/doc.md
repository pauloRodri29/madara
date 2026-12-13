# Kit button

## 1. O que é

O botão único do app: `AppButton`. O construtor define o conteúdo (texto, ícone, ícone + texto, tile, linha de formulário, voltar); o `AppButtonStyle` define a cor (tom + variante), a borda e os tamanhos. Vem com estados de carregando, selecionado e desativado.

## 2. Copiar e colar

| De | Para |
|---|---|
| `button/lib/core/components/button/` | `lib/core/components/button/` |
| `button/test/core/components/button/` | `test/core/components/button/` |

- Requer `colors` e `text` colados antes.
- Nenhum pacote. Para ícones SVG, use `AppButtonIcon.builder` com o pacote de SVG que o app já usa.

## 3. Como usar

```dart
import 'core/components/button/button.dart';

AppButton.text(label: 'Salvar', onTap: save)                              // primário, cheio
AppButton.text(label: 'Cancelar', style: AppButtonStyle.outline, onTap: close)
AppButton.text(label: 'Excluir', style: AppButtonStyle.danger, loading: busy, onTap: remove)

AppButton.icon(
  icon: const AppButtonIcon.material(Icons.delete),
  style: const AppButtonStyle.soft(AppTone.danger),
  tooltip: 'Excluir',
  onTap: remove,
)

AppButton.iconText(
  label: 'Filtro',
  icon: const AppButtonIcon.material(Icons.expand_more),
  iconPosition: AppIconPosition.trailing,
  style: AppButtonStyle.field,          // apagado; azul suave quando selected
  selected: filtroAtivo,
  onTap: abrirFiltro,
)

AppButton.tile(label: 'Câmera', icon: const AppButtonIcon.material(Icons.photo_camera), onTap: foto)
AppButton.field(label: 'Idioma', value: 'Português', onTap: escolherIdioma)
const AppButton.back()                  // sem onTap: Navigator.maybePop

// Ajuste fino por cima de um estilo pronto
AppButton.text(
  label: 'Compacto',
  style: AppButtonStyle.primary.copyWith(height: AppButtonSize.sm.height, radius: 8),
  onTap: () {},
)

// Ícone SVG (com o pacote flutter_svg no app)
AppButtonIcon.builder((color, size) => SvgPicture.asset('assets/icons/x.svg',
    width: size, height: size, colorFilter: ColorFilter.mode(color, BlendMode.srcIn)))
```

| Variante | Visual |
|---|---|
| `filled` (`AppButtonStyle.primary`, `.success`, `.danger`…) | fundo e borda no tom |
| `outline` (`.outline`, `AppButtonStyle.outlined(tom)`) | só a borda no tom |
| `soft` (`AppButtonStyle.soft(tom)`) | fundo suave do tom |
| `ghost` (`.ghost`, `AppButtonStyle.subtle(tom)`) | sem fundo e sem borda |
| `secondary`, `muted`, `disabled` | cores neutras do tema (o tom é ignorado) |

Estados: `onTap: null` desativa; `loading: true` mostra o indicador e bloqueia; `selected: true` aplica o `selectedStyle` do estilo.

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/components/button/_button_defaults.dart` | padrão de cada tipo (altura, padding, raio, tamanho de ícone e fonte) | muda todos os botões daquele tipo |
| `lib/core/components/button/app_button_size.dart` | alturas `sm`/`md`/`lg`/`xl` | escala de alturas |
| `lib/core/components/button/app_button_style.dart` | estilos prontos (`primary`, `outline`, `field`…) | atalhos usados no app |

As cores vêm do kit `colors`: mude lá.

## 5. Por sua conta (estrutura)

- `_button_shell.dart`: a resolução do estilo (prioridades padrão → variante/tom → cores explícitas → `selectedStyle`), a paleta de cada variante e a caixa com toque, carregando e tooltip.
- `app_button.dart`: os tipos e o layout do conteúdo.
- `app_button_icon.dart`: os tipos de ícone.
- `button.dart`: o barrel.
