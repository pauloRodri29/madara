# madara

CLI em Dart que gera **kits Flutter** (componentes, configurações centralizadas e arquitetura) numa pasta `madara_kit/` dentro do seu projeto, prontos para **copiar e colar**.

```
cd meu_app
madara create motion
```

```
meu_app/
  madara_kit/
    README.md        ← ordem de colagem, pacotes pendentes, conflitos
    motion/
      README.md      ← como usar o kit
      lib/core/motion/...
      test/core/motion/...
```

Você copia `madara_kit/motion/lib/` e `test/` para o projeto e apaga a `madara_kit/`. O código colado passa a ser seu: o madara nunca escreve na `lib/` do projeto, não vira dependência do app e não acompanha o código depois de colado.

## Instalar

Requer Dart 3.5+ (vem com o Flutter).

```
git clone https://github.com/pauloRodri29/madara.git
cd madara
dart pub global activate --source path .
```

Ou uma versão fixa, direto do git:

```
dart pub global activate --source git https://github.com/pauloRodri29/madara.git --git-ref vX.Y.Z
```

Se o comando `madara` não for encontrado, adicione a pasta de executáveis do pub ao PATH (no Windows: `%LOCALAPPDATA%\Pub\Cache\bin`; no Linux/macOS: `~/.pub-cache/bin`) ou use `dart pub global run madara <comando>`.

## Comandos

| Comando | Faz |
|---|---|
| `madara kits` | lista os kits, dependências, pacotes e quais estão liberados |
| `madara create <kits…>` | gera os kits (e as dependências deles) na `madara_kit/` |
| `madara create feature <nome>` | gera uma feature nova (`domain`, `data`, `presentation`, testes) na estrutura do `arch` |
| `madara status` | mostra o que está na `madara_kit/` e os pacotes pendentes |
| `madara deps` | tenta de novo instalar os pacotes pendentes |
| `madara i18n add-lang <idioma>` | gera o JSON de um idioma novo com as chaves do padrão e a linha do `AppLanguage` |
| `madara i18n sync` | gera o `AppTranslations` a partir dos JSONs do projeto e confere as chaves |
| `madara help <comando>` | ajuda de um comando |

O madara trabalha na **pasta atual**, que precisa ser a raiz de um projeto Flutter (`pubspec.yaml` com `flutter: sdk: flutter`). Ele não procura nas pastas acima. Para apontar outro projeto: `--project <caminho>`.

## Kits

| Kit | Status | O que gera |
|---|---|---|
| `motion` | ✔ liberado | `AnimationSpeed`, `AppCurves`, `AppMotion` (escala global), presets fade/slide/scale/rotation |
| `colors` | ✔ liberado | `ThemeCustom` (cores por papel, claro/escuro), `AppTone`, `AppColors`, `AppRadius`; tokens `--primary`… `--critical`, `--radius` |
| `text` | ✔ liberado | `AppText` por papel (`.title`, `.subtitle`, `.body`, `.label`, `.caption`) com `*negrito*` |
| `button` | ✔ liberado | `AppButton` (texto, ícone, ícone + texto, tile, campo, voltar) com estilos por tom e variante |
| `card` | ✔ liberado | `AppCard` com estados de seleção, `AnimatedCard` |
| `modal` | ✔ liberado | `AppModal` (dialog, sheet, popover, confirmar, aviso, escolha), `AppChoiceGroup` |
| `flags` | ✔ liberado | `FeatureFlags` + `AppFeature`: features ligadas por `--dart-define=FEATURES` |
| `preferences` | ✔ liberado | `AppPreferences` (Hive) com chaves tipadas `PrefKey<T>` e versão em memória para testes |
| `theme` | ✔ liberado | `AppTheme` claro/escuro a partir do `colors`, `AppThemeMode` e store de tema salvo |
| `font` | ✔ liberado | `AppFont` e store de fonte salvo; token `--font` |
| `i18n` | ✔ liberado | `easy_localization` com acessores tipados, `AppLanguage` e store de idioma; idiomas por `--langs` |
| `arch` | ✔ liberado | arquitetura base: `main`, `app`, erros (`Failure` + `Either` do dartz), rede (`ApiClient` com dio), injeção, rotas (go_router; GetX: `GetPage`) e as features `auth` e `home` |

Atalho: `madara create ui` = `colors text motion button card modal`. `madara kits` mostra a lista sempre atualizada.

`theme`, `font`, `i18n` e `arch` têm variantes nas três gerências de estado (`--state mobx|getx|none`); os componentes não têm gerência de estado.

```
madara create ui i18n theme font flags --state none --langs pt-BR,en-US --font Inter
```

Com o `arch` colado, cada feature nova sai da mesma estrutura:

```
madara create arch --state none
madara create feature pedidos      # usa a gerência gravada no madara_kit/madara.yaml
```

## Documentação

| Documento | Para quem |
|---|---|
| [Guia de uso](docs/uso.md) | quem usa o madara num projeto Flutter: fluxo completo, flags, pacotes, CI, problemas comuns |
| [Arquitetura](docs/arquitetura.md) | quem vai mexer no código do madara: módulos, fluxo do `create`, formatos de arquivo, decisões |
| [Criar ou alterar um kit](docs/criar-kit.md) | passo a passo para adicionar um kit novo, tokens, variantes de estado, pacotes e liberação |
| [Estender a CLI](docs/estender-cli.md) | novos comandos, flags, perguntas, testes, versões e releases |
| [Histórico de versões](CHANGELOG.md) | o que mudou em cada versão |

## Desenvolvimento rápido

```
dart pub get
dart analyze
dart test                       # testes do madara
bash tool/check_kits.sh none    # cola os kits liberados no example/ e roda flutter analyze + test (mobx|getx|none)
dart run bin/madara.dart kits   # roda a CLI sem instalar
```
