import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
FocusScope {
    id: p
    implicitWidth: 760; implicitHeight: 186
    FolderListModel {
        id: pasta; folder: "file://" + (Quickshell.env("ILHA_PAPEIS") || Quickshell.env("HOME") + "/Imagens/Wallpapers")
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]; showDirs: false
        onStatusChanged: if (status === FolderListModel.Ready) for (let i = 0; i < count; i++) if (get(i, "filePath") === Tema.papel) { fila.currentIndex = i; fila.positionViewAtIndex(i, ListView.Center) }
    }
    Texto { x: 20; y: 13; text: "Papel de parede"; font.pixelSize: 14; font.weight: Font.DemiBold }
    Texto { anchors { right: parent.right; rightMargin: 20 } y: 15; text: Tema.atual.nome; font.pixelSize: 11; color: Tema.fraco }
    Texto { visible: pasta.count === 0; anchors.centerIn: parent; text: "Coloque imagens em ~/Imagens/Wallpapers"; color: Tema.fraco }
    Carrossel {
        id: fila; focus: true; x: 10; y: 46; width: parent.width - 20; height: 98; larg: 158; model: pasta
        onEscolheu: if (pasta.count) Tema.papel = pasta.get(currentIndex, "filePath")
        delegate: ClippingRectangle {
            id: c; required property string filePath; required property int index
            readonly property bool eu: ListView.isCurrentItem
            width: 158; height: eu ? 94 : 82; anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            radius: 14; color: Tema.cartao; border.width: eu ? 2 : 0; border.color: Tema.acento; opacity: eu ? 1 : 0.6
            Behavior on height { NumberAnimation { duration: 200 } }
            Image { anchors.fill: parent; source: "file://" + c.filePath; sourceSize: Qt.size(320, 190); fillMode: Image.PreserveAspectCrop; asynchronous: true }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { fila.currentIndex = c.index; fila.escolheu() } }
        }
    }
    Texto { anchors { left: parent.left; leftMargin: 20; bottom: parent.bottom; bottomMargin: 13 } font.pixelSize: 11; color: Tema.fraco; text: pasta.count ? pasta.get(fila.currentIndex, "fileName") ?? "" : "" }
    Texto { anchors { right: parent.right; rightMargin: 20; bottom: parent.bottom; bottomMargin: 13 } font.pixelSize: 11; color: Tema.fraco; text: (fila.currentIndex + 1) + "/" + pasta.count + "  ·  Enter aplica" }
}
