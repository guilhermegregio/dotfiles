#!/usr/bin/env bash
# Super+P liga (pede a senha) e desliga o leitor; Super+Shift+P, com `alterna`,
# esconde e mostra o quadrinho sem desligá-lo.
alvo='bin/.?mostra-teclas'
if [ "${1:-}" = alterna ]; then
  pkill -USR1 -f "$alvo" || notify-send -t 3000 'Mostrar teclas' 'Está desligado. Ligue antes com Super+P.'
  exit 0
fi
pkill -f "$alvo" && exit 0
command -v mostra-teclas >/dev/null || { notify-send 'Mostrar teclas' 'Falta instalar o mostra-teclas (rebuild).'; exit 1; }
exec mostra-teclas
