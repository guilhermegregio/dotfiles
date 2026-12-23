#!/usr/bin/env bash
# Histórico da área de transferência. `iniciar` grava; `limpar` apaga tudo;
# sem argumento, abre a lista (Super+V) e copia o item escolhido. Num caminho ou link,
# Ctrl+Enter copia o conteúdo (ou abre o link) e Shift+Enter abre: ver conteudo.sh.
command -v cliphist >/dev/null || { notify-send 'Histórico indisponível' 'Falta instalar o cliphist (rebuild).'; exit 1; }
case "${1:-}" in
  iniciar)
    wl-paste --type text --watch cliphist store &
    wl-paste --type image --watch cliphist store &
    wait ;;
  limpar) cliphist wipe && notify-send 'Histórico apagado' ;;
  *)
    base=$XDG_RUNTIME_DIR/ilha/fuzzel.ini; [ -f "$base" ] || base=$HOME/.config/fuzzel/fuzzel.ini
    cfg=$XDG_RUNTIME_DIR/copias-fuzzel.ini # o tema de agora, mais as duas teclas
    printf 'include=%s\n[key-bindings]\nexecute-input=none\ncustom-1=Control+Return Control+KP_Enter\ncustom-2=Shift+Return Shift+KP_Enter\n' "$base" >"$cfg"
    item=$(cliphist list | fuzzel --config "$cfg" --dmenu --prompt 'Copiados: ' --width 80 \
      --placeholder 'Caminho: Ctrl+Enter copia o conteúdo, Shift+Enter abre · Link: Ctrl+Enter abre'); r=$?
    [ -n "$item" ] || exit 0
    case $r in
      0) cliphist decode <<<"$item" | wl-copy ;;
      10) exec "$HOME/.config/tiling/conteudo.sh" copia "$item" ;;
      11) exec "$HOME/.config/tiling/conteudo.sh" abre "$item" ;;
    esac ;;
esac
