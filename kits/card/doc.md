# Kit card

## 1. O que é

O `AppCard`: superfície com borda, raio e estados (normal, selecionado, apagado, arrastando), com a troca de estado animada. Também traz `AppCardColors`, para dar o mesmo visual a cards próprios, e o `AnimatedCard`, que expande, troca de cor ou muda de escala conforme `isActive`.

## 2. Copiar e colar

| De | Para |
|---|---|
| `card/lib/core/components/card/` | `lib/core/components/card/` |
| `card/test/core/components/card/` | `test/core/components/card/` |

- Requer `colors` e `motion` colados antes.

## 3. Como usar

```dart
import 'core/components/card/card.dart';

AppCard(child: Text('Pedido #12'))

AppCard(
  selected: item == escolhido,
  onTap: () => setState(() => escolhido = item),
  child: Text(item.nome),
)

AppCard(state: AppCardState.muted, child: Text('Indisponível'))
AppCard(tone: AppTone.warning, selected: true, child: Text('Pendente'))

// Arrastar: estado a partir da interação
AppCard(state: AppCardState.from(selected: sel, dragging: arrastando), child: ...)

// Card próprio com o mesmo visual
final theme = ThemeCustom.of(context);
final state = AppCardState.selected;
DecoratedBox(decoration: BoxDecoration(
  color: AppCardColors.surface(theme, state),
  border: Border.all(color: AppCardColors.border(theme, state), width: AppCardColors.borderWidth(state)),
))

// Animações
AnimatedCard.expanded(isActive: aberto, visibleChild: cabecalho, hiddenChild: detalhes)
AnimatedCard.color(isActive: emFoco, child: linha)
AnimatedCard.size(isActive: hover, activeScale: 1.1, child: icone)
```

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/components/card/app_card_colors.dart` | opacidade de cada estado (0.15 / 0.22 / 0.30), espessura da borda | visual dos estados |
| `lib/core/components/card/app_card.dart` | `padding` padrão (16), raio padrão (`AppRadius.md`) | todos os cards |
| `lib/core/components/card/animated_card.dart` | `config` padrão (`AppMotion.expand`) | duração e curva das animações |

## 5. Por sua conta (estrutura)

- `AppCardState` e `AppCardState.from`: os estados e a regra de interação.
- `AnimatedCard`: os três tipos (`expanded`, `color`, `size`).
- `card.dart`: o barrel.
