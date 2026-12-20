import QtQuick
// Botão redondo. `aceso` usa a cor do tema.
Rectangle {
    id: b
    property string icone; property bool aceso: false; property real tam: 15
    signal clicou()
    implicitWidth: 44; implicitHeight: 44; radius: height / 2
    color: aceso ? Tema.acento : toque.containsMouse ? Tema.cartao2 : Tema.cartao
    Behavior on color { ColorAnimation { duration: 150 } }
    scale: toque.pressed ? 0.93 : 1
    Behavior on scale { NumberAnimation { duration: 120 } }
    Icone { anchors.centerIn: parent; text: b.icone; font.pixelSize: b.tam; color: b.aceso ? "#111111" : Tema.texto }
    MouseArea { id: toque; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicou() }
}
