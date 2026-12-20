import QtQuick
import Quickshell
Item {
    id: p
    property int eu: 0
    property int certo: -1 // ação aguardando a segunda confirmação
    onEuChanged: certo = -1
    readonly property var acoes: [
        { i: "\uf023", n: "Bloquear", c: [Quickshell.env("HOME") + "/.config/hypr/bloqueia.sh"] }, { i: "\uf186", n: "Suspender", c: ["systemctl", "suspend"] },
        { i: "\uf2f5", n: "Sair", c: ["uwsm", "stop"] }, { i: "\uf2f9", n: "Reiniciar", c: ["systemctl", "reboot"] }, { i: "\uf011", n: "Desligar", c: ["systemctl", "poweroff"] }]
    function vai(i) {
        eu = i
        if (i > 1 && certo !== i) { certo = i; return }
        const c = acoes[i].c; Estado.fechar(); Estado.roda(c) }
    implicitWidth: 470; implicitHeight: 116; focus: true
    Keys.onLeftPressed: eu = (eu + 4) % 5; Keys.onRightPressed: eu = (eu + 1) % 5
    Keys.onReturnPressed: vai(eu); Keys.onEnterPressed: vai(eu); Keys.onEscapePressed: Estado.fechar()
    Row {
        anchors.centerIn: parent; spacing: 16
        Repeater {
            model: p.acoes
            Column {
                id: c; required property var modelData; required property int index
                spacing: 7; width: 72
                Botao { anchors.horizontalCenter: parent.horizontalCenter; implicitWidth: 54; implicitHeight: 54; tam: 18; icone: c.modelData.i; aceso: p.eu === c.index; onClicou: p.vai(c.index) }
                Texto { anchors.horizontalCenter: parent.horizontalCenter; text: p.certo === c.index ? "Confirmar?" : c.modelData.n; font.pixelSize: 11; color: p.certo === c.index ? Tema.atual.cores[0] : p.eu === c.index ? Tema.texto : Tema.fraco }
            }
        }
    }
}
