import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
// Cantos da tela arredondados. Só desenho: o clique atravessa.
PanelWindow {
    id: j
    readonly property int raio: 14
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ilha-cantos"
    color: "transparent"
    mask: Region {}
    Repeater {
        model: 4
        Shape {
            required property int index
            width: j.raio; height: j.raio
            x: index % 2 ? j.width - width : 0; y: index > 1 ? j.height - height : 0
            rotation: [0, 90, 270, 180][index]
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "black"; strokeWidth: -1
                startX: 0; startY: 0
                PathLine { x: j.raio; y: 0 }
                PathArc { x: 0; y: j.raio; radiusX: j.raio; radiusY: j.raio; direction: PathArc.Counterclockwise }
                PathLine { x: 0; y: 0 }
            }
        }
    }
}
