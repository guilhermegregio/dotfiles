import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
// Vídeos de uma pasta, com miniatura. Começa em ~/Vídeos; Tab troca a pasta raiz,
// por uma das sugestões ou digitando um caminho.
FocusScope {
    id: p
    readonly property string casa: Quickshell.env("HOME")
    readonly property string script: casa + "/.config/tiling/videos.sh"
    property string raiz: casa + "/Vídeos"
    property bool trocando: false
    property bool buscando: true
    property var videos: []      // { caminho, nome, pasta, quando, tam, chave }
    property var prontas: ({})   // miniaturas que já existem
    property var pastas: []      // sugestões de raiz
    property var completa: []    // pastas do caminho digitado
    readonly property bool caminho: trocando && /^[~\/]/.test(campo.text)
    function curto(c) { return c.replace(casa, "~") }
    function tamanho(b) { return b > 1e9 ? (b / 1e9).toFixed(1) + " GB" : b > 1e6 ? Math.round(b / 1e6) + " MB" : Math.max(1, Math.round(b / 1e3)) + " KB" }
    readonly property var itens: caminho ? completa : trocando ? pastas : videos
    readonly property var achados: caminho ? completa : itens.map((i, k) => ({ i, k, n: Math.max(Apps.pontos(i.nome, campo.text), Apps.pontos(i.pasta ?? "", campo.text) * 0.5) })).filter(x => x.n > 0).sort((a, b) => b.n - a.n || a.k - b.k).map(x => x.i)
    readonly property var atual: achados[lista.currentIndex] ?? null
    implicitWidth: 860; implicitHeight: 420

    function abreRaiz(r) { trocando = false; campo.text = ""; if (r !== raiz) { videos = []; buscando = true; raiz = r } }
    function alterna() { trocando = !trocando; campo.text = ""; lista.currentIndex = 0 }
    function executa() {
        if (!atual) return
        if (trocando) { abreRaiz(atual.caminho); return }
        const c = atual.caminho; Estado.fechar(); Estado.roda(["xdg-open", c])
    }
    function tab() {
        if (!caminho) { alterna(); return }
        if (atual) { campo.text = curto(atual.caminho) + "/"; campo.cursorPosition = campo.text.length }
    }

    Process {
        running: true; command: [p.script, "lista", p.raiz]
        onCommandChanged: { running = false; running = true }
        stdout: StdioCollector {
            onStreamFinished: {
                p.videos = text.split("\n").filter(l => l).map(l => {
                    const c = l.split("\t"), cam = c.slice(2).join("\t"), d = cam.slice(0, cam.lastIndexOf("/"))
                    return { caminho: cam, nome: cam.slice(d.length + 1), pasta: p.curto(d), quando: new Date(c[0] * 1000), tam: p.tamanho(+c[1]), chave: Qt.md5(cam + c[0]) }
                }); p.buscando = false
            }
        }
    }
    Process {
        running: true; command: [p.script, "miniaturas", p.raiz]
        onCommandChanged: { running = false; running = true }
        stdout: SplitParser { onRead: k => { p.prontas[k] = true; junta.start() } }
    }
    Timer { id: junta; interval: 120; onTriggered: p.prontasChanged() }
    Process {
        running: true; command: [p.casa + "/.config/tiling/projetos.sh", "lista"]
        stdout: StdioCollector {
            onStreamFinished: p.pastas = ["/Vídeos", "/Vídeos/Gravações", "/Downloads", "/code", ""].map(x => p.casa + x).concat(text.split("\n").filter(l => l).map(l => l.split("\t")[0]))
                .map(c => ({ caminho: c, nome: c === p.casa ? "~ (pasta pessoal)" : c.split("/").pop(), pasta: p.curto(c) }))
        }
    }
    Process {
        id: completador; command: [p.script, "pastas", campo.text]
        stdout: StdioCollector { onStreamFinished: p.completa = text.split("\n").filter(l => l).map(c => ({ caminho: c, nome: c.split("/").pop(), pasta: p.curto(c) })) }
    }

    Icone { x: 22; y: 21; text: p.trocando ? "\uf07b" : "\uf03d"; color: Tema.fraco }
    TextInput {
        id: campo; focus: true
        x: 52; y: 18; width: parent.width - chip.width - 90; height: 24; clip: true
        color: Tema.texto; font.family: Tema.fonte; font.pixelSize: 16; selectionColor: Tema.acento; verticalAlignment: TextInput.AlignVCenter
        onTextChanged: { lista.currentIndex = 0; if (p.caminho) { completador.running = false; completador.running = true } }
        Keys.priority: Keys.BeforeItem
        Keys.onTabPressed: p.tab()
        Keys.onDownPressed: lista.incrementCurrentIndex(); Keys.onUpPressed: lista.decrementCurrentIndex()
        Keys.onReturnPressed: p.executa(); Keys.onEnterPressed: p.executa()
        Keys.onEscapePressed: p.trocando ? p.alterna() : Estado.fechar()
        Keys.onPressed: e => {
            if (!(e.modifiers & Qt.ControlModifier) || p.trocando || !p.atual) return
            const c = p.atual.caminho
            if (e.key === Qt.Key_C) { Estado.roda(["bash", "-c", "printf 'file://%s\\n' \"$1\" | wl-copy --type text/uri-list && notify-send -t 2000 'Vídeo copiado' \"$2\"", "_", encodeURI(c), p.atual.nome]); Estado.fechar(); e.accepted = true }
            else if (e.key === Qt.Key_O) { Estado.roda([p.casa + "/.config/tiling/tui.sh", "yazi", c]); Estado.fechar(); e.accepted = true }
        }
        Texto { anchors.fill: parent; visible: campo.text === ""; font.pixelSize: 16; color: Tema.fraco; text: p.trocando ? "Escolha a pasta, ou digite ~/caminho" : "Buscar vídeos…" }
    }
    Rectangle {
        id: chip; anchors { right: parent.right; rightMargin: 16 } y: 15; width: ct.implicitWidth + 26; height: 30; radius: 15
        color: p.trocando ? Tema.acento : cm.containsMouse ? Tema.cartao2 : Tema.cartao
        Texto { id: ct; anchors.centerIn: parent; font.pixelSize: 12; color: p.trocando ? "#111111" : Tema.texto; text: "\u2009" + p.curto(p.raiz) }
        MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: p.alterna() }
    }
    Rectangle { x: 14; y: 56; width: parent.width - 28; height: 1; color: Tema.cartao2 }
    Texto { visible: p.achados.length === 0; x: 28; y: 78; color: Tema.fraco; text: p.trocando ? "Nenhuma pasta" : p.buscando ? "Procurando…" : campo.text !== "" ? "Nada encontrado" : "Nenhum vídeo em " + p.curto(p.raiz) }
    ListView {
        id: lista; x: 8; y: 64; width: p.trocando ? parent.width - 16 : 466; height: 308; clip: true
        model: p.achados; highlightMoveDuration: 140; boundsBehavior: Flickable.StopAtBounds
        highlight: Rectangle { radius: 16; color: Tema.cartao2; Rectangle { x: 4; width: 3; height: 22; radius: 2; color: Tema.acento; anchors.verticalCenter: parent.verticalCenter } }
        delegate: Item {
            id: li; required property var modelData; required property int index
            width: lista.width; height: 51
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: lista.currentIndex = li.index; onClicked: { lista.currentIndex = li.index; p.executa() } }
            ClippingRectangle {
                id: mini; visible: !p.trocando; x: 16; anchors.verticalCenter: parent.verticalCenter; width: 62; height: 36; radius: 8; color: Tema.cartao
                Icone { anchors.centerIn: parent; text: "\uf03d"; font.pixelSize: 12; color: Tema.fraco }
                Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(124, 72); source: p.prontas[li.modelData.chave] ? "file://" + p.casa + "/.cache/ilha/videos/" + li.modelData.chave + ".jpg" : "" }
            }
            Column {
                x: p.trocando ? 24 : 90; width: parent.width - x - 14; anchors.verticalCenter: parent.verticalCenter
                Texto { width: parent.width; text: li.modelData.nome; font.pixelSize: 13; font.weight: Font.Medium }
                Texto { width: parent.width; text: li.modelData.pasta; font.pixelSize: 11; color: Tema.fraco; elide: Text.ElideMiddle }
            }
        }
    }
    Column {
        visible: !p.trocando && !!p.atual; x: 490; y: 72; width: 352; spacing: 8
        ClippingRectangle {
            width: 352; height: 198; radius: 18; color: Tema.cartao
            Icone { anchors.centerIn: parent; text: "\uf03d"; font.pixelSize: 34; color: Tema.cartao2 }
            Image { anchors.fill: parent; fillMode: Image.PreserveAspectFit; asynchronous: true; source: p.atual && p.prontas[p.atual.chave] ? "file://" + p.casa + "/.cache/ilha/videos/" + p.atual.chave + ".jpg" : "" }
        }
        Texto { width: parent.width; text: p.atual ? p.atual.nome ?? "" : ""; font.weight: Font.DemiBold; maximumLineCount: 2; wrapMode: Text.WrapAnywhere }
        Texto { width: parent.width; font.pixelSize: 12; color: Tema.fraco; text: p.atual && p.atual.quando ? Qt.locale("pt_BR").toString(p.atual.quando, "d MMM yyyy, HH:mm") + "  ·  " + p.atual.tam : "" }
    }
    Texto { x: 22; y: 388; font.pixelSize: 11; color: Tema.fraco; text: p.trocando ? "Enter usa a pasta   ·   Tab completa o caminho   ·   Esc volta" : "Enter assiste   ·   Tab troca a pasta   ·   Ctrl+C copia o arquivo   ·   Ctrl+O mostra no yazi" }
    Texto { anchors { right: parent.right; rightMargin: 22 } y: 388; font.pixelSize: 11; color: Tema.fraco; text: p.trocando ? "" : p.achados.length + (p.achados.length === 1 ? " vídeo" : " vídeos") }
}
