#!/usr/bin/env bash
# Um só hyprlock por vez; espera ele cobrir a tela antes de liberar a suspensão.
pidof hyprlock >/dev/null && exit 0
c=$XDG_RUNTIME_DIR/ilha/hyprlock.conf # com o tema e o papel da ilha, se ela estiver no ar
if [ -f "$c" ]; then hyprlock -c "$c" & else hyprlock & fi
sleep 1
