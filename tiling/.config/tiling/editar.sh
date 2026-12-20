#!/usr/bin/env bash
# Abre arquivos no nvim, numa janela nova do Ghostty. Uso: editar.sh [+linha] arquivo...
# A janela começa na raiz do repo, para as buscas do nvim acharem o projeto todo.
ultimo=$(realpath -- "${@: -1}"); pasta=$(dirname "$ultimo")
raiz=$(git -C "$pasta" rev-parse --show-toplevel 2>/dev/null || echo "$pasta")
# Se quem chamou é uma janela flutuante (yazi, tv), ela se encaixa na tela, para os
# dois ficarem lado a lado em vez de um cobrir o outro.
if [ -n "${NIRI_SOCKET:-}" ]; then
  [ "$(niri msg -j focused-window | jq -r .app_id)" = com.gregio.tui ] && niri msg action move-window-to-tiling
elif [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
  a=$(hyprctl activewindow -j | jq -r 'select(.class == "com.gregio.tui" and .floating) | .address')
  [ -n "$a" ] && [ -z "${SO_EDITOR:-}" ] && hyprctl dispatch "hl.dsp.window.float({ action = 'disable', window = 'address:$a' })" >/dev/null
fi
exec setsid ghostty --gtk-single-instance=false --class=com.gregio.editor --confirm-close-surface=false \
  --working-directory="$raiz" -e nvim "$@" >/dev/null 2>&1
