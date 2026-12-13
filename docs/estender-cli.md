# Estender a CLI

Como alterar o código Dart do madara: novos comandos, flags, perguntas e integrações, além de testes e releases. Para adicionar **kits**, você não precisa mexer em Dart: veja [Criar ou alterar um kit](criar-kit.md).

Leia antes a [Arquitetura](arquitetura.md), principalmente os [princípios](arquitetura.md#1-princípios-não-negociáveis).

- [1. Ambiente de desenvolvimento](#1-ambiente-de-desenvolvimento)
- [2. Regras do código](#2-regras-do-código)
- [3. Novo comando](#3-novo-comando)
- [4. Nova flag de token](#4-nova-flag-de-token)
- [5. Nova opção no `create`](#5-nova-opção-no-create)
- [6. Perguntas ao usuário](#6-perguntas-ao-usuário)
- [7. Processos externos](#7-processos-externos)
- [8. Escrever fora da `madara_kit/`](#8-escrever-fora-da-madara_kit)
- [9. Testes](#9-testes)
- [10. Versão e release](#10-versão-e-release)
- [11. Extensões já planejadas](#11-extensões-já-planejadas)

---

## 1. Ambiente de desenvolvimento

```
git clone https://github.com/pauloRodri29/madara.git
cd madara
dart pub get
dart run bin/madara.dart kits            # roda a CLI do código-fonte
```

Para testar num projeto sem instalar:

```
cd C:\dev\app_de_teste
dart run C:\caminho\do\madara\bin\madara.dart create motion
```

Instalado com `--source path`, o comando global `madara` usa esta pasta. Mudanças em `kits/` valem no próximo comando; depois de mudar código Dart, rode o `dart pub global activate --source path .` de novo se o comando global não refletir a mudança.

Antes de cada commit:

```
dart format lib bin test
dart analyze
dart test
bash tool/check_kits.sh        # se mexeu em kits ou na geração
```

---

## 2. Regras do código

| Regra | Por quê |
|---|---|
| Comandos (`lib/commands/`) só traduzem flags em chamadas ao motor; a lógica fica em `lib/engine/` | o motor é testado sem o pacote `args` |
| Nunca `print`/`stdout` direto: use `Console` (`out`, `err`, `write`) | os testes capturam a saída com `FakeConsole`; o lint `avoid_print` está ligado |
| Erro esperado = `throw MadaraException('✗ …\n  o que fazer')` | o runner converte em mensagem + código 1, sem stack trace |
| Erro de uso de flag = `UsageException` (o `args` já lança) | código 64 + ajuda do comando |
| Perguntas só pelo `Prompter` | respeita `--yes` e falha limpo sem terminal (seção 6) |
| Processos só pelo `ProcessRunner` | testável; trata Windows (seção 7) |
| Caminhos com `package:path` (`p.join`, `p.relative`) | Windows e Unix |
| Textos para o usuário em **português**; mensagens de erro começam com `✗` e dizem o que fazer | consistência |
| Nada novo dependendo de `lib/templates/` ou `state_management_type.dart` | legado da fase 8 |

---

## 3. Novo comando

Exemplo: `madara clean`, que apaga a `madara_kit/` do projeto.

### 3.1 O comando

`lib/commands/clean_command.dart`:

```dart
import '../engine/console.dart';
import '../engine/project_detector.dart';
import 'madara_command_runner.dart';

class CleanCommand extends MadaraCommand {
  CleanCommand(super.ctx) {
    argParser
      ..addOption('project',
          help: 'Projeto Flutter alvo. Sem a flag, usa a pasta atual.',
          valueHelp: 'caminho')
      ..addFlag('yes', abbr: 'y', negatable: false, help: 'Não pergunta.');
  }

  @override
  String get name => 'clean';

  @override
  String get description => 'Apaga a pasta madara_kit/ do projeto.';

  @override
  Future<int> run() async {
    final project = ProjectDetector().detect(
        projectPath: argResults!['project'] as String?, cwd: ctx.cwd);
    final output = project.kitOutput;
    if (!output.existsSync()) {
      ctx.console.out('Nada a apagar.');
      return 0;
    }
    final ok = Prompter(ctx.console, yes: argResults!['yes'] as bool).choose(
      'Apagar ${output.path}?',
      {'s': 'sim', 'n': 'não'},
      defaultKey: 's',
      flagHint: '--yes',
    );
    if (ok == 's') output.deleteSync(recursive: true);
    return 0;
  }
}
```

### 3.2 Registre no runner

Em `MadaraCommandRunner` (`lib/commands/madara_command_runner.dart`):

```dart
addCommand(CleanCommand(ctx));
```

A ajuda geral (`madara`) lista os comandos automaticamente, usando a primeira frase da `description`.

### 3.3 Teste

Em `test/cli_test.dart`, use o helper `madara(args, cwd:)`, que monta o runner com `FakeConsole` e `FakeRunner`:

```dart
test('clean apaga a madara_kit/', () async {
  final app = flutterProject(tempDir());
  await madara(['create', 'motion', '--yes'], cwd: app);
  expect(await madara(['clean', '--yes'], cwd: app), 0);
  expect(Directory(p.join(app.path, 'madara_kit')).existsSync(), isFalse);
});
```

### 3.4 Documente

Inclua o comando na tabela do [README](../README.md#comandos), na seção 4 do [guia de uso](uso.md#4-comandos-e-flags) e no [CHANGELOG](../CHANGELOG.md).


### 3.5 Comando com subcomandos

Exemplo real: `madara i18n add-lang` e `madara i18n sync` (`lib/commands/i18n_command.dart`). O comando pai só registra os filhos e mostra a ajuda; cada filho é um `MadaraCommand` com o próprio `run`:

```dart
class I18nCommand extends MadaraCommand {
  I18nCommand(super.ctx) {
    addSubcommand(AddLangCommand(ctx));
    addSubcommand(SyncCommand(ctx));
  }
  // name, description e um usage que lista os subcomandos
}

class SyncCommand extends MadaraCommand {
  @override
  String get invocation => 'madara i18n $name $arguments';   // o padrão diria só "madara sync"
  // ...
}
```

- `madara i18n` sem subcomando é erro de uso (código 64). O `MadaraCommand.usageException` troca a mensagem do `args` por português e usa a ajuda do comando.
- Opções comuns aos filhos (`--project`, `--from`) ficam numa base abstrata (`_I18nSubcommand`).
---

## 4. Nova flag de token

Para um kit usar um token com nome novo (ex.: `--spacing`):

1. **`lib/engine/tokens.dart`:** adicione o nome em `tokenFlags`. A lista alimenta o `CreateOptions.tokens`.
2. **`lib/commands/create_command.dart`:** o laço que cria as flags trata como **cor** todo token que não for `font` nem `radius`. Para um token que não é cor, inclua-o na exclusão e declare a flag à parte:

   ```dart
   for (final color in tokenFlags.where((t) => !{'font', 'radius', 'spacing'}.contains(t))) { ... }
   argParser.addOption('spacing', help: 'Unidade de espaçamento do kit spacing.', valueHelp: 'n');
   ```

3. **No `kit.yaml` do kit:** `spacing: { file: …, placeholder: "8.0", format: number }`.
4. **Formato novo** (além de `color`, `number`, `string`): adicione o valor ao enum `TokenFormat` (`lib/engine/kit.dart`) e o tratamento em `formatTokenValue` (`lib/engine/tokens.dart`), com teste em `test/tokens_test.dart`.
5. Documente a flag no [guia de uso](uso.md#4-comandos-e-flags) e no `doc.md` do kit.

Uma flag passada sem nenhum kit que a use gera só um aviso (`⚠ --spacing ignorada`); isso já é automático.

---

## 5. Nova opção no `create`

O caminho de uma opção é: flag → `CreateOptions` → `KitGenerator`.

1. **Flag** em `CreateCommand` (`argParser.addOption`/`addFlag`).
2. **Campo** em `CreateOptions` (`lib/engine/kit_generator.dart`), preenchido em `CreateCommand.run`.
3. **Uso** em `KitGenerator.create`, respeitando as etapas (veja a [Arquitetura](arquitetura.md#4-o-fluxo-do-create)):
   - perguntas e validações na **etapa 1 (decisões)**, antes de qualquer escrita;
   - escrita na etapa 2; pacotes na 3; README geral e resumo na 4.
4. Se a opção precisa sobreviver entre execuções, adicione um campo a `MadaraState` (leitura em `load`, escrita em `save`), com valor padrão para arquivos antigos.
5. Teste em `test/kit_generator_test.dart`, que monta um `fakeRepo` com kits fictícios.

Exemplo real: `--langs` vai para `CreateOptions.langs`, é validada no `I18nKitHook.check` (etapa 1) e usada no `I18nKitHook.apply` (etapa 2). Quando a opção serve a um kit específico e gera arquivos, prefira um `KitHook` (veja [Criar ou alterar um kit › Geração em código](criar-kit.md#12-geração-em-código-generator)).

---

## 6. Perguntas ao usuário

Use sempre o `Prompter` (`lib/engine/console.dart`):

```dart
final prompter = Prompter(console, yes: options.yes);

final answer = prompter.choose(
  'madara_kit/x/ já existe',
  {'s': 'substituir', 'p': 'pular'},
  defaultKey: 'p',
  flagHint: '--force (substituir) ou --yes (pular)',
);

final text = prompter.ask('Nome da feature',
    defaultValue: 'home', flagHint: 'madara create feature <nome>');
```

Garantias:

- com `--yes`, devolve o padrão sem perguntar;
- sem terminal, ou sem entrada (EOF, `StdinException`), lança `MadaraException('✗ Sem terminal interativo para responder: "…"\n  Use <flagHint>.')`;
- `flagHint` é obrigatório: **toda pergunta precisa de uma flag que a responda**, senão o comando fica inutilizável em CI.

Faça as perguntas **antes** de escrever arquivos.

---

## 7. Processos externos

Use `ctx.processRunner` (`ProcessRunner`), nunca `Process.run` direto:

```dart
final r = await runner.run('flutter', ['pub', 'get'],
    workingDirectory: project.root.path);
if (!r.ok) throw MadaraException('✗ flutter pub get falhou:\n${r.stderr}');
```

- `SystemProcessRunner` usa `runInShell` no Windows, porque `flutter` e `fvm` são `.bat`. Ele devolve o código `127` se o executável não existir, em vez de lançar exceção.
- **Cuidado com o `cmd`:** ele remove `^` e interpreta `<`, `>`, `&` e `|` em argumentos sem aspas. O Dart só põe aspas num argumento que tenha espaço. Veja `PackageInstaller.caretToRange` para o caso do `^`.
- Projetos com fvm: siga `PackageInstaller.command` (`project.usesFvm` → `fvm flutter …`).
- Nos testes, o `FakeRunner` registra as chamadas (`runner.calls`) e simula falhas (`FakeRunner(failing: {'intl'})`).

---

## 8. Escrever fora da `madara_kit/`

Pelos princípios, o madara só escreve fora da `madara_kit/` em dois casos: o `.gitignore` (com confirmação) e o `flutter pub add`. Uma escrita nova fora da pasta (por exemplo, no `pubspec.yaml` ou no `main.dart`) **muda uma decisão do projeto** e precisa de aprovação. A alternativa que respeita os princípios é gerar uma instrução: um trecho no README do kit, ou um arquivo `.md` na `madara_kit/`, como o `PACOTE_<nome>.md`.

Leitura do projeto é livre: pubspec, arquivos existentes, `assets/`.

---

## 9. Testes

Helpers em `test/helpers.dart`:

| Helper | Para quê |
|---|---|
| `tempDir()` | pasta temporária apagada no fim do teste |
| `flutterProject(base, name:, extraDeps:)` | projeto Flutter mínimo (só o pubspec) |
| `writeFile(dir, rel, content)` | cria um arquivo com as pastas |
| `fakeRepo(base, {kit: yaml}, files: {kit: {rel: conteúdo}}, aliases:)` | repositório de kits fictício com versão `9.9.9` |
| `FakeConsole(hasTerminal:, answers:)` | captura `output`/`errors` e responde perguntas em ordem |
| `FakeRunner(failing:)` | registra comandos e simula `flutter pub add` falhando |
| `madaraRoot` | a raiz do repositório (para testes sobre os kits reais) |

Padrões:

- **Unidade do motor** (`kit_generator_test.dart`, `kit_resolver_test.dart`…): chame o motor direto, com `fakeRepo`.
- **Ponta a ponta da CLI** (`cli_test.dart`): `madara([...], cwd:)` e confira o código de saída, a saída e os arquivos.
- Teste os **caminhos de erro** (sem terminal, kit não liberado, entrada inválida) com a mesma atenção do caminho feliz.
- Nenhum teste pode chamar o `flutter` real nem depender de rede.

---

## 10. Versão e release

O madara segue [SemVer](https://semver.org/lang/pt-BR/). A versão fica no `pubspec.yaml` e aparece no `madara --version`, no `madara.yaml` e nos READMEs gerados.

| Mudança | Versão |
|---|---|
| Kit novo liberado, flag nova, comando novo | MINOR (`1.1.0`) |
| Correção sem mudar o comportamento esperado | PATCH (`1.0.1`) |
| Flag ou comando removido, layout gerado mudou de caminho | MAJOR (`2.0.0`) |

Passos:

1. Atualize `version:` no `pubspec.yaml`.
2. Mova as entradas de "Não lançado" para a nova versão no [CHANGELOG](../CHANGELOG.md).
3. Commit, PR e merge na `main` com o CI verde.
4. Tag e push:

   ```
   git tag v1.1.0
   git push origin v1.1.0
   ```

Quem instala por git fixa a versão com `--git-ref v1.1.0`.

---

## 11. Extensões já planejadas

| Item | Onde encaixar |
|---|---|
| Kit `arch` (fase 8) | `kits/arch/` com `state_variants: true` (as três gerências, como os stores da fase 7) e `requires` conforme o que a arquitetura usar (`preferences`, `theme`, `i18n`) |
| `madara create feature <nome>` (fase 8) | o `create` recebe kits como argumentos soltos, então `feature` precisa ser tratado no `CreateCommand.run` quando `rest.first == 'feature'`. Ele gera `madara_kit/feature_<nome>/lib/features/<nome>/{domain,data,presentation}` conforme `--state` |
| Remover `lib/templates/` e `state_management_type.dart` | junto com o kit `arch` (fase 8) |
