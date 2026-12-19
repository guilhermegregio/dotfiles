#!/usr/bin/env bash
# Grava a tela. O mesmo atalho começa (com menu) e para. Vídeos em Gravações.
# `estado` imprime o indicador da barra.
[ "${1:-}" = estado ] && { pidof wl-screenrec >/dev/null && echo '{"text":"\uf111  gravando","class":"gravando","tooltip":"Clique para parar"}' || echo '{"text":""}'; exit; }
avisa_barra() { pkill -RTMIN+9 waybar; }
if pidof wl-screenrec >/dev/null; then pkill -INT -x wl-screenrec; exit 0; fi
command -v wl-screenrec >/dev/null || { notify-send 'Gravação' 'Falta instalar o wl-screenrec (rebuild).'; exit 1; }

modo=$(printf '%s\n' 'Área' 'Tela inteira' 'Tela inteira + microfone' 'Tela inteira + som do computador' |
  fuzzel --dmenu --prompt 'Gravar: ' --lines 4 --width 40) || exit 0
if [ -n "${NIRI_SOCKET:-}" ]; then tela=$(niri msg -j focused-output | jq -r .name)
else tela=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name'); fi
alvo=(-o "$tela")
case "$modo" in
  Área)
    area=$(slurp) || exit 0; alvo=(-g "$area")
    # Leva o quadrinho dos atalhos, se aberto, para dentro da área gravada.
    if [ -z "${NIRI_SOCKET:-}" ] && pgrep -f showmethekey-gtk >/dev/null; then
      IFS=', x' read -r ax ay aw ah <<<"$area"
      hyprctl dispatch "hl.dsp.window.move({ x = $((ax + (aw - 600) / 2)), y = $((ay + ah - 120)), relative = false, window = 'class:one.alynx.showmethekey' })" >/dev/null
    fi ;;
  *microfone) alvo+=(--audio) ;;
  *computador)
    saida=$(wpctl inspect @DEFAULT_AUDIO_SINK@ | sed -n 's/.*node.name = "\(.*\)"/\1/p')
    alvo+=(--audio --audio-device "$saida.monitor") ;;
  'Tela inteira') ;;
  *) exit 0 ;;
esac
pasta="$(xdg-user-dir VIDEOS)/Gravações"; mkdir -p "$pasta"
arq="$pasta/$(date +%Y-%m-%d_%H-%M-%S).mp4"
sleep 0.4 # o menu some antes do primeiro quadro
( sleep 0.5; avisa_barra ) &
wl-screenrec --dri-device /dev/dri/intel-render "${alvo[@]}" -f "$arq" >"${XDG_RUNTIME_DIR:-/tmp}/gravar.log" 2>&1
avisa_barra
if [ -s "$arq" ]; then printf 'file://%s\n' "$arq" | sed 's/ /%20/g' | wl-copy --type text/uri-list; 
  # Clicar no aviso abre o vídeo.
  [ "$(notify-send -t 12000 -A default=Abrir 'Gravação salva' "$(basename "$arq") — clique para assistir")" = default ] && xdg-open "$arq"
else notify-send -u critical 'Gravação falhou' "$(tail -n 2 "${XDG_RUNTIME_DIR:-/tmp}/gravar.log")"; fi
