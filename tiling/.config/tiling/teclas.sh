#!/usr/bin/env bash
# Liga e desliga o quadrinho que mostra a última tecla ou atalho apertado.
pkill -f 'bin/.?mostra-teclas' && exit 0
command -v mostra-teclas >/dev/null || { notify-send 'Mostrar teclas' 'Falta instalar o mostra-teclas (rebuild).'; exit 1; }
exec mostra-teclas
