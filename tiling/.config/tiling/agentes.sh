#!/usr/bin/env bash
# Agentes do herdr, com quem espera por mim primeiro.
#   agentes.sh lista         JSON, por prioridade (para a ilha)
#   agentes.sh foca <painel> vai até ele
#   agentes.sh proximo       vai direto a quem espera; repetir passa ao seguinte
#   agentes.sh janela        só traz a janela do herdr para frente
#   agentes.sh               menu, para quando não há ilha
eu="$(uname -n): " # o título da janela do herdr é "<máquina>: <workspace>"
lista() {
  herdr agent list | jq -c --arg h "$HOME" '
    {blocked: [0, "Espera você"], done: [1, "Terminou"], working: [2, "Trabalhando"], idle: [3, "Parado"]} as $e
    | [.result.agents[] | ($e[.agent_status] // [4, "?"]) as $s
       | (.foreground_cwd // .cwd) as $d | (.terminal_title_stripped // "") as $t
       | {id: .pane_id, estado: .agent_status, rotulo: $s[1], peso: $s[0], seq: .state_change_seq, focado: .focused,
          nome: (if $t == "" or $t == "Claude Code" then ($d | split("/") | last) else $t end),
          sub: ($d | if startswith($h) then "~" + .[($h | length):] else . end)}]
    | sort_by(.peso, -.seq)'
}
janela() {
  # Pode haver várias janelas do Ghostty; prefere a do herdr.
  local q='[.[] | select((.class // .app_id) == "com.mitchellh.ghostty" and (.title | startswith($h)))] | first | (.address // .id) // empty' j
  if [ -n "${NIRI_SOCKET:-}" ]; then
    j=$(niri msg -j windows | jq -r --arg h "$eu" "$q")
    [ -n "$j" ] && { niri msg action focus-window --id "$j"; return; }
  else
    j=$(hyprctl clients -j | jq -r --arg h "$eu" "$q")
    [ -n "$j" ] && { hyprctl dispatch "hl.dsp.focus({ window = 'address:$j' })" >/dev/null; return; }
  fi
  setsid ghostty -e herdr >/dev/null 2>&1 &
}
foca() { herdr agent focus "$1" >/dev/null; janela; }
na_frente() {
  if [ -n "${NIRI_SOCKET:-}" ]; then niri msg -j focused-window; else hyprctl activewindow -j; fi | jq -e --arg h "$eu" '.title // "" | startswith($h)' >/dev/null
}
case "${1:-}" in
  lista) lista ;;
  foca) foca "$2" ;;
  janela) janela ;;
  proximo)
    # Quem pede resposta; se ninguém pede, quem terminou e ainda não foi visto.
    vejo=false; na_frente && vejo=true
    p=$(lista | jq -r --argjson vejo "$vejo" '
      (map(select(.estado == "blocked")) | if length > 0 then . else null end) // map(select(.estado == "done"))
      | (map(.focado and $vejo) | index(true)) as $i
      | if length == 0 then empty elif $i == null then .[0].id else .[($i + 1) % length].id end' 2>/dev/null)
    if [ -n "$p" ]; then foca "$p"; else notify-send -t 2500 'Agentes' 'Ninguém esperando você.'; fi ;;
  *)
    l=$(lista); n=$(jq -r '.[] | "\(.rotulo)  ·  \(.nome)  ·  \(.sub)"' <<<"$l" | fuzzel --dmenu --index --prompt 'Agente: ' --width 90) || exit 0
    [ "${n:--1}" -ge 0 ] && foca "$(jq -r ".[$n].id" <<<"$l")" ;;
esac
