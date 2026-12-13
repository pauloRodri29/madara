# Histórico de versões

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/); versões em [SemVer](https://semver.org/lang/pt-BR/). Tags: `vX.Y.Z`.

## Não lançado

## 1.1.0 (fase 6)

### Adicionado

- Kit **colors**: `ThemeCustom` (13 cores por papel, `light`/`dark`, `of(context)` que funciona sem registro, `soft`), `AppTone` (primária, 6 status, neutro, contraste), `AppColors` e `AppRadius` (`sm`/`md`/`lg` derivados de um valor). Tokens `--primary`, `--info`, `--success`, `--confirmed`, `--warning`, `--danger`, `--critical` e `--radius`.
- Kit **text**: `AppText` por papel (`.title`, `.subtitle`, `.body`, `.label`, `.caption`) com `*negrito*` inline, `AppFontSize` e `AppFontWeight`.
- Kit **button**: `AppButton` (`.text`, `.icon`, `.iconText`, `.tile`, `.field`, `.back`), `AppButtonStyle` por tom e variante, `AppButtonSize`, `AppButtonIcon` (`.material` e `.builder`).
- Kit **card**: `AppCard` com estados (normal, selecionado, apagado, arrastando), `AppCardColors` e `AnimatedCard` (`.expanded`, `.color`, `.size`).
- Kit **modal**: `AppModal` (`dialog`, `sheet`, `popover`, `custom`, `confirm`, `alert`, `select`, `choice`), `AppModalFrame`, `AppChoiceGroup`, `AppModalSize`, `AppComponentLabels` e `AppModal.navigatorKey` para abrir sem `context`.
- Atalho `ui` liberado: `madara create ui`.
- Documentação: guia de uso, arquitetura, criar kit, estender a CLI.

### Corrigido (na adaptação dos kits)

- `AppChoiceGroup` no visual `card` com `columns` e sem `itemHeight` quebrava o layout (Flexible sem altura limitada).

## 1.0.0 (fase 5)

### Adicionado

- Comandos `create`, `kits`, `status` e `deps`, com ajuda em português.
- Validação do projeto: pasta atual ou `--project`, sem subir pastas; exige `pubspec.yaml` com `flutter: sdk: flutter`.
- Kits como arquivos reais em `kits/<kit>/` (`kit.yaml`, `doc.md`, `files/`, `variants/`), com resolução de dependências, ordem de colagem e recusa de kits não liberados.
- Geração da `madara_kit/`: pasta por kit, README do kit, README geral, `madara.yaml`, arquivos "já no projeto", `.gitignore`, `--force`/`--yes`.
- Tokens por flag (`--primary`… `--critical`, `--font`, `--radius`) com placeholder único.
- Pacotes via `flutter pub add` (ou `fvm flutter`), com `PACOTE_<nome>.md` para os que falham e `madara deps` para tentar de novo; `--no-install`.
- Kit **motion**: `AnimationSpeed`, `AppCurves`, `AppMotion`, `AppConfigAnimation`, presets fade/slide/scale/rotation, `RotationDirection`, com 4 arquivos de teste.
- `example/`, `tool/check_kits.sh` e o workflow de CI.

### Removido

- Fluxo interativo antigo (`madara init`) e a criação de projeto base fora de um projeto Flutter.
