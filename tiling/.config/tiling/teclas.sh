#!/usr/bin/env bash
# Liga e desliga o quadrinho que mostra atalhos na tela. Só combinações: letras
# digitadas não aparecem. Super + arrastar move a janela.
if pkill -f 'showmethekey-gtk'; then exit 0; fi
command -v showmethekey-gtk >/dev/null || { notify-send 'Mostrar atalhos' 'Falta instalar o showmethekey (rebuild).'; exit 1; }
p() { dconf write "/one/alynx/showmethekey/$1" "$2"; }
p first-time false; p hide-visible true; p show-mouse false; p mode "'composed'"
p timeout 1500.0; p alignment "'center'"; p width 600.0; p height 70.0
p key-color "'rgb(203,166,247)'"; p layout "'us'"; p variant "'intl'"
p clickable true; p clickable-modifier "'none'"; p paused-modifier "'none'"
# O pkexec recusa, sem avisar, um SHELL fora de /etc/shells (o zsh não está lá).
SHELL=/bin/sh exec showmethekey-gtk --no-app-win
