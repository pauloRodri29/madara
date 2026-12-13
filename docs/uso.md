# Guia de uso

Como usar o madara num projeto Flutter, do primeiro comando até o código colado.

- [1. Antes de começar](#1-antes-de-começar)
- [2. O fluxo em 4 passos](#2-o-fluxo-em-4-passos)
- [3. O que é gerado](#3-o-que-é-gerado)
- [4. Comandos e flags](#4-comandos-e-flags)
- [5. Perguntas e respostas automáticas](#5-perguntas-e-respostas-automáticas)
- [6. Pacotes](#6-pacotes)
- [7. Gerar de novo, atualizar e conflitos](#7-gerar-de-novo-atualizar-e-conflitos)
- [8. Uso em CI e scripts](#8-uso-em-ci-e-scripts)
- [9. Problemas comuns](#9-problemas-comuns)

---

## 1. Antes de começar

**Instale uma vez** (veja o [README](../README.md#instalar)):

```
dart pub global activate --source path <pasta do madara>
```

**Atualizar:** com `--source path`, basta `git pull` na pasta do madara (os kits são lidos de lá a cada comando). Se mudou o código Dart do madara, rode o `activate` de novo. Com `--source git`, rode o `activate` com a nova `--git-ref`.

**Confira:** `madara --version` e `madara kits`.

**O que o madara é e não é:**

- É um gerador de código para **copiar e colar**. Ele não é um pacote do pubspec nem dependência do app.
- Nunca escreve na `lib/` do projeto. Fora da `madara_kit/`, ele só toca em duas coisas: o `.gitignore`, se você aceitar, e o `pubspec.yaml`, via `flutter pub add`.
- Depois de colado, o código é seu: o madara não acompanha, não atualiza e não sobrescreve.

---

## 2. O fluxo em 4 passos

```
cd C:\dev\meu_app            # 1. vá para a RAIZ do projeto Flutter
madara create motion          # 2. gere os kits
                              # 3. leia madara_kit/README.md e cole na ordem indicada
flutter analyze && flutter test   # 4. confira
```

**Passo 1: a pasta certa.** O madara usa a pasta atual como projeto e **não sobe pastas**. Rodar de dentro de `lib/` é erro. Alternativa: `madara create motion --project C:\dev\meu_app`.

**Passo 2: gerar.** O madara resolve as dependências entre kits (pedir `card` traz `colors` e `motion` junto), copia tudo para `madara_kit/`, tenta instalar os pacotes que os kits usam e escreve os READMEs.

**Passo 3: colar.** Para cada kit, na ordem do README geral, copie as pastas `lib/`, `test/` e `assets/` de `madara_kit/<kit>/` para a raiz do projeto. Elas espelham a estrutura do app:

```
madara_kit/motion/lib/core/motion/app_motion.dart  →  lib/core/motion/app_motion.dart
madara_kit/motion/test/core/motion/...             →  test/core/motion/...
```

No Windows (PowerShell), da raiz do projeto:

```powershell
Copy-Item -Recurse -Force madara_kit\motion\lib\* lib\
Copy-Item -Recurse -Force madara_kit\motion\test\* test\
```

No bash:

```bash
cp -r madara_kit/motion/lib/. lib/ && cp -r madara_kit/motion/test/. test/
```

Antes de colar, veja a seção **"Já no projeto"** do README geral: ela lista os arquivos que já existem no seu projeto com o mesmo caminho e seriam sobrescritos.

**Passo 4: conferir.** `flutter analyze` e `flutter test`. Os testes do kit vêm junto e importam o kit por caminho relativo, então funcionam com qualquer nome de pacote.

Depois de colar, pode apagar a `madara_kit/` (ela já entra no `.gitignore`).

---

## 3. O que é gerado

```
<projeto>/madara_kit/
  README.md          índice, ORDEM DE COLAGEM, gerência de estado, pacotes pendentes,
                     passo do build_runner (MobX), arquivos "já no projeto"
  analysis_options.yaml  tira a madara_kit/ do flutter analyze do projeto (os testes de um
                     kit só compilam depois de colar os kits que ele requer)
  madara.yaml        estado da pasta: kits gerados, versão do madara, gerência de estado,
                     pacotes pendentes (lido por status/deps; não edite)
  PACOTE_<nome>.md   só se um pacote não instalou: comando exato, trecho do pubspec, erro
  <kit>/
    README.md        o que é, como colar, como usar, o que é seguro ajustar, arquivos e pacotes
    lib/...          espelha a lib/ do app
    test/...         testes do kit (quando houver)
    assets/...       quando o kit tiver (ex.: traduções do i18n)
```

O layout dentro da `lib/` é o do madara, igual para todos os kits:

```
lib/
  main.dart  app.dart          (arch)
  core/
    theme/  font/  text/  motion/  components/  localization/
    preferences/  config/  errors/  network/  di/  routes/
  features/<feature>/ domain/ data/ presentation/
```

O README de cada kit tem sempre as mesmas seções:

1. **O que é.**
2. **Copiar e colar:** de onde, para onde e quais kits precisam estar colados antes.
3. **Como usar:** exemplos curtos.
4. **Ajuste seguro (tokens):** valores que você pode mudar para adaptar o estilo, com o efeito de cada um.
5. **Por sua conta (estrutura):** arquivos de estrutura.
6. **Arquivos criados, pacotes e versão do madara.**

---

## 4. Comandos e flags

### `madara create <kits…>`

```
madara create motion
madara create ui --primary "#02A2FF"        # atalho ui = colors text motion button card modal
madara create i18n theme --state mobx --langs pt-BR,en-US
madara create arch --state none
madara create font --state none --font Inter
```

| Flag | Efeito |
|---|---|
| `--project <caminho>` | projeto alvo; sem ela, a pasta atual |
| `--state mobx\|getx\|none` | gerência de estado dos kits que têm variantes (`theme`, `font`, `i18n`, `arch`). Sem a flag, o madara sugere a gerência já gravada no `madara_kit/madara.yaml` ou, sem ela, a do pubspec (`mobx` → MobX, `get` → GetX, senão nenhuma) e pede confirmação. Kits sem variantes ignoram |
| `--yes`, `-y` | aceita o padrão de toda pergunta (veja a seção 5) |
| `--force` | substitui kits que já estão na `madara_kit/` sem perguntar |
| `--no-install` | não roda `flutter pub add`; só gera os `PACOTE_<nome>.md` |
| `--primary`, `--info`, `--success`, `--confirmed`, `--warning`, `--danger`, `--critical` `"#RRGGBB"` | cores do kit `colors` |
| `--font <família>` | família de fonte do kit `font` |
| `--radius <n>` | raio base do kit `colors` |
| `--langs pt-BR,en-US` | idiomas do kit `i18n`; o primeiro é o padrão |

Uma flag de token sem o kit correspondente (ex.: `--primary` sem `colors`) só gera um aviso. Um valor inválido (cor fora de `"#RRGGBB"`, idioma fora de `idioma-PAÍS`, fonte com aspas) é erro antes de gerar qualquer coisa.

Sem kits (`madara create`), o madara pergunta quais gerar. O padrão é gerar todos os liberados.

**Kit não liberado:** pedir um kit que ainda está "esperando", direto ou como dependência de outro, é erro. Nada é gerado, e a mensagem diz quais estão liberados.

### `madara create feature <nome>`

```
madara create feature pedidos
madara create feature order_item --state getx --yes
```

Gera uma feature nova na estrutura do `arch`, em `madara_kit/feature_<nome>/`:

```
lib/features/<nome>/
  domain/        entidade, contrato do repositório, caso de uso (lista)
  data/          model (fromJson/toJson), datasource remoto (dio) e fake, repositório
  presentation/  controller/store da gerência, página, widget de lista
  <nome>_module.dart
test/features/<nome>/  testes do domínio e da página
```

- **Nome:** aceita `order_item`, `orderItem`, `OrderItem` ou `order-item` (todos viram `order_item` nos arquivos, `OrderItem` nas classes e `/order-item` na rota). Precisa começar com letra; palavras reservadas do Dart e `core`/`features` são recusadas.
- **Requer o `arch` colado:** a feature usa `ApiClient`, `Failure`/`guard` e o `Either` do `lib/core/`.
- **Gerência:** `--state`, ou a gravada no `madara.yaml` pelo `create arch`. Use a mesma do `arch`.
- **Registro:** o README da feature mostra as linhas para pôr na injeção e nas rotas. O madara não edita os seus arquivos.
- Aceita `--project`, `--yes`, `--force` e `--no-install`. Os pacotes são os do `arch`.

### Gerência de estado

Os kits `theme`, `font` e `i18n` têm um store (tema, fonte e idioma escolhidos, salvos nas preferências) em três versões, e o `arch` tem injeção, rotas e controllers nas mesmas três (tabela abaixo). O `--state` escolhe qual vem na `madara_kit/`, e o README do kit mostra só o exemplo dela:

| `--state` | Store | Na tela | Pacotes |
|---|---|---|---|
| `none` | `ChangeNotifier` | `ListenableBuilder` | nenhum |
| `getx` | `GetxController` com `.obs` | `Obx` | `get` |
| `mobx` | `Store` com `@observable`/`@action` | `Observer` | `mobx`, `flutter_mobx`; dev: `build_runner`, `mobx_codegen` |

A API é a mesma nas três (`ThemeStore(prefs)`, `.mode`, `.themeMode`, `change(...)`), então trocar de gerência depois é trocar só o arquivo do store e o widget que escuta.

Com **MobX**, os `.g.dart` não vêm no kit: depois de colar, rode `dart run build_runner build -d`.

No `arch`, cada gerência muda injeção, rotas e controllers:

| `--state` | Injeção | Rotas | Controller da feature |
|---|---|---|---|
| `none` | `AppDependencies` (classe com os módulos, passada ao `App`) | go_router (`buildRouter`) | `ChangeNotifier` |
| `getx` | `Bindings` (`InitialBinding` e um por página) | `GetPage` (`AppPages`) | `GetxController` |
| `mobx` | get_it (`setupInjection`) | go_router | `Store` |

O `arch` traz `main.dart`, `app.dart` e `test/widget_test.dart`: colados, substituem os do `flutter create`. Sem `--dart-define=API_URL=…`, os datasources são fakes (login aceita qualquer e-mail válido com senha de 4+ caracteres), então o app roda sem servidor.

### Idiomas (`--langs`)

`--langs pt-BR,en-US,es-ES` gera um JSON por idioma e as linhas do `AppLanguage`; o **primeiro** é o idioma padrão (inicial e reserva). Sem a flag: `pt-BR,en-US`.

- Formato `idioma-PAÍS` (`pt_br` também vale).
- Nome e bandeira vêm de uma tabela interna (pt-BR, pt-PT, en-US, en-GB, es-ES, es-MX, fr-FR, de-DE, it-IT, ja-JP, zh-CN, ko-KR). Fora dela, o nome é o código, a bandeira é 🌐 e os textos vêm com `TODO:`; o terminal e o README do kit avisam.

### Fonte (`--font`)

`--font Inter` grava a família no `AppFont` (`appFontFamily`). O madara **não** traz os arquivos da fonte: coloque os `.ttf` em `assets/fonts/` e declare a família no `pubspec.yaml` (o README do kit `font` tem o trecho). Sem a flag, a família é `Roboto` (a padrão do Material).

### `madara kits`

Lista todos os kits: status (liberado ou esperando, com a fase), descrição, dependências, pacotes e atalhos.

### `madara status [--project]`

Mostra os kits na `madara_kit/` com a versão do madara e a data em que foram gerados, a gerência de estado e os pacotes pendentes.

### `madara deps [--project]`

Tenta de novo cada pacote pendente. Os que instalarem saem do `madara.yaml` e têm o `PACOTE_<nome>.md` apagado. Sai com código 1 se ainda sobrar algum.

### `madara i18n add-lang <idioma> [--project] [--from]`

Prepara um idioma novo sem tocar no projeto:

```
madara i18n add-lang es-ES
```

1. Lê o JSON do idioma padrão em `assets/translations/` do projeto (ou o da `madara_kit/i18n/`, se o projeto ainda não tiver).
2. Gera `madara_kit/i18n/assets/translations/es-ES.json` com as mesmas chaves. Os valores vêm como `TODO: <texto do padrão>`; as chaves iniciais (`common.confirm`, `cancel`, `close`) já vêm traduzidas para os idiomas da tabela.
3. Imprime a linha para colar no `AppLanguage`.

O idioma padrão é o `fallback` do `AppLanguage` do projeto; `--from pt-BR` escolhe outro. Idioma que o projeto já tem é erro.

### `madara i18n sync [--project] [--from]`

Depois de mudar os JSONs de `assets/translations/`:

```
madara i18n sync
```

Gera `madara_kit/i18n/lib/core/localization/app_translations.dart` com um acessor por chave do JSON padrão (texto vira getter, `{nome}` vira parâmetro, objeto `one`/`other` vira plural) e avisa das chaves que faltam ou sobram em cada idioma. Substitua o arquivo do projeto pelo gerado.

### Códigos de saída

| Código | Quando |
|---|---|
| `0` | sucesso |
| `1` | erro esperado: não é projeto Flutter, kit não liberado, pergunta sem terminal, pacote ainda pendente (`deps`) |
| `64` | erro de uso: flag desconhecida, valor inválido (ex.: `--state riverpod`) |

---

## 5. Perguntas e respostas automáticas

O `create` pode perguntar:

| Pergunta | Padrão | Flag que responde |
|---|---|---|
| Quais kits? (sem kits no comando) | todos os liberados | passe os kits, ou `--yes` |
| Gerência de estado? (só se algum kit tiver variantes) | a sugerida pelo pubspec | `--state`, ou `--yes` |
| `madara_kit/<kit>/` já existe: substituir ou pular? | pular | `--force` (substituir), `--yes` (pular) |
| Adicionar `madara_kit/` ao `.gitignore`? | sim | `--yes` |

- Se você responder **não** ao `.gitignore`, o madara guarda a resposta no `madara.yaml` e não pergunta de novo.
- **Sem terminal interativo** (CI, pipe, alguns shells no Windows), qualquer pergunta sem flag é **erro com código 1**, e a mensagem diz qual flag usar. O madara nunca fica esperando uma resposta que não vai chegar.
- Todas as decisões são tomadas **antes** de escrever qualquer arquivo: se uma pergunta falhar, nada é gerado pela metade.

---

## 6. Pacotes

Cada kit declara os pacotes de que precisa, com versão fixada. No `create`:

1. Os pacotes que já estão no `pubspec.yaml` (em `dependencies` ou `dev_dependencies`) são pulados.
2. Para cada um dos outros, o madara roda `flutter pub add "<pacote>:<versão>"` (com `--dev` quando é de desenvolvimento) na raiz do projeto.
   - Se o projeto usa **fvm** (`.fvmrc` ou `.fvm/`), o comando passa a ser `fvm flutter pub add`.
   - No **Windows** a versão vai como faixa equivalente: `^3.0.7` vira `>=3.0.7 <4.0.0`, porque o `cmd` remove o `^`. O efeito no pubspec é o mesmo.
3. Se falhar (sem internet, conflito de versões, Flutter fora do PATH) ou com `--no-install`, o madara cria `madara_kit/PACOTE_<nome>.md` com o comando exato, o trecho do pubspec e o erro.

Para resolver: instale à mão seguindo o `PACOTE_<nome>.md` (ou corrija a causa) e rode `madara deps`.

Com **MobX**, depois de colar os kits, gere o código: `dart run build_runner build -d`. O README geral lembra quando for o caso.

---

## 7. Gerar de novo, atualizar e conflitos

- **Gerar o mesmo kit de novo:** o madara pergunta se substitui ou pula a pasta da `madara_kit/`. O seu projeto não é tocado de qualquer forma.
- **Kit novo de uma versão nova do madara:** atualize o madara e rode `madara create <kit>`. O README geral junta os kits gerados antes com o novo e recalcula a ordem de colagem.
- **Atualizar código já colado:** o madara não faz isso. Gere o kit de novo e compare a `madara_kit/<kit>/` com o seu projeto (a seção "Já no projeto" lista os arquivos). Mantenha as mudanças que você fez.
- **Arquivo com o mesmo caminho no projeto:** isso não bloqueia a geração. O arquivo aparece no README geral em "Já no projeto: conferir antes de colar".

---

## 8. Uso em CI e scripts

Use sempre `--yes`. Use `--no-install` se o próprio script for instalar os pacotes:

```bash
madara create motion --yes --no-install --project ./app
for kit in motion; do
  cp -r app/madara_kit/$kit/lib/. app/lib/
  [ -d app/madara_kit/$kit/test ] && cp -r app/madara_kit/$kit/test/. app/test/
done
```

O script [`tool/check_kits.sh`](../tool/check_kits.sh) do repositório é um exemplo completo: gera, cola, instala os pacotes pendentes e roda `flutter analyze` + `flutter test`.

---

## 9. Problemas comuns

| Sintoma | Causa e solução |
|---|---|
| `✗ … não é um projeto Flutter` | Você não está na raiz do projeto, ou o `pubspec.yaml` não tem `flutter: sdk: flutter`. Rode `cd` para a raiz ou use `--project`. |
| `✗ Sem terminal interativo para responder: …` | O shell não aceita entrada (CI, pipe, Git Bash em alguns casos). Use a flag indicada na mensagem (`--yes`, `--force`, `--state`). |
| `✗ Kits não liberados: …` | O kit (ou uma dependência dele) ainda não está pronto nesta versão. Veja `madara kits`. |
| `✗ Kit desconhecido: …` | Nome errado. Veja `madara kits`. |
| `PACOTE_<nome>.md` foi criado | O `flutter pub add` falhou. Leia o erro no arquivo, resolva e rode `madara deps`. |
| `madara: command not found` | A pasta de executáveis do pub não está no PATH. Veja o [README](../README.md#instalar) ou use `dart pub global run madara`. |
| `✗ Não foi possível localizar a instalação do madara` | A instalação global quebrou (pasta movida ou apagada). Rode o `dart pub global activate` de novo. |
| Testes colados falham com import | Os testes do kit esperam `test/core/<kit>/` e `lib/core/<kit>/`. Cole respeitando os caminhos. |
| `Target of URI hasn't been generated: '….g.dart'` | Gerência MobX: rode `dart run build_runner build -d` depois de colar. |
| O texto aparece como a chave (`common.confirm`) | Os JSONs não estão no `pubspec.yaml` (`flutter: assets: - assets/translations/`), ou falta a chave no JSON do idioma atual. |
| A fonte não muda | A família do `AppFont` não está declarada no `pubspec.yaml` (ou o nome é diferente). Veja o README do kit `font`. |
| `flutter analyze` acusa erros dentro da `madara_kit/` | A pasta foi gerada por uma versão anterior à 1.2.0, sem o `analysis_options.yaml`. Gere de novo (`--force`) ou apague a `madara_kit/` depois de colar. |
| Feature colada com imports de `core/errors` ou `core/network` quebrados | A feature usa o núcleo do `arch`. Gere e cole o `arch` antes da primeira feature. |
| Rota da feature não abre (`no routes for location`, `Route not found`) | Faltou registrar a página no router (`app_router.dart` ou `app_pages.dart`). O README da feature tem a linha. |
