# Kit flags

## 1. O que é

Funcionalidades em teste que ficam no código e só ligam quando pedidas: o enum `AppFeature` lista as features, e o `FeatureFlags` diz se cada uma está ligada a partir do `--dart-define=FEATURES`.

## 2. Copiar e colar

| De | Para |
|---|---|
| `flags/lib/core/config/` | `lib/core/config/` |
| `flags/test/core/config/` | `test/core/config/` |

- Nenhum outro kit precisa estar colado antes.
- Opcional: chame `FeatureFlags.logStatus()` no `main` para ver no console o que está ligado.

## 3. Como usar

```dart
import 'core/config/feature_flags.dart';

if (FeatureFlags.isEnabled(AppFeature.novoCheckout)) {
  return const NovoCheckout();
}
return const Checkout();
```

```
flutter run --dart-define=FEATURES=novoCheckout
flutter run --dart-define=FEATURES=novoCheckout,outraFeature
flutter run --dart-define=FEATURES=all
```

Sem o define (ex.: o build de release), só as features com `released: true` ligam.

Ciclo de uma feature:

1. Nova: adicione um valor ao `AppFeature` com `released: false`.
2. Aprovada: troque para `released: true` (liga para todos).
3. Estável: apague o valor e os `if` que o usam.

Nos testes, `FeatureFlags.debugSet({'novoCheckout'})` liga uma feature e `FeatureFlags.debugSet(null)` volta ao define.

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/config/feature_flags.dart` | os valores do `AppFeature` | as features do app (o `example` é só modelo; troque pelo seu) |

## 5. Por sua conta (estrutura)

- `FeatureFlags`: a leitura do define, o `all` e o `logStatus`.
