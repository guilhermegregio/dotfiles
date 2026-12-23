import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Widgets
// Busca única: programas, atalhos, janelas, projetos, agentes, avisos e cópias.
// Nos programas também faz conta (120*1,08), busca na web (? termo), pacotes (nix: termo) e opções do NixOS (nixo: termo).
// Nos dois últimos, Delete remove o item e Ctrl+Delete limpa tudo. Nas cópias, um
// caminho ou link aceita Ctrl+Enter (conteúdo, ou abre o link) e Shift+Enter (abre).
FocusScope {
    id: p
    property string fonte: "apps"
    property var binds: []
    property var copias: []
    property var projetos: []
    property var agentes: []
    readonly property string casa: Quickshell.env("HOME")
    // Outros nomes para os atalhos: [trecho da descrição, palavras que também acham].
    readonly property var sinonimos: [
        ["papel de parede", "wallpaper fundo imagem background"], ["tema", "theme cores aparencia"], ["copias", "clipboard area de transferencia copiar colar"],
        ["avisos", "notificacoes notification"], ["print", "screenshot captura foto"], ["gravar", "gravacao video record"], ["energia", "power reiniciar reboot shutdown logout"],
        ["bloquear", "lock senha"], ["terminal", "ghostty console"], ["janelas abertas", "windows apps"], ["painel", "wifi bluetooth volume configuracoes control center ram cpu"],
        ["programas", "launcher apps aplicativos menu"], ["espacos", "gap gaps"], ["flutuante", "float floating"], ["tela cheia", "fullscreen maximizar"],
        ["encerrar", "matar kill processo porta port task manager travado"], ["agente", "herdr claude ia bloqueado esperando"], ["vai e volta", "scratchpad terminal quake"], ["projeto", "pasta code repo repositorio ghostty branch worktree"], ["video", "filme mp4 fd-videos gravacoes assistir"], ["conteudo do caminho", "path arquivo file texto colar link url abrir copiar"], ["navegador", "zen browser aba privada incognito private web internet"], ["teclas", "keys showkeys"], ["grupo", "tabs abas"], ["redimensionar", "resize tamanho"], ["ilha", "barra bar"], ["foco", "focus"], ["workspace", "area de trabalho"]
    ]
    function outros(d) { const l = Apps.limpa(d); return sinonimos.filter(s => l.includes(s[0])).map(s => s[1]).join(" ") }
    readonly property bool apaga: fonte === "avisos" || fonte === "copias"
    function remove(i) {
        if (!i) return
        if (fonte === "avisos") Estado.tiraAviso(i.aviso)
        else { Estado.roda(["bash", "-c", "cliphist delete <<<\"$1\"", "_", i.linha]); copias = copias.filter(c => c !== i.linha) }
    }
    property bool certo: Estado.pedeLimpar
    Component.onDestruction: Estado.pedeLimpar = false
    function limpa() {
        if (fonte === "copias" && !certo) { certo = true; return }
        if (fonte === "avisos") Estado.limpaAvisos(); else { Estado.roda(["cliphist", "wipe"]); copias = [] }
        Estado.fechar()
    }
    readonly property var itens: {
        if (fonte === "janelas") return Hyprland.toplevels.values.map(j => ({ nome: j.title, sub: "Workspace " + (j.workspace ? j.workspace.id : "?"), icone: Apps.icone(j.wayland ? j.wayland.appId : ""), faz: () => j.wayland ? j.wayland.activate() : null }))
        if (fonte === "atalhos") return binds
        if (fonte === "avisos") return Estado.historico.map(a => ({ nome: a.titulo, sub: a.corpo.replace(/\s+/g, " "), tecla: Estado.quando(a.hora), aviso: a, faz: () => Estado.abreAviso(a) }))
        if (fonte === "projetos") return projetos.map(l => {
            const c = l.split("\t"), nome = c[0].split("/").pop(), abre = casa + "/.config/tiling/projetos.sh" // já resolvido: roda depois de a lista sumir
            return { nome, sub: c[0].replace(casa, "~"), tecla: c[1], icone: Quickshell.iconPath("folder"), faz: m => Estado.roda([abre, m & Qt.ControlModifier ? (m & Qt.ShiftModifier ? "nvim" : "herdr") : m & Qt.ShiftModifier ? "zed" : "abre", c[0]]) }
        })
        if (fonte === "agentes") {
            const foca = casa + "/.config/tiling/agentes.sh"
            return agentes.map(a => ({ nome: a.nome, sub: a.sub, tecla: a.rotulo, id: a.id, pisca: a.estado === "blocked",
                cor: a.peso === 0 ? Tema.atual.cores[0] : a.peso === 1 ? Tema.atual.cores[1] : a.peso === 2 ? Tema.acento : Tema.fraco, faz: () => Estado.roda([foca, "foca", a.id]) }))
        }
        if (fonte === "copias") return copias.map(c => {
            const t = c.slice(c.indexOf("\t") + 1), img = t.match(/^\[\[ binary data (.+) \]\]$/), s = t.trim().replace(/^["']/, "")
            // Pela prévia, que corta em 100 caracteres; o conteudo.sh lê o item inteiro.
            const tipo = img ? "" : /^https?:\/\//i.test(s) ? "link" : /^(?:(?:[MADRCU?!]{1,2}|modified:|modificado:|new file:|novo arquivo:)\s+)?["']?(~\/|file:\/\/\/|\/[\w.@-]|[\w.@-]+\/\S*\.\w+)/.test(s) ? "caminho" : "", acao = casa + "/.config/tiling/conteudo.sh"
            return { nome: img ? "Imagem" : t.trim(), sub: img ? img[1] : "", tecla: tipo, linha: c,
                faz: m => Estado.roda(tipo && (m & (Qt.ControlModifier | Qt.ShiftModifier)) ? [acao, m & Qt.ControlModifier ? "copia" : "abre", c] : ["bash", "-c", "cliphist decode <<<\"$1\" | wl-copy", "_", c]) }
        })
        return DesktopEntries.applications.values.filter(e => !e.noDisplay).map(e => ({ nome: e.name, sub: e.comment || e.genericName, extra: e.keywords.join(" "), icone: Quickshell.iconPath(e.icon, "application-x-executable"),
            faz: () => e.runInTerminal ? Estado.roda([Quickshell.env("HOME") + "/.config/tiling/tui.sh", ...e.command]) : e.execute() }))
    }
    // Só números e operadores chegam ao eval. A vírgula decimal volta no resultado.
    function conta(t) {
        const e = t.replace(/^=/, "").trim()
        if (!/^[\d\s.,+\-*\/x()^%]+$/.test(e) || !/\d\s*[%)]?\s*[+\-*\/x^]\s*[\d(.,\-]|\d%/.test(e)) return null
        try {
            const v = eval(e.replace(/,/g, ".").replace(/x/g, "*").replace(/\^/g, "**").replace(/(\d+(?:\.\d+)?)%/g, "($1/100)"))
            if (typeof v !== "number" || !isFinite(v)) return null
            const r = String(parseFloat(v.toPrecision(12))); return e.includes(",") ? r.replace(".", ",") : r
        } catch (_) { return null }
    }
    function web(t) { return { nome: t, sub: "Buscar na web", icone: Apps.icone("zen-beta"), faz: () => Estado.abreSite("https://www.google.com/search?q=" + encodeURIComponent(t)) } }
    // Pacotes do Nix, pelo índice do search.nixos.org. Enquanto a resposta não é do
    // termo digitado, a lista fica apagada e o Enter não vale.
    readonly property var nix: { const m = fonte === "apps" ? campo.text.match(/^\s*nix(o?):(.*)$/i) : null; return m ? { opcoes: m[1] !== "", termo: m[2].trim() } : null }
    readonly property string nixTermo: nix && !nix.opcoes && nix.termo.length > 1 ? nix.termo : ""
    property string nixFeito: ""
    property var nixAchados: []
    property bool nixErro: false
    readonly property bool buscando: nixTermo !== "" && nixTermo !== nixFeito
    onNixTermoChanged: if (nixTermo !== "") espera.restart(); else espera.stop()
    Timer { id: espera; interval: 350; onTriggered: { if (!p.buscando) return; if (leNix.running) { restart(); return } leNix.termo = p.nixTermo; leNix.running = true } }
    Process {
        id: leNix; property string termo: ""
        command: ["timeout", "10", "nh", "search", "--json", "--limit", "20", "packages", "--", termo]
        stdout: StdioCollector {
            onStreamFinished: {
                try { p.nixAchados = JSON.parse(text).results; p.nixErro = false } catch (_) { p.nixAchados = []; p.nixErro = true }
                p.nixFeito = leNix.termo; lista.currentIndex = 0
            }
        }
    }
    function siteNix(tipo, t) { return "https://search.nixos.org/" + tipo + "?channel=unstable&query=" + encodeURIComponent(t) }
    function abreNix(tipo, t, sub) { const u = siteNix(tipo, t); return { nome: t, sub, icone: Apps.icone("zen-beta"), site: u, faz: () => Estado.abreSite(u) } }
    function pacote(a) {
        const n = a.package_attr_name, tiling = casa + "/.config/tiling/"
        return { nome: n, sub: a.package_description ?? "", tecla: a.package_pversion ?? "", site: siteNix("packages", n),
            faz: m => Estado.roda(m & Qt.ControlModifier ? [tiling + "tui.sh", tiling + "nix-testa.sh", n] : ["wl-copy", "--", n]) }
    }
    readonly property var achados: {
        if (fonte !== "apps") return filtrados
        if (nix) {
            if (nix.opcoes) return nix.termo ? [abreNix("options", nix.termo, "Opções do NixOS, no search.nixos.org")] : []
            if (nixTermo === "") return []
            if (nixAchados.length > 0) return nixAchados.map(pacote)
            return buscando ? [] : [abreNix("packages", nixTermo, nixErro ? "A busca falhou. Abrir no search.nixos.org" : "Nenhum pacote. Abrir no search.nixos.org")]
        }
        const t = campo.text.trim(), r = conta(t)
        if (t.startsWith("?")) return t.length > 1 ? [web(t.slice(1).trim())] : []
        if (r !== null) return [{ nome: r, sub: "Enter copia o resultado", tecla: "=", faz: () => Estado.roda(["wl-copy", "--", r]) }]
        return filtrados.length === 0 && t !== "" ? [web(t)] : filtrados
    }
    readonly property var filtrados: itens.map((i, k) => ({ i, k, n: Math.max(Apps.pontos(i.nome, campo.text), Apps.pontos(i.tecla ?? "", campo.text) * 0.95, Apps.pontos(i.sub ?? "", campo.text) * 0.4, (i.extra && campo.text.length > 1 && Apps.limpa(i.extra).includes(Apps.limpa(campo.text))) ? 30 : 0) }))
        .filter(x => x.n > 0).sort((a, b) => b.n - a.n || (fonte === "apps" ? a.i.nome.localeCompare(b.i.nome) : a.k - b.k)).map(x => x.i)
    implicitWidth: 540; implicitHeight: 64 + Math.max(1, Math.min(6, achados.length)) * 50 + 8 + (dica.visible ? 26 : 0)
    function executa(m) {
        if (certo) { limpa(); return }
        if (buscando) return
        const i = achados[lista.currentIndex]; Estado.fechar(); if (i) Qt.callLater(i.faz, m ?? 0) }

    Process {
        running: p.fonte === "atalhos"; command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const nomes = { Return: "Enter", Escape: "Esc", minus: "-", equal: "=", Space: "Espaço", "code:49": "`" }
                p.binds = JSON.parse(text).filter(b => b.description).map(b => {
                    const k = b.key || "code:" + b.keycode
                    const t = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]].filter(m => b.modmask & m[0]).map(m => m[1]).concat(nomes[k] ?? k).join("+")
                    return { nome: b.description, tecla: t, extra: p.outros(b.description), faz: () => Estado.roda(["bash", "-c", "sleep 0.25; hyprctl eval \"$1\"", "_", `executa_atalho(${JSON.stringify(b.description)})`]) }
                })
            }
        }
    }
    Process {
        running: p.fonte === "copias"; command: ["cliphist", "list"]
        stdout: StdioCollector { onStreamFinished: p.copias = text.split("\n").filter(l => l).slice(0, 200) }
    }
    Process {
        running: p.fonte === "projetos"; command: [p.casa + "/.config/tiling/projetos.sh", "lista"]
        stdout: StdioCollector { onStreamFinished: p.projetos = text.split("\n").filter(l => l) }
    }
    // Os estados mudam enquanto a lista está aberta; a seleção segue o agente.
    Process {
        id: leAgentes; running: p.fonte === "agentes"; command: [p.casa + "/.config/tiling/agentes.sh", "lista"]
        property string ultimo: ""
        stdout: StdioCollector {
            onStreamFinished: {
                if (text === leAgentes.ultimo) return
                leAgentes.ultimo = text
                const antes = lista.currentIndex > 0 ? p.achados[lista.currentIndex] : null
                p.agentes = JSON.parse(text || "[]")
                lista.currentIndex = antes ? Math.max(0, p.achados.findIndex(a => a.id === antes.id)) : 0
            }
        }
    }
    Timer { running: p.fonte === "agentes"; interval: 1500; repeat: true; onTriggered: leAgentes.running = true }
    Icone { x: 22; y: 21; text: "\uf002"; color: Tema.fraco }
    Texto {
        id: limpar; visible: p.apaga && p.itens.length > 0
        anchors { right: parent.right; rightMargin: 22 } y: 22; font.pixelSize: 12; color: p.certo ? Tema.atual.cores[0] : ml.containsMouse ? Tema.acento : Tema.fraco; text: p.certo ? "Apagar todas? Enter confirma" : "Limpar tudo"
        MouseArea { id: ml; anchors { fill: parent; margins: -8 } hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.limpa() }
    }
    TextInput {
        id: campo; focus: true
        x: 52; y: 18; width: parent.width - (limpar.visible ? limpar.implicitWidth + 90 : 76); height: 24; clip: true
        color: Tema.texto; font.family: Tema.fonte; font.pixelSize: 16; selectionColor: Tema.acento; verticalAlignment: TextInput.AlignVCenter
        onTextChanged: { lista.currentIndex = 0; p.certo = false }
        Keys.priority: Keys.BeforeItem
        Keys.onPressed: e => { // Ctrl+O: a página do pacote
            const i = p.achados[lista.currentIndex]
            if (e.key !== Qt.Key_O || !(e.modifiers & Qt.ControlModifier) || !i || !i.site || p.buscando) return
            e.accepted = true; const u = i.site; Estado.fechar(); Estado.abreSite(u) }
        Keys.onDeletePressed: e => { if (!p.apaga) { e.accepted = false; return } if (e.modifiers & Qt.ControlModifier) p.limpa(); else { const i = lista.currentIndex; p.remove(p.achados[i]); lista.currentIndex = Math.min(i, p.achados.length - 1) } }
        Keys.onDownPressed: { p.certo = false; lista.incrementCurrentIndex() } Keys.onUpPressed: { p.certo = false; lista.decrementCurrentIndex() }
        Keys.onReturnPressed: e => p.executa(e.modifiers); Keys.onEnterPressed: e => p.executa(e.modifiers); Keys.onEscapePressed: Estado.fechar()
        Texto { anchors.fill: parent; visible: campo.text === ""; font.pixelSize: 16; color: Tema.fraco; text: ({ apps: "Programa, conta, ? web ou nix: pacote…", atalhos: "Buscar atalhos…", janelas: "Buscar janelas…", avisos: "Buscar avisos…", copias: "Buscar no que você copiou…", projetos: "Abrir projeto…", agentes: "Ir para um agente…" })[p.fonte] }
    }
    Rectangle { x: 14; y: 56; width: parent.width - 28; height: 1; color: Tema.cartao2 }
    Texto { visible: p.achados.length === 0; x: 52; y: 76; text: p.buscando ? "Buscando…" : p.nix && p.nix.termo.length < 2 ? (p.nix.opcoes ? "Digite uma opção do NixOS" : "Digite o nome de um pacote") : campo.text !== "" ? "Nada encontrado" : p.fonte === "avisos" ? "Nenhum aviso" : "Nada por aqui"; color: Tema.fraco }
    ListView {
        id: lista; x: 8; y: 64; width: parent.width - 16; height: parent.height - 72 - (dica.visible ? 26 : 0); clip: true
        opacity: p.buscando ? 0.4 : 1; model: p.achados; highlightMoveDuration: 140; boundsBehavior: Flickable.StopAtBounds
        highlight: Rectangle { radius: 16; color: Tema.cartao2; Rectangle { x: 4; width: 3; height: 22; radius: 2; color: Tema.acento; anchors.verticalCenter: parent.verticalCenter } }
        delegate: Item {
            id: li; required property var modelData; required property int index
            width: lista.width; height: 50
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: lista.currentIndex = li.index; onClicked: { lista.currentIndex = li.index; p.certo = false; p.executa() } }
            Rectangle {
                visible: !!li.modelData.cor; x: 22; width: 9; height: 9; radius: 5; color: li.modelData.cor ?? "transparent"; anchors.verticalCenter: parent.verticalCenter
                SequentialAnimation on opacity { running: !!li.modelData.pisca; loops: Animation.Infinite; NumberAnimation { to: 0.3; duration: 700 } NumberAnimation { to: 1; duration: 700 } }
            }
            IconImage { id: ic; visible: !!li.modelData.icone; x: 18; anchors.verticalCenter: parent.verticalCenter; implicitSize: 28; source: li.modelData.icone ?? ""; asynchronous: true }
            Column {
                x: li.modelData.icone ? 58 : li.modelData.cor ? 46 : 20; width: parent.width - x - (tc.visible ? tc.width + 24 : 16) - (bx.visible ? 30 : 0); anchors.verticalCenter: parent.verticalCenter
                Texto { width: parent.width; text: li.modelData.nome; font.pixelSize: 14; font.weight: Font.Medium }
                Texto { width: parent.width; text: li.modelData.sub ?? ""; visible: text !== ""; font.pixelSize: 11; color: Tema.fraco }
            }
            Botao { id: bx; visible: p.apaga; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } implicitWidth: 30; implicitHeight: 30; color: "transparent"; icone: "\uf00d"; tam: 12; onClicou: p.remove(li.modelData) }
            Rectangle {
                id: tc; visible: !!li.modelData.tecla; anchors { right: parent.right; rightMargin: p.apaga ? 44 : 14; verticalCenter: parent.verticalCenter }
                width: tt.implicitWidth + 18; height: 24; radius: 8; color: Tema.cartao2
                Texto { id: tt; anchors.centerIn: parent; text: li.modelData.tecla ?? ""; font.pixelSize: 11; color: li.modelData.cor ?? Tema.acento }
            }
        }
    }
    Texto { id: dica; visible: p.fonte === "projetos" || (p.nixTermo !== "" && p.nixAchados.length > 0) || (p.fonte === "copias" && !p.certo && p.achados.some(i => i.tecla)); x: 22; anchors { bottom: parent.bottom; bottomMargin: 12 } font.pixelSize: 11; color: Tema.fraco
        text: p.fonte === "copias" ? "Caminho: Ctrl+Enter copia o conteúdo · Shift+Enter abre   ·   Link: Ctrl+Enter abre" : p.fonte !== "projetos" ? "Enter copia o nome   ·   Ctrl+Enter testa no terminal   ·   Ctrl+O abre no site" : "Enter terminal   ·   Ctrl+Enter herdr   ·   Shift+Enter Zed   ·   Ctrl+Shift+Enter nvim" }
}
