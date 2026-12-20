import QtQuick
import Quickshell
import Quickshell.Widgets
Item {
    readonly property var n: Estado.ultimo
    implicitWidth: 420; implicitHeight: Math.max(64, txt.implicitHeight + 26)
    Rectangle {
        id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; width: 38; height: 38; radius: 19; color: Tema.cartao2
        Icone { anchors.centerIn: parent; text: "\uf0f3"; color: Tema.acento; visible: im.status !== Image.Ready }
        IconImage { id: im; anchors.centerIn: parent; implicitSize: 24; source: n ? n.icone : "" }
    }
    Column {
        id: txt; spacing: 2
        anchors { left: ic.right; leftMargin: 12; right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
        Texto { width: parent.width; text: n ? n.titulo : ""; font.weight: Font.DemiBold }
        Texto { width: parent.width; text: n ? n.corpo : ""; font.pixelSize: 12; color: Tema.fraco; wrapMode: Text.Wrap; maximumLineCount: 3; visible: text !== "" }
    }
    MouseArea {
        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => { const a = n; Estado.fechar(); if (m.button === Qt.LeftButton) Estado.abreAviso(a) }
    }
}
