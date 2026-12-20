#!/usr/bin/env bash
# Pastas de ~/code, das mais usadas às menos, com a branch.
#   projetos.sh lista         caminho <tab> branch, uma por linha (para a ilha)
#   projetos.sh abre <pasta>  janela nova do Ghostty nela
#   projetos.sh herdr <pasta> workspace do herdr nela (o que já existir, ou um novo)
#   projetos.sh zed <pasta>   no Zed
#   projetos.sh nvim <pasta>  no nvim, em janela própria
#   projetos.sh               menu, para quando não há ilha
# A nota é a do zoxide (frequência e recência), somando as subpastas ao projeto.
# Mexido no git nas últimas 24 h ganha 10, para um worktree novo não ficar no fim.
lista() {
  local z agora; z=$(zoxide query -ls 2>/dev/null); agora=$(date +%s)
  for d in "$HOME/gregioos" "$HOME"/code/*/ "$HOME"/code/worktrees/*/; do
    d=${d%/}; [ -d "$d" ] || continue
    case "$d" in */code/worktrees | */code/scratchpad) continue ;; esac
    g=$(git -C "$d" rev-parse --absolute-git-dir 2>/dev/null) && b=$(git -C "$d" branch --show-current) || { g=$d; b=; }
    printf '%s\t%s\t%s\n' "$(stat -c %Y "$g/logs/HEAD" 2>/dev/null || stat -c %Y "$d")" "$d" "$b"
  done | awk -F'\t' -v OFS='\t' -v agora="$agora" '
    NR == FNR { if (match($0, /^ *[0-9.]+ /)) { n = substr($0, 1, RLENGTH) + 0; p[++q] = substr($0, RLENGTH + 1); v[q] = n } next }
    { t = agora - $1 < 86400 ? 10 : 0
      for (k = 1; k <= q; k++) if (p[k] == $2 || index(p[k], $2 "/") == 1) t += v[k]
      printf "%.2f\t%s\t%s\t%s\n", t, $1, $2, $3 }' <(printf '%s\n' "$z") - | sort -t "$(printf '\t')" -k1,1gr -k2,2nr | cut -f 3-
}
# Abrir por aqui também conta como uso.
case "${1:-}" in abre | herdr | zed | nvim) zoxide add "$2" 2>/dev/null ;; esac
case "${1:-}" in
  lista) lista ;;
  abre) ghostty +new-window --working-directory="$2" || exec setsid ghostty --working-directory="$2" ;;
  herdr)
    w=$(herdr api snapshot | jq -r --arg d "$2" '.result | (.snapshot // .) as $s
      | ([$s.workspaces[] | select(.worktree.checkout_path == $d) | .workspace_id] + [$s.panes[] | select(.cwd == $d) | .workspace_id]) | first // empty')
    if [ -n "$w" ]; then herdr workspace focus "$w" >/dev/null
    else herdr workspace create --cwd "$2" --label "$(basename "$2")" --focus >/dev/null; fi
    exec "$HOME/.config/tiling/agentes.sh" janela ;;
  zed)
    zeditor "$2"
    # Projeto já aberto: o Zed escolhe a janela, mas não pode trazê-la para frente.
    [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || exit 0
    for _ in $(seq 15); do
      j=$(hyprctl clients -j | jq -r --arg n "$(basename "$2")" '[.[] | select(.class == "dev.zed.Zed" and (.title == $n or (.title | startswith($n + " "))))] | first | .address // empty')
      [ -n "$j" ] && { hyprctl dispatch "hl.dsp.focus({ window = 'address:$j' })" >/dev/null; break; }
      sleep 0.2
    done ;;
  nvim) exec setsid ghostty --gtk-single-instance=false --class=com.gregio.editor --confirm-close-surface=false --working-directory="$2" -e nvim . >/dev/null 2>&1 ;;
  *)
    l=$(lista); n=$(awk -F'\t' -v h="$HOME" '{p=$1; sub(h,"~",p); printf "%-52s %s\n",p,$2}' <<<"$l" | fuzzel --dmenu --index --prompt 'Projeto: ' --width 76) || exit 0
    [ "${n:--1}" -ge 0 ] && exec "$0" abre "$(sed -n "$((n + 1))p" <<<"$l" | cut -f 1)" ;;
esac
