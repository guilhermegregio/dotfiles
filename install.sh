#!/usr/bin/env bash
# Aplica os pacotes stow desta máquina.
#
# Pré-requisito: o gregioos já aplicado (`fr`) — é ele quem instala o `stow` e
# quem NÃO pode mais estar gerenciando os arquivos daqui (um dono por arquivo).
# Ordem certa numa máquina nova: fr -> ./install.sh -> terminal novo.
set -euo pipefail
cd "$(dirname "$0")"

COMMON=(starship ghostty btop nvim herdr zed gh-dash television)
MACOS=(aerospace)     # o WM é só do mac
LINUX=()
ASUS=(hypr niri waybar fuzzel mako tiling gtk-acentos wallpapers ilha yazi) # sessões tiling, só nesta máquina

pkgs=("${COMMON[@]}")
case "$(uname -s)" in
  Darwin) pkgs+=("${MACOS[@]}") ;;
  Linux)  pkgs+=("${LINUX[@]}") ;;
esac
if [ "$(uname -n)" = gregio-asus-tuf-f15 ]; then pkgs+=("${ASUS[@]}"); fi

echo "stow: ${pkgs[*]}"
stow "$@" "${pkgs[@]}"
echo "ok. links apontando para $(pwd)"
