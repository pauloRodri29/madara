# Feature sample_item

## 1. O que é

A feature `sample_item` no padrão do kit arch: `domain` (entidade, repositório, usecase), `data` (model, datasource remoto e falso, repositório), `presentation` (controller/store, página e a tela sem gerência de estado) e o módulo que monta as peças. Gerada por `madara create feature`.

## 2. Copiar e colar

| De | Para |
|---|---|
| `feature_sample_item/lib/features/sample_item/` | `lib/features/sample_item/` |
| `feature_sample_item/test/features/sample_item/` | `test/features/sample_item/` |

Requer o kit `arch` colado antes (usa `core/errors`, `core/network` e `core/di`).

<!-- state:none -->
Registre o módulo em `lib/core/di/injection.dart`:

```dart
import '../../features/sample_item/sample_item_module.dart';

// dentro de AppDependencies:
late final SampleItemModule sampleItem = SampleItemModule(api);
```

e a rota em `lib/core/routes/app_router.dart`:

```dart
import '../../features/sample_item/presentation/sample_item_page.dart';

GoRoute(
  path: SampleItemPage.path,
  builder: (context, state) => SampleItemPage(module: deps.sampleItem),
),
```
<!-- /state -->
<!-- state:mobx -->
Registre o módulo em `lib/core/di/injection.dart`:

```dart
import '../../features/sample_item/sample_item_module.dart';

// dentro de setupInjection():
SampleItemModule.register(getIt);
```

e a rota em `lib/core/routes/app_router.dart`:

```dart
import '../../features/sample_item/presentation/sample_item_page.dart';

GoRoute(
  path: SampleItemPage.path,
  builder: (context, state) => const SampleItemPage(),
),
```

Depois de colar, gere o `.g.dart` do store: `dart run build_runner build -d`.
<!-- /state -->
<!-- state:getx -->
Registre a rota (com o módulo como Bindings) em `lib/core/routes/app_pages.dart`:

```dart
import '../../features/sample_item/presentation/sample_item_page.dart';
import '../../features/sample_item/sample_item_module.dart';

GetPage(
  name: SampleItemPage.path,
  page: () => const SampleItemPage(),
  binding: SampleItemModule(),
),
```
<!-- /state -->

## 3. Como usar

<!-- state:none,mobx -->
Abra a tela com `context.go(SampleItemPage.path)` (ou `context.push`).
<!-- /state -->
<!-- state:getx -->
Abra a tela com `Get.toNamed(SampleItemPage.path)`.
<!-- /state -->

O ponto de partida é uma lista: troque a entidade, o model e o datasource remoto pelo que a feature precisa, e acrescente usecases (um por ação).

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `data/datasources/sample_item_remote_datasource.dart` | caminho (`/sample-item`) e formato | o contrato com a API |
| `presentation/sample_item_page.dart` | `path` | o endereço da tela |
| `presentation/widgets/sample_item_view.dart` | título e layout | a aparência da tela |

## 5. Por sua conta (estrutura)

Tudo depois de colado: a feature é sua. Para outra feature, rode `madara create feature <nome>` de novo.
