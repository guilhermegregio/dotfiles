#!/usr/bin/env bash
# television a partir de ~/code, abrindo o escolhido: pasta vira terminal, texto vai
# para o nvim, o resto para o app padrão. O que não é arquivo é copiado.
# Ctrl+G troca a pasta da busca. Uso: tv.sh [pasta]
raiz=${1:-$HOME/code}
# Relativas a ~: a pasta de cima, as de dentro e os projetos.
if [ "$raiz" = --pastas ]; then
  { dirname "$2"; fd -t d -d 1 . "$2"; echo "$HOME/code"; "$HOME/.config/tiling/projetos.sh" lista | cut -f 1; fd -t d --min-depth 2 -d 4 . "$2"; } | sed "s#^$HOME/##; s#/\$##" | awk '!v[$0]++'
  exit
fi
while :; do
  cd "$raiz" || exit
  s=$(tv files --expect ctrl-g --input-header "${raiz/#$HOME/\~}  ·  Ctrl+G troca a pasta") || exit 0
  [ "$(head -n 1 <<<"$s")" = ctrl-g ] || break
  # Esc na escolha volta para a mesma pasta.
  p=$(cd "$HOME" && tv --source-command "'$HOME/.config/tiling/tv.sh' --pastas '$raiz'" --no-sort --input-header 'Procurar em qual pasta?' --preview-command "ls -A --color=always '{}'")
  p=$(head -n 1 <<<"$p"); [ -n "$p" ] && raiz=$(realpath "$HOME/$p" 2>/dev/null || realpath "$p")
done
s=$(sed '/^\(enter\)\?$/d' <<<"$s" | head -n 1); linha=
[ -n "$s" ] || exit 0
if [ ! -e "$s" ] && [[ $s =~ ^(.+):([0-9]+)(:.*)?$ ]] && [ -e "${BASH_REMATCH[1]}" ]; then linha=+${BASH_REMATCH[2]}; s=${BASH_REMATCH[1]}; fi
if [ -d "$s" ]; then "$HOME/.config/tiling/projetos.sh" abre "$(realpath "$s")"
elif [ -f "$s" ]; then
  case "${s,,}" in
    *.png | *.jpg | *.jpeg | *.gif | *.webp | *.avif | *.mp4 | *.mov | *.mkv | *.webm | *.mp3 | *.wav | *.m4a | *.pdf | *.zip | *.docx | *.xlsx | *.pptx)
      setsid xdg-open "$s" >/dev/null 2>&1 & ;;
    *) SO_EDITOR=1 "$HOME/.config/tiling/editar.sh" $linha "$s" & ;;
  esac
else wl-copy <<<"$s"; notify-send -t 2500 'Copiado' "$s"; fi
sleep 0.4 # dá tempo de o programa se soltar desta janela, que fecha em seguida
