#!/usr/bin/env bash
# Leva o tema da ilha para Ghostty, fuzzel, hyprlock e bordas. Chamado por ela.
# Uso: tema.sh <tema do ghostty> <fundo> <texto> <acento> <azul> <papel de parede>
R=$XDG_RUNTIME_DIR/ilha; mkdir -p "$R"
tema=$1 f=${2#\#} t=${3#\#} a=${4#\#} b=${5#\#} papel=$6
{ if [ -n "$tema" ]; then echo "theme = $tema"; else printf 'background = #1b1b1b\nforeground = #d6d6d6\n'; f=1b1b1b; t=d6d6d6; fi
  printf 'background-opacity = 0.80\nbackground-blur = true\nwindow-padding-x = 10\nwindow-padding-y = 8\napp-notifications = no-config-reload\n'; } > "$R/ghostty"
sed -E "s/^(background)=.*/\1=${f}f2/; s/^(text|input|selection-text)=.*/\1=${t}ff/; s/^(prompt|border)=.*/\1=${a}ff/; s/^(match|selection-match)=.*/\1=${b}ff/; s/^selection=.*/selection=${a}44/" \
  "$HOME/.config/fuzzel/fuzzel.ini" > "$R/fuzzel.ini"
sed -E "s|^( *path =).*|\1 ${papel:-$HOME/gregioos/wallpapers/nix01.png}|; s/rgb\(cdd6f4\)/rgb($t)/; s/rgb\(cba6f7\)/rgb($a)/; s/rgb\(1e1e2e\)/rgb($f)/; s/rgb\(89b4fa\)/rgb($b)/" \
  "$HOME/.config/hypr/hyprlock.conf" > "$R/hyprlock.conf"
hyprctl eval "hl.config({ general = { col = { active_border = { colors = { 'rgba(${a}ff)', 'rgba(${b}ff)' }, angle = 45 } } } })" >/dev/null
pkill -USR2 ghostty # recarrega a config, sem fechar nada
