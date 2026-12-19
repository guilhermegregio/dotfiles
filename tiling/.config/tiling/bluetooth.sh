#!/usr/bin/env bash
# Menu de Bluetooth: conecta ou desconecta um aparelho já pareado.
if [[ $(bluetoothctl show) != *'Powered: yes'* ]]; then
  [ "$(echo 'Ligar Bluetooth' | fuzzel --dmenu --prompt 'Bluetooth: ' --lines 1)" ] && bluetoothctl power on
  exit 0
fi
pareados=$(bluetoothctl devices Paired); conectados=$(bluetoothctl devices Connected)
lista=$(while read -r _ mac nome; do
  [ -n "$mac" ] || continue
  if [[ $conectados == *"$mac"* ]]; then m='●'; else m='○'; fi
  printf '%s\t%s %s\n' "$mac" "$m" "$nome"
done <<<"$pareados" | sort -t$'\t' -k2)
command -v bluetui >/dev/null && lista+=$'\nnovo\t+ Parear aparelho novo'
lista+=$'\ndesligar\t× Desligar Bluetooth'
n=$(cut -f2 <<<"$lista" | fuzzel --dmenu --index --prompt 'Bluetooth: ' --width 40) || exit 0
[ "${n:--1}" -ge 0 ] || exit 0
linha=$(sed -n "$((n + 1))p" <<<"$lista"); mac=${linha%%$'\t'*}; nome=${linha#*$'\t'}; nome=${nome:2}
case "$mac" in
  novo) exec "$HOME/.config/tiling/tui.sh" bluetui ;;
  desligar) # teclado e mouse podem ser Bluetooth: confirma, com "Não" na frente
    r=$(printf 'Não\nSim, desligar\n' | fuzzel --dmenu --prompt 'Teclado e mouse também caem: ' --lines 2 --width 46)
    [ "$r" = 'Sim, desligar' ] && bluetoothctl power off ;;
  *)
    if [[ $conectados == *"$mac"* ]]; then acao=disconnect feito=Desconectado; else acao=connect feito=Conectado; fi
    if timeout 20 bluetoothctl "$acao" "$mac" >/dev/null; then notify-send "$feito" "$nome"
    else notify-send 'Bluetooth' "Não consegui: $nome. O aparelho está ligado e perto?"; fi ;;
esac
