#!/usr/bin/env bash
# Guia da sessão atual, do vault, numa janela flutuante. `q` fecha.
if [ -n "${NIRI_SOCKET:-}" ]; then g=niri; else g=hyprland; fi
exec "$HOME/.config/tiling/tui.sh" glow -p -w 120 "$HOME/code/vault-pessoal/10-projects/gregioos/guides/$g.md"
