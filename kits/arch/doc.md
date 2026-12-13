# Kit arch

## 1. O que é

A arquitetura base do app: `main` e `app`, erros (`AppException` → `Failure` em `Either`), cliente HTTP (`ApiClient` sobre o dio), injeção de dependências, rotas e duas features de exemplo (`auth` e `home`) em camadas `domain` / `data` / `presentation`. Sem backend, o app roda com dados falsos.

## 2. Copiar e colar

| De | Para |
|---|---|
| `arch/lib/` | `lib/` (inclui `main.dart` e `app.dart`) |
| `arch/test/` | `test/` (o `widget_test.dart` substitui o do `flutter create`) |

- Num projeto recém-criado, **substitua** `lib/main.dart` e `test/widget_test.dart` pelos do kit. Num projeto existente, compare antes (o README geral lista em "Já no projeto").
- Nenhum outro kit precisa estar colado antes.
<!-- state:mobx -->
- Gerência de estado: **MobX** (stores com `@observable`, injeção com `get_it`, rotas com `go_router`). Depois de colar, gere os `.g.dart`: `dart run build_runner build -d`.
<!-- /state -->
<!-- state:getx -->
- Gerência de estado: **GetX** (`GetxController`, `GetMaterialApp`, rotas com `GetPage` e injeção com `Bindings`).
<!-- /state -->
<!-- state:none -->
- Gerência de estado: **nenhuma** (`ChangeNotifier`, dependências montadas à mão em `AppDependencies`, rotas com `go_router`).
<!-- /state -->
- Pacotes: `dio`, `dartz` e os da gerência. O madara já tentou instalar.

Rode:

```
flutter run                                   # dados falsos: qualquer e-mail, senha com 4+ caracteres
flutter run --dart-define=API_URL=<endereço>  # API de verdade
```

## 3. Como usar

### Estrutura

```
lib/
  main.dart  app.dart
  core/
    errors/    AppException (dados) → Failure (tela); guard(); Either, Left, Right, unit
    network/   ApiClient (dio), ApiConfig (API_URL por --dart-define)
    di/        injection.dart
    routes/    app_routes.dart (caminhos) + o roteador da gerência
  features/<feature>/
    domain/        entities, repositories (interfaces), usecases
    data/          models (JSON), datasources (remoto e falso), repositories (implementação)
    presentation/  controller/store, página e widgets/ (a tela sem gerência de estado)
    <feature>_module.dart   monta as peças da feature
```

Regras: a `presentation` só conhece o `domain`; o `data` implementa o `domain`; erros saem do repositório sempre como `Left(Failure)`.

### Um repositório

```dart
@override
Future<Either<Failure, List<PedidoEntity>>> getAll() => guard(_datasource.getAll);

// Na tela (controller/store):
final result = await _getAll();
result.fold((failure) => error = failure.message, (items) => this.items = items);
```

### O ApiClient

```dart
final json = await api.get('/pedidos', query: {'page': 1}) as List<Object?>;
await api.post('/pedidos', body: pedido.toJson());
api.token = 'abc';     // Authorization: Bearer abc (o AuthRemoteDatasource já faz no login)
```

Erros do dio viram `NetworkException`, `UnauthorizedException` (401/403) ou `ServerException` (com a `message` da API, se houver).

### Feature nova

```
madara create feature pedidos
```

Gera `madara_kit/feature_pedidos/` no mesmo padrão (domain, data, presentation, módulo e testes), com o README dizendo onde registrar a rota e o módulo.

### Com os outros kits

<!-- state:none,mobx -->
- **theme/font**: troque o `theme:`/`darkTheme:` do `MaterialApp.router` em `app.dart` por `AppTheme.light(...)`/`AppTheme.dark(...)` e passe `themeMode`.
- **i18n**: envolva o `App` no `EasyLocalization` (veja o README do kit i18n) e passe os `localizationsDelegates`.
- **modal**: `GoRouter(navigatorKey: AppModal.navigatorKey, ...)` no `app_router.dart` permite abrir modais sem `context`.
<!-- /state -->
<!-- state:getx -->
- **theme/font**: troque o `theme:`/`darkTheme:` do `GetMaterialApp` em `app.dart` por `AppTheme.light(...)`/`AppTheme.dark(...)` e passe `themeMode`.
- **i18n**: envolva o `App` no `EasyLocalization` (veja o README do kit i18n) e passe os `localizationsDelegates`.
- **modal**: `GetMaterialApp(navigatorKey: AppModal.navigatorKey, ...)` permite abrir modais sem `context`.
<!-- /state -->

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/network/api_config.dart` | timeouts; `API_URL` | tempo de conexão e resposta; o endereço vem do `--dart-define` |
| `lib/core/routes/app_routes.dart` | caminhos, `initial` | a primeira tela e os endereços |
| `lib/app.dart` | `title`, `theme`, `darkTheme` | nome e aparência (ou os kits theme/font) |
| `lib/core/errors/failure.dart` | mensagens padrão | os textos de erro que o usuário vê |
| `lib/features/*/data/datasources/*_remote_datasource.dart` | caminhos e formato do JSON | o contrato com o seu backend |

## 5. Por sua conta (estrutura)

- `core/di/injection.dart` e os `<feature>_module.dart`: como as peças se ligam.
- O roteador (`app_router.dart` ou `app_pages.dart`).
- As features `auth` e `home` são exemplo: adapte ou apague (e tire do roteador e da injeção).
- Os datasources falsos (`*_fake_datasource.dart`) servem para rodar sem backend e para testes; apague quando não precisar.
