pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications

// O que a ilha está mostrando. `modo` é aberto pelo usuário e fica; `passageiro`
// aparece sozinho (volume, workspace, aviso) e some; `mouse` é o hover.
Singleton {
    id: raiz
    property string modo: ""
    property string passageiro: ""
    property bool mouse: false
    property string telaAtiva: ""
    readonly property string visivel: modo !== "" ? modo : passageiro !== "" ? passageiro : mouse ? "midia" : "repouso"

    // Largura da cápsula: prova, para a ilha.sh, de que ela está mesmo desenhada.
    property real largura: 0
    // Pede confirmação ao abrir as cópias por Super+Shift+V.
    property bool pedeLimpar: false
    function alternar(m: string): void {
        if (modo === m) { fechar(); return }
        telaAtiva = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : Quickshell.screens[0].name
        if (m === "controle") leBrilho(false)
        passageiro = ""; modo = m
    }
    function fechar(): void { modo = ""; passageiro = ""; mouse = false }
    function mostrar(p: string, ms: int): void {
        if (modo !== "") return
        telaAtiva = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : Quickshell.screens[0].name
        passageiro = p; some.interval = ms; some.restart()
    }
    function quando(ms: real): string {
        const m = Math.floor((Date.now() - ms) / 60000)
        return m < 1 ? "agora" : m < 60 ? m + " min" : m < 1440 ? Math.floor(m / 60) + " h" : Math.floor(m / 1440) + " d"
    }
    function roda(cmd): void { Quickshell.execDetached(cmd) }
    // Na janela rápida do navegador, por cima do que estou fazendo (binds.lua).
    function abreSite(url: string): void { roda(["hyprctl", "eval", "abre_site(" + JSON.stringify(url) + ")"]) }
    Timer { id: some; running: false; onTriggered: if (!raiz.mouse) raiz.passageiro = ""; else restart() }

    // Nada de aviso passageiro nos primeiros segundos: os serviços ainda estão ligando.
    property bool pronto: false
    Timer { interval: 2500; running: true; onTriggered: raiz.pronto = true }

    // Som
    readonly property var saida: Pipewire.defaultAudioSink
    readonly property real volume: saida && saida.audio ? saida.audio.volume : 0
    readonly property bool mudo: saida && saida.audio ? saida.audio.muted : false
    function poeVolume(v: real): void { if (saida && saida.audio) { saida.audio.muted = false; saida.audio.volume = Math.max(0, Math.min(1, v)) } }
    PwObjectTracker { objects: [raiz.saida] }
    property string osd: "volume"
    onVolumeChanged: if (pronto && modo === "") { osd = "volume"; mostrar("osd", 1400) }
    onMudoChanged: if (pronto && modo === "") { osd = "volume"; mostrar("osd", 1400) }

    // Brilho
    property real brilho: 0
    property bool avisaBrilho: false
    function leBrilho(avisa: bool): void { avisaBrilho = avisa; leitura.running = true }
    function poeBrilho(v: real): void { brilho = Math.max(0.02, Math.min(1, v)); roda(["brightnessctl", "-q", "-c", "backlight", "set", Math.round(brilho * 100) + "%"]) }
    Process {
        id: leitura
        command: ["brightnessctl", "-m", "-c", "backlight"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                raiz.brilho = parseInt(text.split(",")[3] || "0") / 100
                if (raiz.avisaBrilho) { raiz.osd = "brilho"; raiz.mostrar("osd", 1400) }
            }
        }
    }

    // O hyprctl reload devolve a borda da config; reaplica a do tema.
    Connections { target: Hyprland; function onRawEvent(e) { if (e.name === "configreloaded") Tema.espalha() } }

    // CPU e RAM, para a cápsula da direita e o painel
    property real cpu: 0
    property real ram: 0
    property real ramCheia: 0
    property var antes: null
    FileView { id: stat; path: "/proc/stat"; blockLoading: true }
    FileView { id: mem; path: "/proc/meminfo"; blockLoading: true }
    function leSistema(): void {
        stat.reload(); mem.reload()
        const v = stat.text().split("\n")[0].trim().split(/\s+/).slice(1, 8).map(Number)
        const soma = v.reduce((a, b) => a + b, 0), livre = v[3] + v[4]
        if (antes && soma > antes[0]) cpu = 1 - (livre - antes[1]) / (soma - antes[0])
        antes = [soma, livre]
        const m = n => parseInt(mem.text().match(new RegExp(n + ":\\s+(\\d+)"))?.[1] ?? "0")
        ram = (m("MemTotal") - m("MemAvailable")) / 1048576
        ramCheia = ram * 1048576 / Math.max(1, m("MemTotal"))
    }
    Timer { interval: raiz.modo === "controle" ? 1500 : 3000; repeat: true; triggeredOnStart: true; running: true; onTriggered: raiz.leSistema() }

    // PRs esperando a minha revisão. Sem rede ou sem login, fica o último número.
    property int prs: 0
    Process {
        id: lePrs; command: ["timeout", "20", "gh", "api", "search/issues?per_page=1&q=is:open+is:pr+review-requested:@me+archived:false", "--jq", ".total_count"]
        stdout: StdioCollector { onStreamFinished: { const n = parseInt(text); if (!isNaN(n)) raiz.prs = n } }
    }
    Timer { interval: 300000; repeat: true; triggeredOnStart: true; running: true; onTriggered: lePrs.running = true }

    // Música: prefere quem está tocando
    readonly property var tocador: {
        const l = Mpris.players.values
        return l.find(p => p.isPlaying) ?? l[0] ?? null
    }

    // Workspaces
    readonly property int area: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 0
    onAreaChanged: if (pronto) mostrar("areas", 1300)

    // Avisos
    property bool foco: false
    property var ultimo: null
    // Histórico próprio: continua na lista depois que o app fecha o aviso.
    property var historico: []
    function abreAviso(a): void {
        if (!a) return
        if (a.app === "Herdr") { roda([Quickshell.env("HOME") + "/.config/tiling/aviso.sh", "--texto", a.titulo, a.corpo]); return }
        const vivo = servidor.trackedNotifications.values.find(n => n.id === a.id)
        const acao = vivo ? (vivo.actions.find(x => x.identifier === "default") ?? vivo.actions[0]) : null
        if (acao) { acao.invoke() }
        else {
            const video = a.corpo.match(/[\d_-]+\.mp4/)
            if (video) { roda(["xdg-open", Quickshell.env("HOME") + "/Vídeos/Gravações/" + video[0]]); return }
        }
        const alvo = (a.entrada || a.app).toLowerCase()
        const j = alvo ? Hyprland.toplevels.values.find(t => t.wayland && (t.wayland.appId.toLowerCase().includes(alvo) || alvo.includes(t.wayland.appId.toLowerCase()))) : null
        if (j) j.wayland.activate()
    }
    function tiraAviso(a): void {
        historico = historico.filter(x => x.chave !== a.chave)
        servidor.trackedNotifications.values.find(n => n.id === a.id)?.dismiss()
    }
    function limpaAvisos(): void {
        historico = []
        for (const n of [...servidor.trackedNotifications.values]) n.dismiss()
    }
    NotificationServer {
        id: servidor
        keepOnReload: true; actionsSupported: true; bodyMarkupSupported: false; imageSupported: true
        onNotification: n => {
            n.tracked = true
            raiz.ultimo = { chave: Date.now() + "-" + n.id, id: n.id, app: n.appName, entrada: n.desktopEntry, titulo: n.summary, corpo: n.body, hora: Date.now(),
                icone: n.image || (n.appIcon ? Quickshell.iconPath(n.appIcon, true) : "") }
            raiz.historico = [raiz.ultimo, ...raiz.historico.filter(x => x.id !== n.id)].slice(0, 50)
            if (!raiz.foco) raiz.mostrar("aviso", n.urgency === NotificationUrgency.Critical ? 12000 : 5000)
        }
    }

    // Gravação e leitor de teclas: ponto colorido em repouso
    property bool gravando: false
    property bool lendoTeclas: false
    Process {
        running: true
        command: ["bash", "-c", "a=x; while sleep 2 && kill -0 $PPID 2>/dev/null; do g=$(pidof wl-screenrec >/dev/null && echo 1 || echo 0); t=$(pgrep -u root -f 'bin/showmethekey-[c]li' >/dev/null && echo 1 || echo 0); [ \"$g$t\" = \"$a\" ] || echo \"$g$t\"; a=$g$t; done"]
        stdout: SplitParser { onRead: l => { raiz.gravando = l[0] === "1"; raiz.lendoTeclas = l[1] === "1" } }
    }
}
