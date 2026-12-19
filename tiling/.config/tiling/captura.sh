#!/usr/bin/env bash
# Congela a tela, deixa escolher a área e copia. Congelar permite capturar menus
# que fecham ao perder o foco, como o launcher.
pidof slurp >/dev/null && exit 0
pid=
if command -v wayfreeze >/dev/null; then wayfreeze & pid=$!; sleep 0.15; fi
trap '[ -n "$pid" ] && kill "$pid" 2>/dev/null' EXIT
area=$(slurp) || exit 0
grim -g "$area" - | wl-copy --type image/png
