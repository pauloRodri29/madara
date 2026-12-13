#!/usr/bin/env bash
# Gera os kits liberados no example/, cola e roda flutter analyze + test.
# Uso (da raiz do madara): bash tool/check_kits.sh [mobx|getx|none]
# Trabalha numa cópia temporária do example/: o repositório não é alterado.
set -euo pipefail

STATE="${1:-none}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

cp -r "$ROOT/example" "$WORK/app"
cd "$WORK/app"
rm -rf .dart_tool build madara_kit

# Kits liberados = status: released no kit.yaml.
KITS=$(grep -l '^status: released' "$ROOT"/kits/*/kit.yaml | xargs -n1 dirname | xargs -n1 basename | tr '\n' ' ')
echo "Kits liberados: $KITS (state: $STATE)"

# --font diferente do padrão da plataforma, para o teste de fumaça ver a troca.
dart run "$ROOT/bin/madara.dart" create $KITS --state "$STATE" --font Inter --yes --no-install

# Uma feature gerada sobre o arch (o nome troca em caminhos e conteúdo).
if [ -d madara_kit/arch ]; then
  dart run "$ROOT/bin/madara.dart" create feature order_item --state "$STATE" --yes --no-install
  KITS="$KITS feature_order_item"
fi

for kit in $KITS; do
  for dir in lib test assets; do
    if [ -d "madara_kit/$kit/$dir" ]; then
      mkdir -p "$dir"
      cp -r "madara_kit/$kit/$dir/." "$dir/"
    fi
  done
done

# Teste de fumaça (trocar idioma, tema e fonte na tela), quando os três kits
# estão liberados.
if [ -d lib/core/theme ] && [ -d lib/core/font ] && [ -d lib/core/localization ]; then
  cp "$ROOT/tool/smoke/smoke_support.dart" "$ROOT/tool/smoke/smoke_${STATE}_test.dart" test/
fi

# Pacotes pendentes (gerados com --no-install): instala de verdade aqui.
for f in madara_kit/PACOTE_*.md; do
  [ -e "$f" ] || continue
  cmd=$(grep -m1 '^flutter pub add' "$f" || true)
  [ -n "$cmd" ] && eval "$cmd"
done
rm -rf madara_kit

flutter pub get
if [ "$STATE" = "mobx" ] && grep -q mobx_codegen pubspec.yaml; then
  dart run build_runner build -d
fi
flutter analyze
flutter test
