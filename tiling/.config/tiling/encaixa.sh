#!/usr/bin/env bash
# niri: janela focada vira flutuante em x y largura altura (% da área útil).
niri msg action move-window-to-floating
niri msg action set-window-width "$3"
niri msg action set-window-height "$4"
niri msg action move-floating-window -x "$1" -y "$2"
