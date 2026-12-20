#!/usr/bin/env bash
# Lista todas as janelas abertas e vai até a escolhida (Super+A).
# Cada linha: id, workspace, app, título.
if [ -n "${NIRI_SOCKET:-}" ]; then
  lista=$(jq -rn --argjson j "$(niri msg -j windows)" --argjson w "$(niri msg -j workspaces)" '
    ($w | map({(.id|tostring): .idx}) | add) as $i
    | $j | map([(.id|tostring), ($i[.workspace_id|tostring] // 0), .app_id // "?", .title // ""])
    | sort_by(.[1])[] | @tsv')
else
  lista=$(hyprctl clients -j | jq -r '
    map(select(.mapped) | [.address, .workspace.id, .class, .title]) | sort_by(.[1])[] | @tsv')
fi
[ -n "$lista" ] || exit 0
n=$(awk -F'\t' '{a=$3; sub(/.*\./,"",a); printf "%s  %s  %s%cicon%c%s\n",$2,a,substr($4,1,70),0,31,$3}' <<<"$lista" |
  fuzzel --dmenu --index --prompt 'Janelas: ' --width 80) || exit 0
[ "${n:--1}" -ge 0 ] || exit 0
id=$(sed -n "$((n + 1))p" <<<"$lista" | cut -f1)
if [ -n "${NIRI_SOCKET:-}" ]; then niri msg action focus-window --id "$id"
else hyprctl dispatch "hl.dsp.focus({ window = 'address:$id' })"; fi
