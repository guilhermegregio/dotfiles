#!/usr/bin/env bash
# Histórico da área de transferência. `iniciar` grava; `limpar` apaga tudo;
# sem argumento, abre a lista (Super+V) e copia o item escolhido.
command -v cliphist >/dev/null || { notify-send 'Histórico indisponível' 'Falta instalar o cliphist (rebuild).'; exit 1; }
case "${1:-}" in
  iniciar)
    wl-paste --type text --watch cliphist store &
    wl-paste --type image --watch cliphist store &
    wait ;;
  limpar) cliphist wipe && notify-send 'Histórico apagado' ;;
  *)
    item=$(cliphist list | fuzzel --dmenu --prompt 'Copiados: ' --width 80) || exit 0
    [ -n "$item" ] && cliphist decode <<<"$item" | wl-copy ;;
esac
