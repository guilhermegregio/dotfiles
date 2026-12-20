#!/usr/bin/env bash
# Apoio à lista de vídeos da ilha.
#   videos.sh lista <raiz>       data <tab> bytes <tab> caminho, do mais novo ao mais antigo
#   videos.sh miniaturas <raiz>  cria as que faltam e imprime a chave de cada uma
#   videos.sh pastas <texto>     completa um caminho digitado
C=$HOME/.cache/ilha/videos
lista() {
  fd -a -t f --no-ignore --hidden -E node_modules -E .git -E .cache -E .direnv \
    -e mp4 -e mov -e mkv -e webm -e avi -e m4v . "$1" -X stat --printf '%Y\t%s\t%n\n' 2>/dev/null | sort -rn | head -n 400
}
faz() { # chave, arquivo
  for s in 1 0; do
    ffmpeg -nostdin -v error -y -ss $s -i "$2" -frames:v 1 -vf 'scale=640:-2' -q:v 4 "$C/$1.tmp.jpg" 2>/dev/null
    [ -s "$C/$1.tmp.jpg" ] && { mv "$C/$1.tmp.jpg" "$C/$1.jpg"; echo "$1"; return; }
  done
}
export -f faz; export C
case "$1" in
  lista) lista "$2" ;;
  miniaturas)
    mkdir -p "$C"; fd -t f --changed-before 60d . "$C" -X rm -f 2>/dev/null
    # As prontas saem na hora, pelo descritor 3; as que faltam vão para 4 ffmpeg.
    { lista "$2" | while IFS=$'\t' read -r t _ f; do
        k=$(printf '%s%s' "$f" "$t" | md5sum | cut -c 1-32)
        if [ -s "$C/$k.jpg" ]; then echo "$k" >&3; else printf '%s\0%s\0' "$k" "$f"; fi
      done | xargs -0 -r -n 2 -P 4 bash -c 'faz "$@"' _; } 3>&1 ;;
  pastas) p=${2/#\~/$HOME}; compgen -d -- "$p" | sort | head -n 40 ;;
esac
