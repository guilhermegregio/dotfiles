import QtQuick
import Quickshell
import Quickshell.Wayland
// Cápsula discreta à direita: CPU e RAM, que abrem o btop, e os PRs esperando a
// minha revisão, que abrem o gh-dash.
PanelWindow {
    anchors { top: true; right: true }
    margins { top: 6; right: 14 }
    implicitWidth: caixa.width; implicitHeight: 30
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "ilha-canto"
    color: "transparent"
    component Medida: Row {
        property alias icone: ic.text; property alias valor: tx.text; property alias cor: ic.color
        spacing: 6; anchors.verticalCenter: parent.verticalCenter
        Icone { id: ic; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
        Texto { id: tx; font.pixelSize: 12; color: Tema.fraco; anchors.verticalCenter: parent.verticalCenter }
    }
    Rectangle {
        id: caixa; anchors.right: parent.right
        width: l.implicitWidth + 28; height: 30; radius: 15; color: Tema.base
        Row {
            id: l; anchors.centerIn: parent; spacing: 14
            Medida { id: prs; visible: Estado.prs > 0; icone: "\uf407"; valor: Estado.prs; cor: Tema.atual.cores[2] }
            // Acima de 85% o ícone fica vermelho.
            Medida { icone: "\uf2db"; valor: Math.round(Estado.cpu * 100) + "%"; cor: Estado.cpu > 0.85 ? "#f38ba8" : Tema.atual.cores[3] }
            Medida { icone: "\uefc5"; valor: Estado.ram.toFixed(1) + "G"; cor: Estado.ramCheia > 0.85 ? "#f38ba8" : Tema.atual.cores[1] }
        }
        Rectangle { anchors.fill: parent; radius: 15; color: "#ffffff"; opacity: t.containsMouse ? 0.08 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        MouseArea { id: t; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: e => Estado.roda([Quickshell.env("HOME") + "/.config/tiling/tui.sh", prs.visible && e.x < l.x + prs.width + 7 ? "gh-dash" : "btop"]) }
    }
}
