import QtQuick
// Cartão com botão à esquerda, título e estado. O ícone liga; o corpo abre detalhes.
Rectangle {
    id: a
    property string icone; property string titulo; property string estado; property bool aceso: false
    signal ligar(); signal abrir()
    implicitWidth: 250; implicitHeight: 56; radius: 28
    color: corpo.containsMouse ? Tema.cartao2 : Tema.cartao
    Behavior on color { ColorAnimation { duration: 150 } }
    MouseArea { id: corpo; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: a.abrir() }
    Botao { id: bt; x: 8; anchors.verticalCenter: parent.verticalCenter; implicitWidth: 40; implicitHeight: 40; icone: a.icone; aceso: a.aceso; color: aceso ? Tema.acento : Tema.cartao2; onClicou: a.ligar() }
    Column {
        anchors { left: bt.right; leftMargin: 12; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        spacing: 1
        Texto { width: parent.width; text: a.titulo; font.weight: Font.DemiBold }
        Texto { width: parent.width; text: a.estado; font.pixelSize: 11; color: Tema.fraco }
    }
}
