# Arquitetura

Como o madara funciona por dentro, para quem vai ler ou alterar o código.

- [1. Princípios (não negociáveis)](#1-princípios-não-negociáveis)
- [2. Mapa do repositório](#2-mapa-do-repositório)
- [3. Módulos](#3-módulos)
- [4. O fluxo do `create`](#4-o-fluxo-do-create)
- [5. Formatos de arquivo](#5-formatos-de-arquivo)
- [6. Como o madara acha os kits instalado globalmente](#6-como-o-madara-acha-os-kits-instalado-globalmente)
- [7. Testes e CI](#7-testes-e-ci)
- [8. Roteiro](#8-roteiro)

---

## 1. Princípios (não negociáveis)

Estas decisões moldam todo o código. Uma mudança que viole uma delas precisa de decisão explícita do dono do projeto.

1. **CLI global, não dependência.** O madara é ativado com `dart pub global activate` e nunca entra no pubspec do app.
2. **Só roda num projeto Flutter válido**, que é a pasta atual ou a do `--project`, **sem subir pastas**. Válido = `pubspec.yaml` com `dependencies: flutter: sdk: flutter`.
3. **Saída só na `madara_kit/`**, com uma pasta por kit espelhando a `lib/` do app. O madara **nunca escreve na `lib/`** do projeto. As únicas escritas fora da `madara_kit/` são o `.gitignore` (com confirmação) e o `flutter pub add`.
4. **Um comando, vários kits.** Kits são argumentos; opções são flags.
5. **Inteligência só nos níveis 1 e 2:** resolve dependências entre kits e **lê** o projeto (pubspec, arquivos existentes). **Nunca mescla** código.
6. **Componentes não têm gerência de estado.** Só a arquitetura e os stores de preferência têm: MobX, GetX ou nenhuma (`ChangeNotifier`).
7. **Preferências sempre em Hive.**
8. **Pacote que não instala vira instrução** (`PACOTE_<nome>.md`). O madara não edita o pubspec à mão.
9. **Sem "base + configuração + regenerar".** O código gerado passa a ser do projeto. A única personalização na criação são flags que **preenchem tokens** (cores, métricas, fonte).
10. **Todo kit vem com documentação** (README do kit + README geral).
11. **Kits são arquivos reais**, não strings em Dart. Assim eles são legíveis, analisáveis e testáveis num app de verdade (`example/`).
12. **Imports relativos** em todo arquivo de kit. Nenhum `package:<nome_do_app>`, portanto nenhum placeholder de nome de projeto.

---

## 2. Mapa do repositório

```
madara/
  bin/madara.dart              ponto de entrada: monta o contexto real e chama o runner
  lib/
    commands/                  camada de CLI (args → chamadas ao motor)
      madara_command_runner.dart   runner, MadaraContext, MadaraCommand (ajuda em PT)
      create_command.dart          flags do create → CreateOptions
      kits_command.dart            lista o catálogo
      status_command.dart          lê madara.yaml
      deps_command.dart            reinstala pendentes
      i18n_command.dart            i18n add-lang / sync (subcomandos)
    engine/                    motor (sem conhecer o pacote args)
      madara_exception.dart        erro esperado (mensagem + código de saída)
      console.dart                 Console (E/S) e Prompter (perguntas, --yes, sem terminal)
      root_finder.dart             verifica se UMA pasta é projeto Flutter
      project_detector.dart        FlutterProject + mensagem de erro da validação
      state_management.dart        enum StateManagement { mobx, getx, none }
      kit.dart                     modelo Kit + leitura/validação do kit.yaml
      kit_repository.dart          KitsLocator + KitRepository (kits, atalhos, versão)
      kit_resolver.dart            atalhos, dependências transitivas, ordem, liberação
      tokens.dart                  flags de token, formatação, aplicação, validação
      kit_generator.dart           o create: decisões, escrita, pacotes, READMEs
      kit_hooks.dart               passos extras de geração (generator: no kit.yaml)
      i18n.dart                    tabela de idiomas, AppLanguage, JSONs, AppTranslations
      madara_state.dart            leitura/escrita do madara_kit/madara.yaml
      package_installer.dart       flutter pub add, fvm, Windows, PACOTE_<nome>.md
      process_runner.dart          interface para processos externos
      feature.dart                 nome da feature (create feature): snake, Pascal, camel, kebab, rótulo
  kits/
    aliases.yaml               atalhos (ui = colors text motion button card modal)
    arch/feature/              modelo do `create feature` (feature sample_item, trocada pelo nome)
    <kit>/kit.yaml             manifesto do kit
    <kit>/doc.md               vira madara_kit/<kit>/README.md (seções 1 a 5)
    <kit>/files/               arquivos copiados (lib/, test/, assets/)
    <kit>/variants/<state>/    sobreposição por gerência de estado
  example/                     app Flutter vazio; o CI cola os kits liberados aqui
  tool/check_kits.sh           gera + cola + flutter analyze + flutter test
  tool/smoke/                  testes de fumaça (trocar idioma, tema e fonte), um por gerência
  test/                        testes do madara (dart test)
  .github/workflows/kits.yml   CI
```

`kits/`, `example/`, `madara_kit/` e `tool/smoke/` ficam fora do `dart analyze` do madara (`analysis_options.yaml`): os arquivos dos kits importam Flutter, e o madara é Dart puro.

---

## 3. Módulos

### Camada de CLI (`lib/commands/`)

- **`MadaraContext`** reúne as dependências trocáveis: `Console`, `ProcessRunner`, a pasta atual (`cwd`) e o carregador do `KitRepository`. `MadaraContext.system()` monta as reais; os testes montam falsas.
- **`MadaraCommand`** é a base dos comandos. Ela sobrescreve `usage`/`invocation` para a ajuda sair em português, e o texto em inglês que o pacote `args` gera para `--help` é traduzido por `translateHelp`.
- **`MadaraCommandRunner.execute(args)`** é o único lugar que converte erros em código de saída: `UsageException` dá `64`; `MadaraException` dá `exitCode` (padrão 1), com a mensagem no stderr e sem stack trace.
- Os comandos são finos: leem `argResults`, montam opções e chamam o motor.

### Motor (`lib/engine/`)

| Peça | Responsabilidade | Detalhe importante |
|---|---|---|
| `MadaraException` | erro esperado | qualquer falha prevista lança isto; mensagens começam com `✗` |
| `Console` / `StdConsole` | E/S | `readLine()` captura `StdinException` (Git Bash diz que há terminal, mas a leitura falha) e devolve `null` |
| `Prompter` | perguntas | com `--yes` devolve o padrão; sem terminal ou sem entrada, lança `MadaraException` citando a flag |
| `RootFinder.check(dir)` | valida uma pasta | lê o YAML; não sobe pastas |
| `ProjectDetector.detect` | `--project` ou `cwd` → `FlutterProject` | `usesFvm`, `hasPackage`, `kitOutput` |
| `Kit.load` | lê e valida `kit.yaml` | erro "de desenvolvimento do madara" se o manifesto estiver errado |
| `KitRepository.load` | carrega `kits/`, `aliases.yaml` e a versão do `pubspec.yaml` | pastas sem `kit.yaml` são ignoradas |
| `KitResolver.resolve` | atalhos, transitivas, ordem topológica | erros: kit desconhecido, ciclo, kit não liberado (direto ou como dependência, dizendo quem requer) |
| `tokens.dart` | flags de token | placeholder tem de aparecer **exatamente uma vez**; os valores das flags são validados na etapa de decisões |
| `KitHook` (`kit_hooks.dart`) | geração que não cabe em token | `check` nas decisões, `apply` depois de copiar; devolve avisos para o terminal e o README do kit. `I18nKitHook` (`--langs`) e `FeatureKitHook` (troca `sample_item` pelo nome em caminhos e conteúdo; `doc()` renomeia o README) |
| `i18n.dart` | motor do kit i18n e do `madara i18n` | `renderAppLanguage`, `renderTranslations`, `todoTranslations`; os arquivos do kit são a saída dele com `pt-BR,en-US` (há teste) |
| `KitGenerator.create` | o `create` inteiro | seção 4 |
| `MadaraState` | `madara.yaml` | escrito à mão (strings via `jsonEncode`, que são YAML válido) |
| `PackageInstaller` | pacotes | `command()` decide `flutter`/`fvm flutter` e a conversão `^` → faixa no Windows |
| `ProcessRunner` | processos | `SystemProcessRunner` usa `runInShell` no Windows (`flutter` é `.bat`) |

---

## 4. O fluxo do `create`

`KitGenerator.create(CreateOptions)` roda em quatro etapas. **Todas as perguntas acontecem na etapa 1**, antes de qualquer escrita: se uma falhar (ex.: sem terminal), nada é gerado pela metade.

```
1. Decisões
   ProjectDetector.detect ──► erro 1 se não for projeto Flutter
   kits pedidos (ou pergunta) ──► KitResolver.resolve ──► erro se desconhecido/ciclo/não liberado
   `create feature <nome>`: em vez disso, um kit sintético feature_<nome> (kits/arch/feature, erro se o arch não estiver liberado)
   precisa de --state? (algum kit com state_variants ou packages_by_state)
       └─ sem flag: sugere o state do madara.yaml, senão o do pubspec, e pergunta
   avisa flags de token sem kit
   MadaraState.load(madara_kit/)
   para cada kit já em madara_kit/: --force → substitui | pergunta | --yes → pula
   para cada kit a escrever: KitHook.check (ex.: --langs) e validação dos valores de token
   .gitignore sem madara_kit/ e sem recusa anterior: pergunta

2. Escrita (só os kits "a escrever")
   apaga madara_kit/<kit>/ ─► copia files/ ─► sobrepõe variants/<state>/
   KitHook.apply (generator: do kit.yaml) ─► aplica tokens das flags
   README do kit = doc.md (só os blocos da gerência escolhida) + avisos + seção 6 gerada
   atualiza madara.yaml (kits, versão, state) ─► .gitignore se aceito

3. Pacotes (de TODOS os kits resolvidos, inclusive os pulados)
   pula os que já estão no pubspec ─► flutter pub add ─► falha/--no-install = PACOTE_<nome>.md
   atualiza a lista de pendentes no madara.yaml

4. Saída
   madara.yaml e analysis_options.yaml salvos ─► README geral refeito ─► resumo no terminal
```

O **README geral** é refeito a cada `create` e a cada `deps`, a partir do `madara.yaml` (todos os kits já gerados, não só os da última execução) e do disco. A seção "Já no projeto" compara cada arquivo de `madara_kit/<kit>/` com o mesmo caminho na raiz do projeto.

---

## 5. Formatos de arquivo

### `kits/<kit>/kit.yaml`

```yaml
name: button                    # obrigatório; igual ao nome da pasta
description: "AppButton com estilos por tom e tamanhos"   # entre aspas se tiver ":"
status: released                # released | waiting (padrão: waiting)
phase: 6                        # fase do roteiro (mostrada enquanto waiting)
requires: [colors, text]        # kits que precisam estar colados antes
packages: { intl: ^0.20.0 }     # flutter pub add
dev_packages: {}                # flutter pub add --dev
state_variants: false           # true: copia também variants/<state>/
packages_by_state:              # pacotes extras conforme --state
  mobx: { packages: { mobx: ^2.3.0, flutter_mobx: ^2.2.0 }, dev_packages: { build_runner: ^2.4.0, mobx_codegen: ^2.6.0 } }
  getx: { packages: { get: ^4.6.0 } }
generator: i18n                 # passo extra de geração (kit_hooks.dart)
tokens:                         # flags que preenchem valores
  primary: { file: lib/core/theme/app_colors.dart, placeholder: "0xFF0B6BCB", format: color }
```

A referência completa, com exemplos, está em [Criar ou alterar um kit](criar-kit.md#4-referência-do-kityaml).

### `kits/aliases.yaml`

```yaml
ui: [colors, text, motion, button, card, modal]
```

### `madara_kit/madara.yaml` (gerado)

```yaml
madara: "1.0.0"                 # versão do último comando
state: null                     # mobx | getx | none | null (nenhum kit precisou)
gitignore_declined: false       # o usuário recusou adicionar ao .gitignore
kits:
  motion:
    madara: "1.0.0"
    generated_at: "2026-12-13T12:24:23"
pending_packages:
  intl:
    version: "^0.20.0"
    dev: false
    kits: ["ui"]
    error: "sem internet"       # ausente quando foi --no-install
```

---

## 6. Como o madara acha os kits instalado globalmente

Com `dart pub global activate`, o `bin/madara.dart` roda de um snapshot em `.dart_tool/pub/bin/`, então `Platform.script` não aponta para o repositório. O `KitsLocator`:

1. usa `MADARA_HOME`, se a variável estiver definida (útil para depurar);
2. senão, resolve `package:madara/` com `Isolate.resolvePackageUri`, o que dá `<repo>/lib/`, e sobe uma pasta.

Isso funciona com `--source path` (aponta para o clone) e com `--source git` (o checkout no pub cache contém o repositório inteiro, inclusive `kits/`). A versão do madara vem do `pubspec.yaml` da mesma pasta.

Consequência: com `--source path`, mudanças em `kits/` valem no próximo comando, sem reativar.

---

## 7. Testes e CI

### `dart test` (madara)

| Arquivo | Cobre |
|---|---|
| `project_detector_test.dart` | pasta sem pubspec, Dart puro, pubspec inválido, Flutter válido, subpasta (erro), `--project`, fvm |
| `kit_resolver_test.dart` | ordem, repetidos, atalhos, ciclo, desconhecido, não liberado direto e transitivo |
| `tokens_test.dart` | formatos, aplicação, placeholder ausente/repetido; **kits reais**: tokens válidos, `doc.md` e `files/` nos liberados, `requires` existentes, nada do AmorimPCP (em `files/` e `variants/`), `package:` só de flutter e dos pacotes do kit, kits com variantes nas três gerências |
| `i18n_test.dart` | tabela de idiomas, `--langs`, `AppLanguage`, JSON, `AppTranslations` (getter, argumentos, plural, nomes), kit i18n igual à saída do gerador, blocos de gerência no `doc.md`, token de texto, `create i18n`/variantes, `i18n add-lang`/`sync` |
| `kit_generator_test.dart` | geração completa, tokens, `--force`/`--yes`/pergunta, `.gitignore`, "já no projeto", variantes e sugestão de estado, pacotes que falham, `--no-install` |
| `package_installer_test.dart` | `^` → faixa, comando por plataforma, fvm, limpeza do `PACOTE_*.md`, pacote já no pubspec |
| `cli_test.dart` | códigos de saída e mensagens dos critérios de pronto, `status`, `deps`, `kits`, ajuda |

Os testes usam um `FakeConsole` (com ou sem terminal, com respostas prontas), um `FakeRunner` (registra os comandos e simula falhas) e um `fakeRepo` (kits fictícios numa pasta temporária); tudo isso está em `test/helpers.dart`. **Nenhum teste chama o `flutter` de verdade.**

### `tool/check_kits.sh` (kits num app real)

Copia o `example/` para uma pasta temporária, gera todos os kits com `status: released` (com `--font Inter`), cola `lib/`, `test/` e `assets/`, copia o teste de fumaça da gerência (`tool/smoke/smoke_<state>_test.dart`: monta um app com `EasyLocalization`, troca idioma, tema e fonte pelos stores e confere a tela e as preferências), instala os pacotes pendentes, roda o `build_runner` quando o estado é MobX e, por fim, `flutter analyze` + `flutter test`. O repositório não é alterado.

### CI (`.github/workflows/kits.yml`)

- **madara:** `dart format --set-exit-if-changed`, `dart analyze`, `dart test`.
- **kits:** `tool/check_kits.sh` numa matriz `[mobx, getx, none]` (um job por gerência, porque as variantes geram arquivos com os mesmos caminhos).

**Regra de liberação:** um kit só recebe `status: released` quando passa no `check_kits.sh` em todas as variantes.

---

## 8. Roteiro

| Fase | Entrega | Status |
|---|---|---|
| 5 | CLI (`create`, `kits`, `status`, `deps`), validação, resolução, pacotes, `example/` + CI, kit `motion` | ✔ |
| 6 | Kits de UI: `colors` → `text` → `button` → `card` → `modal` (atalho `ui`) | ✔ |
| 7 | Configurações: `flags` → `preferences` → `font` → `i18n` (+ `madara i18n add-lang`/`sync`) → `theme`, nas 3 variantes de estado | ✔ |
| 8 | `arch` (errors, network com dio, di, rotas, features auth e home) e `madara create feature <nome>`, nas 3 variantes; remoção dos templates legados | ✔ |

A origem do código dos kits das fases 6 e 7 é o projeto AmorimPCP, usado **só para leitura**. Toda adaptação (imports, remoção de dependências do app, layout) é feita na cópia para `kits/<kit>/`. **Nunca copie `constants/const.dart`** de lá: ele tem chave de API e URLs. O teste "nenhum arquivo de kit carrega dados do AmorimPCP" barra `apiKey`, `https://`, `allinsys` e `amorimpcp`.
