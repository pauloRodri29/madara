# Kit motion

## 1. O que é

Fonte única de animação do app: velocidades (`AnimationSpeed`), curvas (`AppCurves`), presets por intenção (`AppMotion`) e configs prontas de fade, slide, scale e rotação, com uma escala global que acelera ou desacelera tudo de uma vez.

## 2. Copiar e colar

| De | Para |
|---|---|
| `motion/lib/core/motion/` | `lib/core/motion/` |
| `motion/test/core/motion/` | `test/core/motion/` |

- Nenhum outro kit precisa estar colado antes.
- Nenhum pacote, nenhum ajuste no `pubspec.yaml` ou no `main.dart`.
- Os testes importam o kit por caminho relativo (`../../../lib/core/motion/...`), então funcionam com qualquer nome de pacote. Rode `flutter test test/core/motion` depois de colar.

## 3. Como usar

Importe o barrel (caminho relativo a partir do seu arquivo, ou `package:<seu_app>/core/motion/motion.dart`):

```dart
import 'core/motion/motion.dart';
```

Preset por intenção (o caso comum):

```dart
AnimatedContainer(
  duration: AppMotion.expand.duration,
  curve: AppMotion.expand.curve,
  height: aberto ? 200 : 0,
)
```

Seta que gira ao expandir:

```dart
final rot = RotationConfig.expandArrow(aberto);
AnimatedRotation(turns: rot.turns, duration: rot.duration, curve: rot.curve, child: const Icon(Icons.expand_more));
```

Fade e slide de entrada:

```dart
final fade = FadeConfig.when(visivel);
final slide = const SlideConfig.fromBottom();
```

Diálogos e bottom sheets com a animação do app:

```dart
showDialog(context: context, animationStyle: AppMotion.modalStyle, builder: ...);
```

Acelerar ou desacelerar o app inteiro (ex.: acessibilidade, testes):

```dart
AppMotion.scale = 0.5; // tudo 2x mais rápido; limitado entre 0.1 e 3.0
```

Override pontual:

```dart
AppMotion.expand.copyWith(speed: AnimationSpeed.slow)
```

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/motion/animation_speed.dart` | milissegundos de `fast` (150), `normal` (250), `slow` (400), `emphasis` (600) | muda a duração de todo preset que usa aquela velocidade |
| `lib/core/motion/app_curves.dart` | curva de `standard`, `enter`, `exit`, `emphasis` | muda a sensação de todo preset que usa aquela curva |
| `lib/core/motion/app_motion.dart` | `speed`/`curve` de cada preset (`feedback`, `expand`, `enter`, `exit`, `scroll`, `emphasis`, `modal`, `popover`, `modalExit`) | muda um tipo de interação sem afetar os outros |
| em tempo de execução | `AppMotion.scale` | multiplica todas as durações |

## 5. Por sua conta (estrutura)

- `app_config_animation.dart` e `presets/*.dart`: a forma das configs (`copyWith`, `totalDuration`, construtores nomeados).
- `rotation_direction.dart`: direções e `opposite`.
- `motion.dart`: o barrel.

Mudanças nesses arquivos são do seu projeto: o madara não acompanha nem atualiza código já colado.
