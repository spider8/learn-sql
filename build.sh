#!/bin/bash
# Compila o Learn SQL ("SQL a fundo" em português) e monta "build/Learn SQL.app".
#   ./build.sh          compila (release)
#   ./build.sh debug    compila em modo debug
#   ./build.sh run      compila, fecha a instância anterior e abre a nova
#   ./build.sh run -lang en|pt          abre em inglês ou em português (só nesta execução)
#   ./build.sh run -route chapter:c01   abre direto numa tela (rotas em Navigation.swift)
#   ./build.sh run -route chapter:c01 -anchor c01-e3   rola até uma seção, exemplo ou exercício
#   ./build.sh run -appearance light    força a aparência: light, dark, light-hc ou dark-hc
#   ./build.sh run -window 1160x680     a janela num tamanho (nunca abaixo do mínimo)
#   ./build.sh run -route exercise:estoque-baixo -test solution   roda os testes com a solução
#                                       (ou starter, ou um arquivo .sql), sem tocar no progresso
#   ./build.sh run -route editor -test run          executa a consulta do editor
#   ./build.sh run -route concurrency -test 4       anda quatro passos do roteiro
set -euo pipefail
cd "$(dirname "$0")"

CONFIG=release
[ "${1:-}" = "debug" ] && CONFIG=debug

echo "Compilando ($CONFIG)..."
swift build -c "$CONFIG" --product LearnSQL
BIN=$(swift build -c "$CONFIG" --show-bin-path)/LearnSQL

APP="build/Learn SQL.app"
# "SQL a fundo.app" é o nome antigo do pacote: sai junto para não ficarem dois apps.
rm -rf "$APP" "build/SQL a fundo.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/Info.plist"
cp "$BIN" "$APP/Contents/MacOS/LearnSQL"
cp -R Resources/. "$APP/Contents/Resources/"
Icon/compile.sh
cp Icon/out/Assets.car Icon/out/AppIcon.icns "$APP/Contents/Resources/"

codesign --force --sign - "$APP" >/dev/null
echo "Pronto: $APP"

if [ "${1:-}" = "run" ]; then
  pkill -x LearnSQL 2>/dev/null || true
  pkill -x SQLAFundo 2>/dev/null || true
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    pgrep -x LearnSQL >/dev/null || pgrep -x SQLAFundo >/dev/null || break
    sleep 0.2
  done
  # O LaunchServices leva cerca de 1 s para soltar o app fechado; antes disso o open dá -600.
  for attempt in 1 2 3 4; do
    open "$APP" --args "${@:2}" 2>/dev/null && break
    if [ "$attempt" = 4 ]; then
      echo "Não consegui abrir $APP. Tente: open \"$APP\"" >&2
      exit 1
    fi
    sleep 1
  done
fi
