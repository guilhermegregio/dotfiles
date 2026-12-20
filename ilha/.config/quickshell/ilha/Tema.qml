pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: raiz
    readonly property var lista: [
        { nome: "catppuccin", terminal: "Catppuccin Mocha",  fundo: "#1e1e2e", texto: "#cdd6f4", acento: "#cba6f7", cores: ["#f38ba8", "#a6e3a1", "#f9e2af", "#89b4fa", "#f5c2e7", "#94e2d5"] },
        { nome: "tokyo-night", terminal: "TokyoNight", fundo: "#1a1b26", texto: "#c0caf5", acento: "#7aa2f7", cores: ["#f7768e", "#9ece6a", "#e0af68", "#7aa2f7", "#bb9af7", "#7dcfff"] },
        { nome: "rose-pine", terminal: "Rose Pine",   fundo: "#191724", texto: "#e0def4", acento: "#ebbcba", cores: ["#eb6f92", "#31748f", "#f6c177", "#9ccfd8", "#c4a7e7", "#ebbcba"] },
        { nome: "gruvbox", terminal: "Gruvbox Dark",     fundo: "#282828", texto: "#ebdbb2", acento: "#fabd2f", cores: ["#fb4934", "#b8bb26", "#fabd2f", "#83a598", "#d3869b", "#8ec07c"] },
        { nome: "everforest", terminal: "Everforest Dark Hard",  fundo: "#2d353b", texto: "#d3c6aa", acento: "#a7c080", cores: ["#e67e80", "#a7c080", "#dbbc7f", "#7fbbb3", "#d699b6", "#83c092"] },
        { nome: "nord", terminal: "Nord",        fundo: "#2e3440", texto: "#eceff4", acento: "#88c0d0", cores: ["#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#88c0d0"] },
        { nome: "kanagawa", terminal: "Kanagawa Wave",    fundo: "#1f1f28", texto: "#dcd7ba", acento: "#7e9cd8", cores: ["#e46876", "#98bb6c", "#e6c384", "#7e9cd8", "#957fb8", "#7aa89f"] },
        { nome: "dracula", terminal: "Dracula",     fundo: "#282a36", texto: "#f8f8f2", acento: "#bd93f9", cores: ["#ff5555", "#50fa7b", "#f1fa8c", "#8be9fd", "#ff79c6", "#bd93f9"] },
        { nome: "e-ink", terminal: "",       fundo: "#b8b8b8", texto: "#f2f2f2", acento: "#d8d8d8", cores: ["#4a4a4a", "#5c5c5c", "#6e6e6e", "#808080", "#929292", "#a4a4a4"] }
    ]
    readonly property var atual: lista.find(t => t.nome === salvo.tema) ?? lista[0]
    property alias papel: salvo.papel
    readonly property color acento: atual.acento
    readonly property color texto: atual.texto
    readonly property color fraco: Qt.alpha(atual.texto, 0.55)
    readonly property color base: "#000000"
    readonly property color cartao: Qt.tint("#000000", Qt.alpha(atual.texto, 0.09))
    readonly property color cartao2: Qt.tint("#000000", Qt.alpha(atual.texto, 0.17))
    readonly property string fonte: "Adwaita Sans"

    readonly property string casa: Quickshell.env("HOME")
    function aplicar(nome: string): void { if (lista.some(t => t.nome === nome)) salvo.tema = nome }
    // Espalha para terminal, menus, bloqueio e bordas (tiling/tema.sh).
    function espalha(): void {
        const t = atual
        Quickshell.execDetached([casa + "/.config/tiling/tema.sh", t.terminal, t.fundo, t.texto, t.acento, t.cores[3], papel])
    }
    onAtualChanged: junta.restart()
    onPapelChanged: junta.restart()
    Timer { id: junta; interval: 150; running: true; onTriggered: raiz.espalha() }
    FileView {
        path: raiz.casa + "/.local/state/ilha/estado.json"
        blockLoading: true; watchChanges: true; printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        JsonAdapter { id: salvo; property string tema: "catppuccin"; property string papel: Quickshell.env("HOME") + "/.local/share/wallpapers/nixos-anime/01-cacador-das-sombras.jpg" }
    }
}
