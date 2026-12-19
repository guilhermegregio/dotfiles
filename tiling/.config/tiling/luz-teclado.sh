#!/usr/bin/env bash
# Luz do teclado do notebook (0 a 3). Sem argumento, imprime o estado para a barra.
led=asus::kbd_backlight
n=$(brightnessctl -d $led get)
case "${1:-}" in
  ciclo) novo=$(( (n + 1) % 4 )) ;;
  mais) novo=$(( n < 3 ? n + 1 : 3 )) ;;
  menos) novo=$(( n > 0 ? n - 1 : 0 )) ;;
  *)
    estado=$([ "$n" -gt 0 ] && echo ligada || echo desligada)
    printf '{"text":"%s","class":"%s","tooltip":"Luz do teclado: %s de 3"}\n' "$([ "$n" -gt 0 ] && echo "$n")" "$estado" "$n"
    exit ;;
esac
brightnessctl -q -d $led set "$novo"
pkill -RTMIN+8 waybar
