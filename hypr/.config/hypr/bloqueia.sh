#!/usr/bin/env bash
# Um só hyprlock por vez; espera ele cobrir a tela antes de liberar a suspensão.
pidof hyprlock >/dev/null && exit 0
hyprlock &
sleep 1
