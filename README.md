# madara

CLI em Dart que gera kits Flutter (arquitetura, componentes e configurações) numa pasta `madara_kit/` do seu projeto, prontos para **copiar e colar**. O madara nunca escreve na `lib/` do projeto.

## Instalar

```
git clone https://github.com/pauloRodri29/madara.git
cd madara
dart pub global activate --source path .
```

Ou direto do git, numa versão: `dart pub global activate --source git https://github.com/pauloRodri29/madara.git --git-ref vX.Y.Z`.

## Usar

Na **raiz** do projeto Flutter (o madara usa a pasta atual e não procura nas pastas acima):

```
madara kits                 # lista os kits e quais estão liberados
madara create motion        # gera madara_kit/motion/ + README geral
madara status               # o que está na madara_kit/
madara deps                 # tenta de novo os pacotes pendentes
```

Ou de qualquer lugar: `madara create motion --project C:\caminho\do\seu_app`.

Depois, siga `madara_kit/README.md`: ordem de colagem, pacotes pendentes e arquivos que já existem no projeto.

Flags úteis do `create`: `--yes` (aceita os padrões; kit já gerado é pulado), `--force` (substitui kits já gerados), `--no-install` (não roda `flutter pub add`), `--state mobx|getx|none`. Sem terminal interativo (CI), toda pergunta sem flag é erro com código 1.

## Desenvolvimento

```
dart test                  # testes do madara
dart analyze
bash tool/check_kits.sh    # gera os kits liberados no example/, cola, flutter analyze + test
```

Cada kit vive em `kits/<kit>/` (`kit.yaml`, `doc.md`, `files/`, `variants/`). Um kit só é liberado (`status: released`) quando passa no `example/`.
