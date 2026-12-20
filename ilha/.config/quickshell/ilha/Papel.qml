import QtQuick
import Quickshell
import Quickshell.Wayland
// Papel de parede desenhado pela própria ilha, com transição suave.
PanelWindow {
    id: fundo
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "ilha-papel"
    color: Tema.atual.fundo
    property string alvo: Tema.papel
    onAlvoChanged: { const n = a.opacity > 0.5 ? b : a; const f = alvo ? "file://" + alvo : ""; if (n.source == f && n.status === Image.Ready) troca(n, n === a ? b : a); else n.source = f }
    Component.onCompleted: a.source = alvo ? "file://" + alvo : ""
    function troca(nova, velha) { nova.z = 1; velha.z = 0; nova.opacity = 1; apaga.alvo = velha; apaga.restart() }
    Timer { id: apaga; property var alvo; interval: 650; onTriggered: if (alvo) alvo.opacity = 0 }
    component Foto: Image {
        anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; opacity: 0
        sourceSize: Qt.size(parent.width, parent.height)
        Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.InOutQuad } }
    }
    Foto { id: a; onStatusChanged: if (status === Image.Ready) fundo.troca(a, b) }
    Foto { id: b; onStatusChanged: if (status === Image.Ready) fundo.troca(b, a) }
}
