#!/usr/bin/env bash
# Age sobre caminhos ou um link copiados. Sem a linha do cliphist, usa o que está copiado agora.
#   conteudo.sh copia [linha]      caminho: copia o conteúdo (imagem vai como imagem); link: abre no navegador
#   conteudo.sh abre  [linha]      texto: nvim; pasta: yazi; outro arquivo: programa padrão; link: navegador
#   conteudo.sh arquivos <arq>...  copia o conteúdo desses arquivos (o `c t` do yazi)
# O caminho pode ser absoluto, ~/…, file://…, arquivo:42[:7] ou relativo a um projeto
# (git status, "copiar caminho relativo"), procurado do projeto mais usado ao menos.
# Vários caminhos, um por linha, viram blocos de código com o nome de cada arquivo
# antes: prontos para colar num chat de IA.
# A linha vem do `cliphist list`, cuja prévia corta em 100 caracteres: o item inteiro
# sai do `cliphist decode`.
T=$HOME/.config/tiling
aviso() { notify-send -a Cópias "$@"; }
modo=${1:-}; shift
case $modo in
  copia | abre) if [ -n "${1:-}" ]; then s=$(cliphist decode <<<"$1"); else s=$(wl-paste --no-newline --type text 2>/dev/null); fi ;;
  arquivos) s=$(printf '%s\n' "$@"); modo=copia ;;
  *) echo "Uso: conteudo.sh copia|abre [linha do cliphist] | arquivos <arquivo>..." >&2; exit 2 ;;
