#!/usr/bin/env bash
# A ilha (Quickshell) e a reserva: se ela não carrega ou cai, waybar e mako assumem.
#   ilha.sh           sobe a ilha e vigia
#   ilha.sh reserva   troca para a barra antiga
#   ilha.sh abre X    abre um painel; sem a ilha, usa o menu antigo equivalente
#   ilha.sh brilho    mostra o brilho
T=$HOME/.config/tiling; R=$XDG_RUNTIME_DIR/ilha; mkdir -p "$R" "$HOME/.local/state/ilha"
fala() { timeout 2 qs -c ilha ipc call ilha "$@" 2>/dev/null; }
reserva() {
  pgrep -f 'waybar -c' >/dev/null || setsid waybar -c "$HOME/.config/waybar/hyprland.jsonc" >/dev/null 2>&1 &
  pgrep -x mako >/dev/null || setsid mako >/dev/null 2>&1 &
}
# SIGKILL de propósito: no `qs kill`, o Qt trava ao destruir um campo de texto em foco.
derruba() { qs -c ilha list 2>/dev/null | sed -n 's/.*Process ID: *//p' | xargs -r kill -9; }
sai_reserva() { pkill -f 'waybar -c'; pkill -x mako; }

case "${1:-}" in
  abre)
    fala alternar "$2" && exit 0
    case "$2" in
      apps) exec fuzzel ;; atalhos) exec "$T/atalhos.py" ;; janelas) exec "$T/janelas.sh" ;;
      copias) exec "$T/clipboard.sh" ;; energia) exec "$T/energia.sh" ;; avisos) exec makoctl restore ;;
      projetos) exec "$T/projetos.sh" ;; agentes) exec "$T/agentes.sh" ;; processos) exec "$T/tui.sh" btop ;; videos) exec "$T/tui.sh" fd-videos "$HOME/Vídeos" ;;
      *) exec notify-send 'A ilha está desligada' 'Super+Shift+I religa.' ;;
    esac ;;
  brilho) fala brilho; exit 0 ;;
  reserva) touch "$R/manual"; derruba; sleep 0.5; reserva; exit 0 ;;
esac

exec 9>"$R/trava"; flock -n 9 || { echo "A ilha já está no ar."; exit 0; }
rm -f "$R/manual"
# Os temas ficam em $R: somem no fim da sessão e não afetam GNOME nem niri.
trap 'rm -f "$R"/{ghostty,fuzzel.ini,hyprlock.conf}; pkill -USR2 ghostty' EXIT
trap 'exit 0' TERM HUP INT # a limpeza roda também no fim da sessão
derruba
pkill -x mako # só um programa pode receber os avisos
# Sem o tratador de erros do Quickshell, que abriria outra cópia: quem cuida é a reserva.
QS_DISABLE_CRASH_HANDLER=1 qs -c ilha >"$R/log" 2>&1 9>&- &
pid=$!
for _ in $(seq 16); do
  sleep 0.25
  [ "$(fala viva)" = true ] && { sai_reserva; wait "$pid"; break; }
  kill -0 "$pid" 2>/dev/null || break
done
# Chegou aqui: não carregou a tempo, caiu ou foi desligada.
kill "$pid" 2>/dev/null
exec 9>&- # solta a trava: a reserva não pode herdá-la, ou a ilha não religa
reserva
[ -e "$R/manual" ] || { sleep 1; notify-send -u critical 'A ilha parou' "A barra antiga assumiu. Super+Shift+I tenta de novo. Detalhes: $R/log"; }
