import QtQuick
FocusScope {
    id: p
    readonly property var achados: Tema.lista.filter(t => Apps.pontos(t.nome, campo.text) > 0)
    implicitWidth: 640; implicitHeight: 176
    Icone { x: 20; y: 16; text: "\uf002"; color: Tema.fraco; font.pixelSize: 13 }
    TextInput {
        id: campo; focus: true; x: 46; y: 13; width: 300; height: 22; color: Tema.texto; font.family: Tema.fonte; font.pixelSize: 14
        Keys.forwardTo: [fila]
        Texto { anchors.fill: parent; visible: campo.text === ""; text: "Buscar temas…"; color: Tema.fraco; font.pixelSize: 14 }
    }
    Texto { anchors { right: parent.right; rightMargin: 20 } y: 15; font.pixelSize: 11; color: Tema.fraco; text: (fila.currentIndex + 1) + "/" + p.achados.length }
    Carrossel {
        id: fila; x: 10; y: 50; width: parent.width - 20; height: 88; larg: 138; model: p.achados
        Component.onCompleted: { currentIndex = Math.max(0, p.achados.findIndex(t => t.nome === Tema.atual.nome)); positionViewAtIndex(currentIndex, ListView.Center) }
        onEscolheu: { const t = p.achados[currentIndex]; if (t) Tema.aplicar(t.nome) }
        delegate: Rectangle {
            id: c; required property var modelData; required property int index
            readonly property bool eu: ListView.isCurrentItem
            width: 138; height: eu ? 84 : 76; anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            radius: 16; color: modelData.fundo; border.width: eu ? 2 : 0; border.color: Tema.acento
            opacity: eu ? 1 : 0.75
            Behavior on height { NumberAnimation { duration: 200 } }
            Row { anchors.horizontalCenter: parent.horizontalCenter; y: 24; spacing: 5; Repeater { model: c.modelData.cores; Rectangle { required property string modelData; width: 12; height: 12; radius: 6; color: modelData } } }
            Texto { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 11 } text: c.modelData.nome; font.pixelSize: 11; color: c.modelData.nome === "e-ink" ? "#222222" : c.modelData.texto }
            Rectangle { visible: c.modelData.nome === Tema.atual.nome; anchors { right: parent.right; top: parent.top; margins: 8 } width: 6; height: 6; radius: 3; color: c.modelData.acento }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { fila.currentIndex = c.index; fila.escolheu() } }
        }
    }
    Texto { anchors { right: parent.right; rightMargin: 20; bottom: parent.bottom; bottomMargin: 13 } font.pixelSize: 11; color: Tema.fraco; text: "Enter aplica" }
}
