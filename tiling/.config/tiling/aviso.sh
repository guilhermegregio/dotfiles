#!/usr/bin/env bash
# Clique num aviso do herdr: foca o painel de origem e a janela onde ele está.
# Uso: aviso.sh <id do mako>, ou aviso.sh --texto <título> <corpo> (ilha).
if [ "$1" = --texto ]; then titulo=$2; corpo=$3
else
id=$1
aviso=$(makoctl list -j | jq -c --argjson i "$id" '.[] | select(.id == $i)')
titulo=$(jq -r .summary <<<"$aviso"); corpo=$(jq -r .body <<<"$aviso")
makoctl dismiss -n "$id"
fi
# Do notify-beep: título e começo do texto estão na fila, com o terminal.
fila="${XDG_STATE_HOME:-$HOME/.local/state}/notify-beep/queue.jsonl"
alvo=$(tail -n 200 "$fila" 2>/dev/null | jq -rs --arg t "$titulo" --arg c "$corpo" '
  def limpa: gsub("\\s+"; " ")[0:50];
  [.[] | select(.title == $t and ((.message // "") | limpa) == ($c | limpa))] | last | .id // empty')
if [ -n "$alvo" ]; then
  notify-jump --id "$alvo"
else
  # Do próprio herdr: "workspace · número · aba".
  alvo=$(herdr api snapshot | jq -r --arg c "$corpo" '.result | (.snapshot // .) as $s
    | [$s.tabs[] as $t | $s.workspaces[] | select(.workspace_id == $t.workspace_id)
       | select($c == "\(.label) · \(.number) · \($t.label)" or $c == "\(.label) · \($t.label)")
       | $t.tab_id] | first // empty')
  painel=$(herdr agent list | jq -r --arg t "$alvo" '[.result.agents[] | select(.tab_id == $t) | .pane_id] | first // empty')
  if [ -n "$painel" ]; then herdr agent focus "$painel" >/dev/null
  elif [ -n "$alvo" ]; then herdr tab focus "$alvo" >/dev/null; fi
fi

# Pode haver várias janelas do Ghostty; a do herdr tem o título "<máquina>: <workspace>".
jq_janela='[.[] | select((.class // .app_id) == "com.mitchellh.ghostty")]
  | (map(select(.title | startswith($h))) + .) | first | (.address // .id) // empty'
if [ -n "${NIRI_SOCKET:-}" ]; then
  janela=$(niri msg -j windows | jq -r --arg h "$(uname -n): " "$jq_janela")
  [ -n "$janela" ] && niri msg action focus-window --id "$janela"
else
  janela=$(hyprctl clients -j | jq -r --arg h "$(uname -n): " "$jq_janela")
  [ -n "$janela" ] && hyprctl dispatch "hl.dsp.focus({ window = 'address:$janela' })"
fi
