import QtQuick
Item {
    readonly property bool som: Estado.osd === "volume"
    readonly property real v: som ? Estado.volume : Estado.brilho
    implicitWidth: 300; implicitHeight: 44
    Deslizante {
        x: 8; anchors.verticalCenter: parent.verticalCenter; width: 236; implicitHeight: 28
        valor: v; apagado: som && Estado.mudo
        icone: som ? (Estado.mudo ? "\uf026" : "\uf028") : "\uf185"
        onMoveu: n => som ? Estado.poeVolume(n) : Estado.poeBrilho(n)
    }
    Texto { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } text: Math.round(v * 100); font.weight: Font.DemiBold }
}
