#!/usr/bin/env bash
# Liga e desliga a exibição das teclas apertadas. Mostra tudo, inclusive senhas.
pkill -x wshowkeys && exit 0
command -v wshowkeys >/dev/null || { notify-send 'Mostrar teclas' 'Falta instalar o wshowkeys (rebuild).'; exit 1; }
notify-send -t 2500 'Mostrando as teclas' 'Senhas digitadas também aparecem. Super+P desliga.'
exec wshowkeys -a bottom -m 60 -t 1500 -F 'JetBrainsMono Nerd Font 28' -b '#1e1e2eee' -f '#cdd6f4ff' -s '#cba6f7ff'
