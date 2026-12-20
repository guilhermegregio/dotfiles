import QtQuick
import Quickshell
// Aparece ao passar o mouse: música, relógio, semana e workspaces.
Item {
    readonly property var t: Estado.tocador
    implicitWidth: 560; implicitHeight: 150
    SystemClock { id: rel; precision: SystemClock.Minutes }
    Capa { id: capa; x: 14; y: 14; width: 76; height: 76 }
    Column {
        anchors { left: capa.right; leftMargin: 14; top: capa.top; topMargin: 2 }
        width: 210; spacing: 1
        Texto { width: parent.width; text: t ? t.trackTitle || "Sem título" : "Nada tocando"; font.pixelSize: 14; font.weight: Font.DemiBold }
        Texto { width: parent.width; text: t ? t.trackArtist || t.identity : "Abra uma música ou vídeo"; font.pixelSize: 11; color: Tema.fraco }
        Row {
            topPadding: 5; x: -8; spacing: 2; visible: !!t
            Botao { implicitWidth: 32; implicitHeight: 32; color: "transparent"; icone: "\uf048"; tam: 12; onClicou: t.previous() }
            Botao { implicitWidth: 32; implicitHeight: 32; color: "transparent"; icone: t && t.isPlaying ? "\uf04c" : "\uf04b"; tam: 13; onClicou: t.togglePlaying() }
            Botao { implicitWidth: 32; implicitHeight: 32; color: "transparent"; icone: "\uf051"; tam: 12; onClicou: t.next() }
        }
    }
    Column {
        anchors { right: parent.right; rightMargin: 20; top: capa.top }
        spacing: 4; width: 220
        Texto { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(rel.date, "HH:mm"); font.pixelSize: 26; font.weight: Font.DemiBold }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            Repeater {
                model: 7
                Rectangle {
                    required property int index
                    readonly property date dia: new Date(rel.date.getFullYear(), rel.date.getMonth(), rel.date.getDate() + index - 3)
                    readonly property bool hoje: index === 3
                    width: 31; height: 38; radius: 12; color: hoje ? Tema.cartao2 : "transparent"
                    opacity: 1 - Math.abs(index - 3) * 0.2
                    Column {
                        anchors.centerIn: parent; spacing: 1
                        Texto { anchors.horizontalCenter: parent.horizontalCenter; font.pixelSize: 9; color: dia.getDay() === 0 ? "#f38ba8" : Tema.fraco; text: ["DOM", "SEG", "TER", "QUA", "QUI", "SEX", "SÁB"][dia.getDay()] }
                        Texto { anchors.horizontalCenter: parent.horizontalCenter; font.pixelSize: 14; font.weight: hoje ? Font.Bold : Font.Normal; color: hoje ? Tema.acento : Tema.texto; text: dia.getDate() }
                    }
                }
            }
        }
    }
    Rectangle { x: 14; y: 100; width: parent.width - 28; height: 1; color: Tema.cartao2 }
    Areas { anchors.horizontalCenter: parent.horizontalCenter; y: 111 }
}
