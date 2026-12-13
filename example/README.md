# madara_example

App Flutter vazio (`flutter create --empty`). Fica **sem kits** no repositório.

O CI (`.github/workflows/kits.yml`) gera os kits liberados aqui com o madara,
cola `lib/`, `test/` e `assets/` de cada um e roda `flutter analyze` e
`flutter test`. Kit que não compila aqui não é liberado.

Para reproduzir localmente, da raiz do madara: `bash tool/check_kits.sh`.
