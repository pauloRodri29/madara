# Criar ou alterar um kit

Um kit é uma pasta em `kits/<kit>/` com código Flutter de verdade, um manifesto (`kit.yaml`) e uma documentação (`doc.md`). Não é preciso mexer no código Dart do madara para criar um kit: o `create`, o `kits`, a resolução de dependências, os pacotes e os READMEs funcionam sozinhos a partir desses arquivos.

- [1. Anatomia de um kit](#1-anatomia-de-um-kit)
- [2. Passo a passo: um kit novo](#2-passo-a-passo-um-kit-novo)
- [3. Regras do código de um kit](#3-regras-do-código-de-um-kit)
- [4. Referência do `kit.yaml`](#4-referência-do-kityaml)
- [5. Tokens (personalização por flag)](#5-tokens-personalização-por-flag)
- [6. Variantes de gerência de estado](#6-variantes-de-gerência-de-estado)
- [7. Pacotes](#7-pacotes)
- [8. O `doc.md`](#8-o-docmd)
- [9. Liberar o kit](#9-liberar-o-kit)
- [10. Alterar um kit existente](#10-alterar-um-kit-existente)
- [11. Atalhos](#11-atalhos)
- [12. Geração em código (`generator`)](#12-geração-em-código-generator)

---

## 1. Anatomia de um kit

```
kits/spacing/
  kit.yaml                         manifesto: nome, status, dependências, pacotes, tokens
  doc.md                           vira madara_kit/spacing/README.md (seções 1 a 5)
  files/                           copiado para madara_kit/spacing/ como está
    lib/core/spacing/app_spacing.dart
    lib/core/spacing/spacing.dart        barrel
    test/core/spacing/app_spacing_test.dart
  variants/                        só se state_variants: true
    mobx/lib/core/spacing/spacing_store.dart
    getx/lib/core/spacing/spacing_store.dart
    none/lib/core/spacing/spacing_store.dart
```

O caminho dentro de `files/` é o caminho final no app: `files/lib/core/spacing/x.dart` vai para `madara_kit/spacing/lib/core/spacing/x.dart`, e o dev cola em `lib/core/spacing/x.dart`.

---

## 2. Passo a passo: um kit novo

Exemplo: um kit `spacing` com espaçamentos padronizados.

### 2.1 Crie o manifesto como "esperando"

`kits/spacing/kit.yaml`:

```yaml
name: spacing
description: "AppSpacing: espaçamentos padronizados (xs a xl) e gaps"
status: waiting
phase: 6
requires: []
packages: {}
dev_packages: {}
state_variants: false
tokens:
  spacing: { file: lib/core/spacing/app_spacing.dart, placeholder: "8.0", format: number }
```

Enquanto estiver `waiting`, o `madara kits` mostra o kit como "esperando", e o `create` o recusa, com código 1 e sem gerar nada.

### 2.2 Escreva os arquivos em `files/`

`kits/spacing/files/lib/core/spacing/app_spacing.dart`:

```dart
import 'package:flutter/widgets.dart';

/// Espaçamentos do app. Base em [unit]; os demais são múltiplos.
abstract final class AppSpacing {
  /// Unidade base (token --spacing).
  static const double unit = 8.0;

  static const double xs = unit / 2;
  static const double sm = unit;
  static const double md = unit * 2;
  static const double lg = unit * 3;
  static const double xl = unit * 4;

  static const gapSm = SizedBox(width: sm, height: sm);
  static const gapMd = SizedBox(width: md, height: md);
}
```

`kits/spacing/files/lib/core/spacing/spacing.dart` (barrel):

```dart
library;

export 'app_spacing.dart';
```

`kits/spacing/files/test/core/spacing/app_spacing_test.dart`:

```dart
// Testes colados em test/core/spacing/: importam o kit por caminho relativo,
// sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import '../../../lib/core/spacing/spacing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('múltiplos da unidade', () {
    expect(AppSpacing.md, AppSpacing.unit * 2);
  });
}
```

O placeholder do token (`8.0`) aparece **uma única vez** no arquivo declarado. É por isso que `xs` usa `unit / 2`, e não `4.0` escrito à mão.

### 2.3 Escreva o `doc.md`

Siga o modelo da [seção 8](#8-o-docmd).

### 2.4 Teste

```
dart test                       # inclui validações sobre TODOS os kits do repositório
```

Os testes de `test/tokens_test.dart` falham se:

- um token aponta para um arquivo inexistente, ou o placeholder não aparece exatamente uma vez;
- um kit liberado não tem `doc.md` ou `files/`;
- um `requires` ou atalho cita um kit que não existe;
- um arquivo de kit contém `apiKey`, `https://`, `allinsys` ou `amorimpcp`;
- um arquivo de kit importa `package:` que não seja `flutter/` ou `flutter_test/`.

### 2.5 Libere

Mude para `status: released` e rode:

```
bash tool/check_kits.sh none        # e mobx / getx se o kit tiver variantes
```

Se o script passar (`flutter analyze` sem problemas e `flutter test` verde), o kit está pronto. Veja o [checklist completo](#9-liberar-o-kit).

### 2.6 Experimente como usuário

```
cd C:\dev\algum_app_flutter
dart run C:\caminho\do\madara\bin\madara.dart create spacing --spacing 4
```

---

## 3. Regras do código de um kit

1. **Imports relativos** entre arquivos do kit e para outros kits (`import '../theme/app_colors.dart'`). Nunca `package:<nome_do_app>/...`.
2. **Só `package:flutter/...`, `package:flutter_test/...` e os pacotes declarados no `kit.yaml`.** Um import de pacote que não está em `packages` quebra no app do usuário.
3. **Layout fixo do madara:** tudo em `lib/core/<área>/` (ou `lib/features/` para a arquitetura). Veja o layout no [guia de uso](uso.md#3-o-que-é-gerado). Não use o layout do projeto de origem.
4. **Dependência de outro kit = `requires`.** Se `button` importa `../theme/app_colors.dart`, então `colors` precisa estar no `requires` de `button`. Um arquivo nunca é duplicado entre kits.
5. **Sem dependências do app de origem.** Logger próprio, constantes globais, serviços de navegação e traduções do app saem e viram parâmetros, `BuildContext` ou `debugPrint`.
6. **Sem segredos.** Nenhuma chave, URL de API, hash ou nome de cliente.
7. **Testes** em `files/test/core/<área>/`, com imports relativos e a linha `// ignore_for_file: avoid_relative_lib_imports`.
8. **Barrel** (`<área>.dart`) exportando tudo o que é público, para o dev importar um arquivo só.
9. **`flutter_lints` limpo:** o `check_kits.sh` roda `flutter analyze`, que falha até com avisos do tipo `info`.

---

## 4. Referência do `kit.yaml`

| Campo | Tipo | Padrão | Efeito |
|---|---|---|---|
| `name` | texto | **obrigatório** | igual ao nome da pasta; nome usado no `create` |
| `description` | texto | `""` | uma linha; aparece no `kits` e no README geral. Use aspas se tiver `:` |
| `status` | `released` \| `waiting` | `waiting` | só `released` pode ser gerado |
| `phase` | número | — | fase do roteiro, mostrada enquanto `waiting` |
| `requires` | lista | `[]` | kits que vêm antes (dependências transitivas são resolvidas) |
| `packages` | mapa `{pacote: versão}` | `{}` | `flutter pub add "pacote:versão"` |
| `dev_packages` | mapa | `{}` | `flutter pub add --dev` |
| `state_variants` | bool | `false` | copia também `variants/<state>/` e exige gerência de estado |
| `packages_by_state` | mapa `{mobx\|getx\|none: {packages, dev_packages}}` | `{}` | pacotes extras conforme `--state`; também exige gerência de estado |
| `tokens` | mapa `{flag: {file, placeholder, format}}` | `{}` | seção 5 |
| `generator` | nome | — | passo extra de geração em código (seção 12); hoje só `i18n` |

Um manifesto inválido (YAML quebrado, `name` diferente da pasta, `status` desconhecido, token sem `file`, `generator` desconhecido) faz **qualquer** comando sair com `✗ kits/<kit>/kit.yaml inválido: … (erro de desenvolvimento do madara)`.

---

## 5. Tokens (personalização por flag)

Um token troca **um valor exato** num arquivo do kit pelo valor de uma flag. É a única coisa gerada dinamicamente.

```yaml
tokens:
  primary: { file: lib/core/theme/app_colors.dart, placeholder: "0xFF0B6BCB", format: color }
```

| `format` | Flag recebe | Vai para o arquivo |
|---|---|---|
| `color` | `"#02A2FF"` | `0xFF02A2FF` |
| `number` | `12` ou `12.5` | `12` ou `12.5` (inteiro sai sem casas) |
| `string` (padrão) | `Inter` | `Inter` (sem espaços nas pontas; aspas, `\` e `$` são recusados, porque o valor entra numa string Dart) |

Regras:

- O placeholder tem de aparecer **exatamente uma vez** no arquivo. Zero ou duas vezes é erro (no `dart test` e no `create`). Derive os outros valores do token (`static const double sm = unit / 2;`) em vez de repetir o número.
- Sem a flag, o placeholder fica: ele **é** o valor padrão.
- Um valor inválido é erro antes de escrever qualquer kit.
- A flag precisa existir na CLI. As flags aceitas hoje são `primary`, `info`, `success`, `confirmed`, `warning`, `danger`, `critical`, `font` e `radius`. Para um token com nome novo (como o `spacing` do exemplo), adicione a flag seguindo [Estender a CLI › Nova flag de token](estender-cli.md#4-nova-flag-de-token).
- Documente cada token na seção 4 do `doc.md`.

---

## 6. Variantes de gerência de estado

Só para kits que guardam estado (stores de preferência, tema, idioma, fonte) e para a arquitetura. **Componentes visuais não têm variantes.**

```yaml
state_variants: true
packages_by_state:
  mobx: { packages: { mobx: ^2.3.0, flutter_mobx: ^2.2.0 }, dev_packages: { build_runner: ^2.4.0, mobx_codegen: ^2.6.0 } }
  getx: { packages: { get: ^4.6.0 } }
  none: {}
```

```
files/lib/core/theme/app_theme.dart                 comum às três
variants/mobx/lib/core/theme/theme_store.dart       Store com @observable
variants/getx/lib/core/theme/theme_store.dart       GetxController
variants/none/lib/core/theme/theme_store.dart       ChangeNotifier
```

- `files/` é copiado primeiro; depois `variants/<state>/` por cima. Um arquivo com o mesmo caminho é **substituído** pela variante.
- Use o **mesmo caminho e a mesma API pública** nas três variantes, para que o resto do kit não precise saber qual está em uso. Os stores da fase 7 seguem o mesmo molde: `XStore(AppPreferences prefs)`, getters para o valor e `Future<void> change(...)` que troca e salva.
- **MobX:** não inclua os `.g.dart`. O README geral orienta `dart run build_runner build -d`, e o `check_kits.sh mobx` roda o mesmo passo.
- Teste as três: `bash tool/check_kits.sh mobx`, `getx` e `none` (o CI roda a matriz `[mobx, getx, none]`). O teste do kit fica em `files/test/` e usa só a API comum, então vale para as três.
- Kit com `state_variants: true` precisa ter as três pastas (há teste).
- No `doc.md`, o que só vale para uma gerência vai num bloco `<!-- state:mobx -->` … `<!-- /state -->` (aceita várias: `<!-- state:getx,none -->`). O README gerado mantém só os blocos da gerência escolhida; sem gerência, mantém todos.

| Opção | Store | Injeção | Pacotes |
|---|---|---|---|
| MobX | `Store` com `@observable` + `build_runner` | `get_it` | `mobx`, `flutter_mobx`, `get_it`; dev: `build_runner`, `mobx_codegen` |
| GetX | `GetxController` + `Obx` | `Get.put` / `Bindings` | `get` |
| Nenhuma | `ChangeNotifier` + `ListenableBuilder` | construtor / fábricas | — |

---

## 7. Pacotes

- Fixe a versão com `^` (ex.: `easy_localization: ^3.0.8`). No Windows o madara converte para a faixa equivalente.
- Declare **só** o que o código do kit importa. Pacotes de outros kits vêm pelo `requires`.
- Preferências: sempre Hive, pelo kit `preferences` (`hive_ce`, o fork mantido). Um kit que guarda algo requer `preferences` e registra a chave no `AppPrefKeys`.
- Pacote só de teste ou geração de código vai em `dev_packages`.

---

## 8. O `doc.md`

O `doc.md` vira o `madara_kit/<kit>/README.md`. Escreva as seções 1 a 5; a **seção 6** (arquivos, pacotes, dependências e versão do madara) é **gerada** e anexada pelo madara.

Modelo:

````markdown
# Kit <nome>

## 1. O que é

Uma frase.

## 2. Copiar e colar

| De | Para |
|---|---|
| `<kit>/lib/core/<área>/` | `lib/core/<área>/` |
| `<kit>/test/core/<área>/` | `test/core/<área>/` |

- Kits que precisam estar colados antes: …
- Ajuste no `main.dart` ou no `pubspec.yaml`, se houver (ex.: trecho `flutter: assets:`).

## 3. Como usar

```dart
// exemplos curtos e copiáveis
```

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/<área>/x.dart` | `unit` (flag `--x`) | … |

## 5. Por sua conta (estrutura)

Arquivos de estrutura. Mudanças neles são do seu projeto: o madara não acompanha nem atualiza código já colado.
````

Escreva para o dev que vai colar: o caminho exato, os passos extras e um exemplo que compile.

---

## 9. Liberar o kit

Checklist antes de `status: released`:

- [ ] Imports relativos; nenhum `package:` que não seja `flutter`, `flutter_test` ou um pacote declarado.
- [ ] Nenhum segredo, URL ou nome do projeto de origem (o `dart test` confere).
- [ ] `requires` completo (todo import de outro kit tem o kit correspondente).
- [ ] Tokens com placeholder único e documentados no `doc.md`.
- [ ] `doc.md` com as seções 1 a 5.
- [ ] Testes do kit em `files/test/`.
- [ ] `dart test` verde.
- [ ] `bash tool/check_kits.sh <state>` verde em todas as variantes.
- [ ] Linha no [CHANGELOG](../CHANGELOG.md) e no catálogo do [README](../README.md#kits).

---

## 10. Alterar um kit existente

- **Mudou código ou testes do kit:** rode `dart test` e `bash tool/check_kits.sh`. Quem já colou não recebe a mudança automaticamente (é a decisão 9); registre no CHANGELOG o que mudou, para quem quiser gerar de novo e comparar.
- **Mudou um caminho de arquivo:** atualize os `file:` dos tokens, o `doc.md` e os imports de outros kits que apontavam para ele.
- **Novo `requires`:** confira se não cria ciclo (o `dart test` e o `create` acusam `Ciclo entre kits: a → b → a`).
- **Despublicar:** volte para `status: waiting`. O kit some dos padrões e o `create` passa a recusá-lo.
- **Renomear:** renomeie a pasta **e** o `name:`, e atualize `requires`, `aliases.yaml`, o README e o CHANGELOG.

---

## 11. Atalhos

`kits/aliases.yaml` define nomes que viram vários kits:

```yaml
ui: [colors, text, motion, button, card, modal]
```

`madara create ui` equivale a `madara create colors text motion button card modal`. Repetidos são removidos e a ordem final continua sendo a das dependências. Um atalho com um kit não liberado faz o `create` recusar o atalho inteiro.

---

## 12. Geração em código (`generator`)

Quando um kit depende de uma opção que não é um valor só (ex.: `--langs` gera um JSON por idioma e as linhas de um enum), o token não basta. Para isso existe o `generator:` no `kit.yaml`, que aponta para um `KitHook` em `lib/engine/kit_hooks.dart`:

```dart
abstract class KitHook {
  void check(CreateOptions o);                       // etapa de decisões: valida, lança MadaraException
  List<String> apply(Directory dest, CreateOptions o); // depois de copiar files/ e a variante, antes dos tokens
  String doc(String doc, CreateOptions o) => doc;   // ajusta o doc.md antes de virar README (opcional)
}

const kitHooks = <String, KitHook>{
  'i18n': I18nKitHook(),
  'feature': FeatureKitHook(),
};
```

- `check` roda antes de qualquer escrita: um valor inválido não deixa nada pela metade.
- `apply` recebe `madara_kit/<kit>/` já com os arquivos copiados e pode reescrevê-los, criar ou apagar arquivos. Os avisos que ele devolve aparecem no terminal e numa seção "Avisos da geração" do README do kit.
- **Os arquivos em `files/` continuam sendo o resultado padrão.** No i18n, eles são a saída do gerador com `pt-BR,en-US`, e um teste (`i18n_test.dart`) confere isso. Assim o kit continua legível e testável no `check_kits.sh` como qualquer outro.
- `doc` reescreve o `doc.md` antes do filtro dos blocos de gerência. O `FeatureKitHook` usa para trocar o nome no README.
- Use com moderação: cada gerador é código do madara para manter. Se um token resolve, use token.

Os dois geradores atuais:

- **`i18n`** (`I18nKitHook`): `--langs` gera um JSON por idioma, o enum `AppLanguage` e o `AppTranslations`.
- **`feature`** (`FeatureKitHook`): usado só pelo `madara create feature <nome>`, sobre o modelo em `kits/arch/feature/`. O modelo é uma feature chamada `sample_item`, escrita só nas cinco formas `SampleItem`, `sampleItem`, `sample_item`, `sample-item` e `Sample item`. O gerador troca todas pelo nome pedido, em caminhos, conteúdo e README. Ao mexer no modelo, use só essas formas: o `feature_test.dart` barra qualquer outro "sample".

Para um gerador novo: estenda o `KitHook`, registre no `kitHooks`, ponha `generator: <nome>` no `kit.yaml` e cubra `check`, `apply` e "arquivos do kit = saída padrão" em testes.
