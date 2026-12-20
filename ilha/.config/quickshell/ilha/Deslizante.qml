import QtQuick
import Quickshell.Widgets
ClippingRectangle {
    id: d
    property real valor: 0; property string icone; property bool apagado: false
    signal moveu(real v)
    implicitHeight: 30; radius: height / 2; color: "#14ffffff"
    Rectangle {
        height: parent.height; width: Math.max(parent.height, parent.width * d.valor); radius: height / 2
        color: d.apagado ? Tema.fraco : Tema.acento
        Behavior on width { enabled: !area.pressed; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Icone { x: 9; anchors.verticalCenter: parent.verticalCenter; text: d.icone; color: "#111111"; font.pixelSize: 13 }
    }
    MouseArea {
        id: area; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
        function vai(m) { d.moveu(Math.max(0, Math.min(1, m.x / width))) }
        onPressed: m => vai(m); onPositionChanged: m => vai(m)
        onWheel: w => d.moveu(Math.max(0, Math.min(1, d.valor + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
