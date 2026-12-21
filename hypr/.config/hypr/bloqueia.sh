#!/usr/bin/env bash
# Um só hyprlock por vez; espera ele cobrir a tela antes de liberar a suspensão.
pidof hyprlock >/dev/null && exit 0
c=$XDG_RUNTIME_DIR/ilha/hyprlock.conf # com o tema e o papel da ilha, se ela estiver no ar
if [ -f "$c" ]; then hyprlock -c "$c" & else hyprlock & fi
sleep 1
# Pedido por você, apaga a tela; uma tecla ou o mouse religa. Antes de suspender, não:
# ela voltaria apagada.
[ "$(busctl get-property org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager PreparingForSleep 2>/dev/null)" = "b true" ] && exit 0
( sleep 2; pidof hyprlock >/dev/null || exit 0
  if [ -n "$NIRI_SOCKET" ]; then niri msg action power-off-monitors
  else hyprctl dispatch "hl.dsp.dpms({ action = 'off' })" >/dev/null; fi ) >/dev/null 2>&1 &
