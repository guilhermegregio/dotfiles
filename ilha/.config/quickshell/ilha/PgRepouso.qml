import QtQuick
import Quickshell
import Quickshell.Services.UPower
Item {
    implicitWidth: linha.implicitWidth + 32; implicitHeight: 30
    SystemClock { id: rel; precision: SystemClock.Minutes }
    component Ponto: Rectangle {
        width: 7; height: 7; radius: 4; anchors.verticalCenter: parent.verticalCenter
        SequentialAnimation on opacity { running: visible; loops: Animation.Infinite; NumberAnimation { to: 0.35; duration: 800 } NumberAnimation { to: 1; duration: 800 } }
    }
    Row {
        id: linha; anchors.centerIn: parent; spacing: 8
        Ponto { visible: Estado.gravando; color: "#f38ba8" }
        Ponto { visible: Estado.lendoTeclas; color: "#f9e2af" }
        Icone { visible: Estado.foco; text: "\uf186"; font.pixelSize: 11; color: Tema.fraco; anchors.verticalCenter: parent.verticalCenter }
        Texto { text: Qt.locale("pt_BR").toString(rel.date, "ddd d MMM").replace(/\./g, ""); color: Tema.fraco; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
        Texto { text: Qt.formatTime(rel.date, "HH:mm"); font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
        Icone { visible: UPower.onBattery && UPower.displayDevice.percentage < 0.2; text: "\uf243"; font.pixelSize: 12; color: "#f38ba8"; anchors.verticalCenter: parent.verticalCenter }
    }
}
