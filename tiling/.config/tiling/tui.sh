#!/usr/bin/env bash
# Abre um programa de terminal em janela flutuante. Uso: tui.sh btop
exec ghostty --gtk-single-instance=false --class=com.gregio.tui --confirm-close-surface=false -e "$@"
