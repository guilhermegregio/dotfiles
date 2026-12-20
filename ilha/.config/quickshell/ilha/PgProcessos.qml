import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
// Programas em execução e quem ocupa cada porta. Enter pede confirmação e, no
// segundo Enter, encerra; se o programa não sair, um terceiro força.
FocusScope {
    id: p
    readonly property string script: Quickshell.env("HOME") + "/.config/tiling/processos.py"
    property var itens: []
    property bool soPortas: false
    property string certo: ""    // chave à espera da confirmação
    property string saindo: ""   // recebeu o sinal, ainda não sumiu
    property var teimosos: ({})  // não saíram: o próximo Enter força
    function chave(i) { return i.tipo + i.id }
    // Portas altas são passageiras (editores, MCPs) e só poluem; a busca ainda as acha.
    function fixas(i) { return i.portas.filter(x => x < 32768) }
    readonly property var achados: {
        const b = campo.text.replace(/^:/, "").trim(), num = /^\d+$/.test(b)
        const l = itens.filter(i => !soPortas || fixas(i).length).map((i, k) => ({ i, k, n: num ? (i.portas.some(x => String(x) === b) ? 100 : i.portas.some(x => String(x).startsWith(b)) ? 60 : String(i.id) === b ? 50 : 0)
            : Math.max(Apps.pontos(i.nome, b), Apps.pontos(i.sub, b) * 0.6) })).filter(x => x.n > (b === "" ? 0 : 12))
        return l.sort((x, y) => y.n - x.n || (soPortas ? fixas(x.i)[0] - fixas(y.i)[0] : x.k - y.k)).map(x => x.i)
    }
    implicitWidth: 680; implicitHeight: 64 + Math.max(1, Math.min(7, achados.length)) * 50 + 36

    function le() { if (!leitor.running) leitor.running = true }
    function executa() {
        const i = achados[lista.currentIndex]; if (!i) return
        const c = chave(i), forca = !!teimosos[c]
        if (certo !== c && !forca) { certo = c; return }
        certo = ""; saindo = c
        if (i.tipo === "container") Estado.roda([script, "para", i.id])
        else Estado.roda([script, "mata", String(i.id), String(i.inicio)].concat(forca ? ["-9"] : []))
        confere.tentativas = 0; confere.restart()
    }
    // A porta digitada, se for dele; senão, a menor.
    function abrePorta() {
        const i = achados[lista.currentIndex]; if (!i || !i.portas.length) return
        const b = parseInt(campo.text.replace(/^:/, "")), porta = i.portas.includes(b) ? b : i.portas[0]
        Estado.fechar(); Estado.abreSite("http://localhost:" + porta)
    }
    Process {
        id: leitor; running: true; command: [p.script, "lista"]
        stdout: StdioCollector {
            onStreamFinished: {
                const antes = p.achados[lista.currentIndex], pos = lista.currentIndex
                p.itens = JSON.parse(text || "[]")
                if (p.saindo !== "") {
                    if (!p.itens.some(i => p.chave(i) === p.saindo)) { p.saindo = ""; confere.stop() }
                    else if (confere.tentativas >= 4) { p.teimosos[p.saindo] = true; p.teimososChanged(); p.saindo = ""; confere.stop() }
                }
                const n = antes ? p.achados.findIndex(i => p.chave(i) === p.chave(antes)) : 0
                lista.currentIndex = n >= 0 ? n : Math.min(pos, p.achados.length - 1)
            }
        }
    }
    Timer { id: confere; property int tentativas: 0; interval: 900; repeat: true; onTriggered: { tentativas++; p.le() } }

    Icone { x: 22; y: 21; text: "\uf2db"; color: Tema.fraco }
    TextInput {
        id: campo; focus: true
        x: 52; y: 18; width: parent.width - chip.width - 90; height: 24; clip: true
        color: Tema.texto; font.family: Tema.fonte; font.pixelSize: 16; selectionColor: Tema.acento; verticalAlignment: TextInput.AlignVCenter
        onTextChanged: { lista.currentIndex = 0; p.certo = "" }
        Keys.priority: Keys.BeforeItem
        Keys.onTabPressed: { p.soPortas = !p.soPortas; p.certo = ""; lista.currentIndex = 0 }
        Keys.onDownPressed: { p.certo = ""; lista.incrementCurrentIndex() } Keys.onUpPressed: { p.certo = ""; lista.decrementCurrentIndex() }
        Keys.onReturnPressed: p.executa(); Keys.onEnterPressed: p.executa()
        Keys.onEscapePressed: if (p.certo !== "") p.certo = ""; else Estado.fechar()
        Keys.onPressed: e => { if (!(e.modifiers & Qt.ControlModifier)) return; if (e.key === Qt.Key_R) { p.le(); e.accepted = true } else if (e.key === Qt.Key_O) { e.accepted = true; p.abrePorta() } }
        Texto { anchors.fill: parent; visible: campo.text === ""; font.pixelSize: 16; color: Tema.fraco; text: p.soPortas ? "Buscar porta ou programa…" : "Encerrar programa, ou digite a porta…" }
    }
    Rectangle {
        id: chip; anchors { right: parent.right; rightMargin: 16 } y: 15; width: ct.implicitWidth + 26; height: 30; radius: 15
        color: p.soPortas ? Tema.acento : cm.containsMouse ? Tema.cartao2 : Tema.cartao
        Texto { id: ct; anchors.centerIn: parent; font.pixelSize: 12; color: p.soPortas ? "#111111" : Tema.texto; text: "Só portas" }
        MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { p.soPortas = !p.soPortas; p.certo = ""; lista.currentIndex = 0 } }
    }
    Rectangle { x: 14; y: 56; width: parent.width - 28; height: 1; color: Tema.cartao2 }
    Texto { visible: p.achados.length === 0; x: 52; y: 76; color: Tema.fraco; text: p.itens.length === 0 ? "Lendo…" : "Nada encontrado" }
    ListView {
        id: lista; x: 8; y: 64; width: parent.width - 16; height: parent.height - 100; clip: true
        model: p.achados; highlightMoveDuration: 140; boundsBehavior: Flickable.StopAtBounds
        highlight: Rectangle { radius: 16; color: Tema.cartao2; Rectangle { x: 4; width: 3; height: 22; radius: 2; color: Tema.acento; anchors.verticalCenter: parent.verticalCenter } }
        delegate: Item {
            id: li; required property var modelData; required property int index
            readonly property string c: p.chave(modelData)
            readonly property string pede: p.certo === c ? (modelData.tipo === "container" ? "Parar? Enter confirma" : "Encerrar? Enter confirma") : p.saindo === c ? "Encerrando…" : p.teimosos[c] ? "Não saiu. Enter força" : ""
            width: lista.width; height: 50
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onPositionChanged: if (lista.currentIndex !== li.index) { p.certo = ""; lista.currentIndex = li.index }
                onClicked: { lista.currentIndex = li.index; p.executa() } }
            IconImage { visible: li.modelData.classe !== ""; x: 18; anchors.verticalCenter: parent.verticalCenter; implicitSize: 26; asynchronous: true; source: visible ? Apps.icone(li.modelData.classe) : "" }
            Icone { visible: li.modelData.classe === ""; x: 18; width: 26; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 17; color: Tema.fraco; text: li.modelData.tipo === "container" ? "\uf308" : "\uf120" }
            Column {
                x: 56; width: parent.width - x - dir.width - 24; anchors.verticalCenter: parent.verticalCenter
                Texto { width: parent.width; text: li.modelData.nome; font.pixelSize: 14; font.weight: Font.Medium }
                Texto { width: parent.width; text: li.modelData.sub; font.pixelSize: 11; color: Tema.fraco; elide: Text.ElideMiddle }
            }
            Row {
                id: dir; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 8
                Texto { visible: li.pede !== ""; text: li.pede; font.pixelSize: 12; font.weight: Font.DemiBold; color: Tema.atual.cores[0]; anchors.verticalCenter: parent.verticalCenter }
                Repeater {
                    model: li.pede === "" ? p.fixas(li.modelData).slice(0, 3) : []
                    Rectangle { required property var modelData; width: pt.implicitWidth + 16; height: 24; radius: 8; color: Tema.cartao2; anchors.verticalCenter: parent.verticalCenter
                        Texto { id: pt; anchors.centerIn: parent; text: ":" + modelData; font.pixelSize: 11; color: Tema.acento } }
                }
                Texto { visible: li.pede === "" && li.modelData.tipo === "programa"; width: 62; horizontalAlignment: Text.AlignRight; font.pixelSize: 12; color: Tema.fraco; anchors.verticalCenter: parent.verticalCenter
                    text: li.modelData.ram >= 1000 ? (li.modelData.ram / 1024).toFixed(1) + " GB" : li.modelData.ram + " MB" }
                Texto { visible: li.pede === "" && li.modelData.tipo === "programa"; width: 38; horizontalAlignment: Text.AlignRight; font.pixelSize: 12; color: li.modelData.cpu > 60 ? Tema.atual.cores[0] : Tema.fraco; text: li.modelData.cpu + "%"; anchors.verticalCenter: parent.verticalCenter }
            }
        }
    }
    Texto { x: 22; anchors { bottom: parent.bottom; bottomMargin: 12 } font.pixelSize: 11; color: Tema.fraco; text: "Enter encerra, com confirmação   ·   Tab só portas   ·   Ctrl+O abre a porta no navegador   ·   Ctrl+R atualiza" }
}
