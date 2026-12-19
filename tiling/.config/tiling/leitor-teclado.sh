#!/usr/bin/env bash
# Aviso da barra: alguém está lendo o teclado inteiro (showmethekey-cli, como
# root). Vigia o processo, não o quadrinho: avisa mesmo se outro programa o ligar.
# `fechar` encerra o quadrinho; se não for ele, diz quem ligou.
quem() { ps -o comm= -p "$(ps -o ppid= -p "$1" | tr -d ' ')" 2>/dev/null; }
leitor() { pgrep -u root -o -f 'bin/showmethekey-cli'; }
if [ "${1:-}" = fechar ]; then
  pkill -f 'bin/.?mostra-teclas' && exit 0
  p=$(leitor) && notify-send -u critical 'O teclado está sendo lido' "Não foi o quadrinho. Quem ligou: $(quem "$p") (processo $p)."
  exit 0
fi
antes=x; oculto="${XDG_RUNTIME_DIR:-/tmp}/mostra-teclas.oculto"
while sleep 1; do
  if p=$(leitor); then agora="$p$([ -e "$oculto" ] && echo " oculto")"; else agora=; fi
  [ "$agora" = "$antes" ] && continue
  antes=$agora
  if [ -n "$agora" ]; then
    printf '{"text":"\\uf11c  %s","class":"lendo","tooltip":"Ligado por: %s. Clique para fechar."}\n' \
      "$([[ $agora == *oculto ]] && echo 'teclas ocultas' || echo 'lendo teclado')" "$(quem "$p" | tr -d '"\\')"
  else echo '{"text":""}'; fi
done
