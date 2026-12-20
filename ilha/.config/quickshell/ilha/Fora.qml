import QtQuick
import Quickshell
import Quickshell.Wayland
// Com a ilha aberta, clicar fora fecha.
PanelWindow {
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    visible: Estado.modo !== ""
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "ilha-fora"
    color: "transparent"
    MouseArea { anchors.fill: parent; onClicked: Estado.fechar() }
}
