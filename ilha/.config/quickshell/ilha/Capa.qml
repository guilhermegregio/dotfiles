import QtQuick
import Quickshell.Widgets
ClippingRectangle {
    radius: 14; color: Tema.cartao2
    Icone { anchors.centerIn: parent; text: "\uf001"; color: Tema.fraco; font.pixelSize: parent.height * 0.35 }
    Image { anchors.fill: parent; source: Estado.tocador ? Estado.tocador.trackArtUrl : ""; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(200, 200); asynchronous: true }
}
