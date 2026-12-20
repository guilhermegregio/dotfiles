#!/usr/bin/env bash
# Menu de energia das sessões tiling (botão da barra e Super+Shift+E).
escolha=$(printf '%s\n' Bloquear Suspender 'Sair da sessão' Reiniciar Desligar |
  fuzzel --dmenu --prompt 'Energia: ' --lines 5 --width 24) || exit 0
case "$escolha" in
  Bloquear) exec "$HOME/.config/hypr/bloqueia.sh" ;;
  Suspender) systemctl suspend ;;
  Reiniciar) systemctl reboot ;;
  Desligar) systemctl poweroff ;;
  'Sair da sessão')
    if [ -n "${NIRI_SOCKET:-}" ]; then niri msg action quit --skip-confirmation
    elif systemctl --user -q is-active 'wayland-wm@*.service'; then uwsm stop
    else hyprctl dispatch 'hl.dsp.exit()'; fi ;;
esac