esac
s=${s#"${s%%[![:space:]]*}"}; s=${s%"${s##*[![:space:]]}"}
[ -n "$s" ] || { aviso 'Nada para usar' 'O que está copiado não é texto, ou está vazio.'; exit 1; }

if [[ $s =~ ^https?://[^[:space:]]+$ ]]; then
  # No Hyprland, a janela rápida do Zen (binds.lua), por cima do que estou fazendo.
  if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then hyprctl eval "abre_site($(jq -n --arg u "$s" '$u'))" >/dev/null
  else setsid zen-beta --new-window "$s" >/dev/null 2>&1 & fi
  exit 0
fi

# Uma linha vira um caminho: sai o status do git, aspas e file://; o ~ vira a casa.
limpa() {
  local x=$1
  x=${x#"${x%%[![:space:]]*}"}; x=${x%"${x##*[![:space:]]}"}
  [[ $x =~ ^(modified|new\ file|deleted|renamed|modificado|novo\ arquivo|removido|renomeado):[[:space:]]+(.+)$ ]] && x=${BASH_REMATCH[2]}
  [[ $x =~ ^[MADRCU?!]{1,2}[[:space:]]+(.+)$ ]] && x=${BASH_REMATCH[1]}
  [[ $x == *' -> '* ]] && x=${x##* -> } # renomeado: fica o nome novo
  [[ $x == \"*\" || $x == \'*\' ]] && x=${x:1:-1}
  [[ $x == file://* ]] && x=$(python3 -c 'import sys, urllib.parse as u; print(u.unquote(u.urlparse(sys.argv[1]).path))' "$x")
  [[ $x == "~" || $x == "~/"* ]] && x=$HOME${x:1}
  printf '%s' "$x"
}
# Caminho que existe, também com espaço escapado (como o terminal copia) e com
# :linha ou :linha:coluna (como mostram o rg e os compiladores). Define p e linha.
achar() {
  local x
  for x in "$1" "${1//\\ / }"; do
    [ -e "$x" ] && { p=$x; linha=; return 0; }
    if [[ $x =~ ^(.+):([0-9]+):[0-9]+:?$ ]] && [ -e "${BASH_REMATCH[1]}" ]; then p=${BASH_REMATCH[1]}; linha=${BASH_REMATCH[2]}; return 0; fi
    if [[ $x =~ ^(.+):([0-9]+):?$ ]] && [ -e "${BASH_REMATCH[1]}" ]; then p=${BASH_REMATCH[1]}; linha=${BASH_REMATCH[2]}; return 0; fi
  done
  return 1
}
# 0: achou; 1: não parece caminho; 2: parece, mas não existe.
resolve() {
  local x raiz; x=$(limpa "$1")
  if [[ $x == /* ]]; then achar "$x" || return 2
  elif [[ $x =~ ^[[:alnum:]._@-]+(/[^/]+)+$ ]]; then
    while IFS=$'\t' read -r raiz _; do achar "$raiz/$x" && return 0; done < <("$T/projetos.sh" lista)
    return 2
  else return 1; fi
}
# Texto é o que não tem byte nulo no começo: .sql, .json e afins não são text/* para o gio.
texto() { [ "$(head -c 8192 -- "$1" | tr -d '\0' | wc -c)" = "$(head -c 8192 -- "$1" | wc -c)" ]; }
linhas() { local n; n=$(wc -l <"$1"); [ -n "$(tail -c1 -- "$1")" ] && n=$((n + 1)); echo "$n linha$([ "$n" = 1 ] || echo s)"; } # conta a última sem quebra
curto() { printf '%s' "${1/#$HOME/\~}"; }
falha() { aviso "$1" "$2"; exit 1; }

mapfile -t itens < <(printf '%s\n' "$s" | sed '/^[[:space:]]*$/d')

if [ "${#itens[@]}" -eq 1 ]; then
  resolve "${itens[0]}"; r=$?
  [ $r = 1 ] && falha 'Não é um caminho' "${s:0:120}"
  [ $r = 2 ] && falha 'Arquivo não encontrado' "$(limpa "${itens[0]}")"
  case $modo in
    copia)
      [ -d "$p" ] && falha 'É uma pasta' "Shift+Enter abre no yazi: $(curto "$p")"
      tam=$(stat -c %s -- "$p")
      tipo=$(gio info -a standard::content-type "$p" 2>/dev/null | sed -n 's/^ *standard::content-type: //p')
      if [[ $tipo == image/* && $tipo != image/svg* ]]; then
        [ "$tam" -le 20971520 ] || falha 'Imagem grande demais' "$(numfmt --to=iec "$tam") em $(curto "$p")"
        wl-copy --type "$tipo" <"$p"; aviso 'Imagem copiada' "$(curto "$p")"
      elif [ "$tam" -eq 0 ]; then falha 'Arquivo vazio' "$(curto "$p")"
      elif ! texto "$p"; then falha 'Não é texto nem imagem' "Shift+Enter abre: $(curto "$p")"
      elif [ "$tam" -gt 2097152 ]; then falha 'Arquivo grande demais' "$(numfmt --to=iec "$tam") em $(curto "$p")"
      else wl-copy --type 'text/plain;charset=utf-8' <"$p"; aviso 'Conteúdo copiado' "$(linhas "$p") · $(curto "$p")"
      fi ;;
    abre)
      if [ -d "$p" ]; then exec "$T/tui.sh" yazi "$p"
      elif [ ! -s "$p" ] || texto "$p"; then exec "$T/editar.sh" ${linha:++$linha} "$p"
      else setsid xdg-open "$p" >/dev/null 2>&1 & fi ;;
  esac
  exit 0
fi

# Vários caminhos: todos precisam existir e ser texto.
arqs=(); total=0
for l in "${itens[@]}"; do
  resolve "$l"; r=$?
  [ $r = 1 ] && falha 'Nem toda linha é um caminho' "${l:0:120}"
  [ $r = 2 ] && falha 'Arquivo não encontrado' "$(limpa "$l")"
  [ -d "$p" ] && falha 'Uma das linhas é uma pasta' "$(curto "$p")"
  [ "$modo" = abre ] || [ ! -s "$p" ] || texto "$p" || falha 'Um dos arquivos não é texto' "$(curto "$p")"
  arqs+=("$p"); total=$((total + $(stat -c %s -- "$p")))
done
[ "$modo" = abre ] && exec "$T/editar.sh" "${arqs[@]}"
[ "$total" -le 2097152 ] || falha 'Arquivos grandes demais' "$(numfmt --to=iec "$total") no total"
# O nome de cada um a partir da pasta do repositório: "app/src/x.ts" diz mais que o caminho inteiro.
nome() {
  local raiz; raiz=$(git -C "$(dirname "$1")" rev-parse --show-toplevel 2>/dev/null)
  if [ -n "$raiz" ]; then printf '%s/%s' "${raiz##*/}" "${1#"$raiz"/}"; else curto "$1"; fi
}
for f in "${arqs[@]}"; do
  cerca='```'; rg -q -F '```' -- "$f" && cerca='````' # o arquivo já tem ``` dentro
  ext=${f##*/}; [[ $ext == *.* ]] && ext=${ext##*.} || ext=
  printf '%s\n\n%s%s\n' "$(nome "$f")" "$cerca" "$ext"
  cat -- "$f"; [ -z "$(tail -c1 -- "$f")" ] || echo
  printf '%s\n\n' "$cerca"
done | wl-copy --type 'text/plain;charset=utf-8'
aviso "${#arqs[@]} arquivos copiados" "$(for f in "${arqs[@]::5}"; do echo "${f##*/}"; done)$([ ${#arqs[@]} -gt 5 ] && printf '\ne mais %d' $((${#arqs[@]} - 5)))"
