#!/usr/bin/env bash
# Terminal com um pacote do nixpkgs, sem instalar. Uso: nix-testa.sh ripgrep
# O build vem antes para que um erro fique na tela, em vez de a janela sumir.
# Aberto pela ilha, o ambiente do NixOS ainda não foi carregado: o zsh o carregaria
# depois e trocaria o PATH, perdendo o pacote.
[ -n "$__NIXOS_SET_ENVIRONMENT_DONE" ] || . /etc/set-environment
export NIXPKGS_ALLOW_UNFREE=1
echo "Baixando $1…"
if nix build --impure --no-link "nixpkgs#$1"; then
  echo "$1 disponível só neste terminal. Ctrl+D sai."
  exec nix shell --impure "nixpkgs#$1"
fi
read -rsp $'\nNão deu certo. Enter fecha.'
