#!/usr/bin/env bash
# Pastas de ~/code, do uso mais recente ao mais antigo, com a branch.
#   projetos.sh lista         caminho <tab> branch, uma por linha (para a ilha)
#   projetos.sh abre <pasta>  janela nova do Ghostty nela
#   projetos.sh               menu, para quando não há ilha
lista() {
  for d in "$HOME/gregioos" "$HOME"/code/*/ "$HOME"/code/worktrees/*/; do
    d=${d%/}; [ -d "$d" ] || continue
    case "$d" in */code/worktrees | */code/scratchpad) continue ;; esac
    g=$(git -C "$d" rev-parse --absolute-git-dir 2>/dev/null) && b=$(git -C "$d" branch --show-current) || { g=$d; b=; }
    printf '%s\t%s\t%s\n' "$(stat -c %Y "$g/logs/HEAD" 2>/dev/null || stat -c %Y "$d")" "$d" "$b"
  done | sort -rn | cut -f 2-
}
case "${1:-}" in
  lista) lista ;;
  abre) ghostty +new-window --working-directory="$2" || exec setsid ghostty --working-directory="$2" ;;
  *)
    l=$(lista); n=$(awk -F'\t' -v h="$HOME" '{p=$1; sub(h,"~",p); printf "%-52s %s\n",p,$2}' <<<"$l" | fuzzel --dmenu --index --prompt 'Projeto: ' --width 76) || exit 0
    [ "${n:--1}" -ge 0 ] && exec "$0" abre "$(sed -n "$((n + 1))p" <<<"$l" | cut -f 1)" ;;
esac
