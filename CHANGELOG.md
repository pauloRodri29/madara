# Histórico de versões

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/); versões em [SemVer](https://semver.org/lang/pt-BR/). Tags: `vX.Y.Z`.

## Não lançado

### Adicionado

- Documentação: guia de uso, arquitetura, criar kit, estender a CLI.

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
