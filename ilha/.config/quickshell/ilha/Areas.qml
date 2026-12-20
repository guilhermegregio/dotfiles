import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
// Workspaces com os ícones dos apps de cada um.
Row {
    spacing: 4
    Repeater {
        model: ScriptModel { values: Hyprland.workspaces.values.filter(w => w.id > 0).sort((a, b) => a.id - b.id); objectProp: "id" }
        Rectangle {
            id: w
            required property var modelData
            readonly property bool atual: modelData.id === Estado.area
            width: l.implicitWidth + 18; height: 28; radius: 14
            color: atual ? Tema.acento : t.containsMouse ? Tema.cartao2 : "transparent"
            Behavior on color { ColorAnimation { duration: 180 } }
            MouseArea { id: t; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: w.modelData.activate() }
            Row {
                id: l; anchors.centerIn: parent; spacing: 5
                Texto { text: w.modelData.id; font.weight: Font.DemiBold; font.pixelSize: 12; color: w.atual ? "#111111" : Tema.texto; anchors.verticalCenter: parent.verticalCenter }
                Repeater {
                    model: w.modelData.toplevels.values.slice(0, 4)
                    IconImage { required property var modelData; implicitSize: 16; anchors.verticalCenter: parent.verticalCenter; source: Apps.icone(modelData.wayland ? modelData.wayland.appId : (modelData.lastIpcObject.class ?? "")) }
                }
            }
        }
    }
}
