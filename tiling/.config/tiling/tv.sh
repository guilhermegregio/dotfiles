#!/usr/bin/env bash
# television a partir de ~/code, abrindo o escolhido: pasta vira terminal, texto vai
# para o nvim, o resto para o app padrão. O que não é arquivo é copiado.
cd "$HOME/code" || exit
s=$(tv "$@") || exit 0
[ -n "$s" ] || exit 0
s=$(head -n 1 <<<"$s"); linha=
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
