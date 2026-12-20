import QtQuick
import Quickshell
import Quickshell.Bluetooth
Item {
    implicitWidth: 420; implicitHeight: col.implicitHeight + 28
    Column {
        id: col; x: 14; y: 14; width: parent.width - 28; spacing: 6
        Item {
            width: parent.width; height: 40
            Botao { implicitWidth: 36; implicitHeight: 36; icone: "\uf060"; tam: 13; onClicou: Estado.modo = "controle" }
            Texto { anchors.centerIn: parent; text: "Bluetooth"; font.pixelSize: 15; font.weight: Font.DemiBold }
            Botao { anchors.right: parent.right; implicitWidth: 36; implicitHeight: 36; icone: "\uf067"; tam: 13; onClicou: { Estado.fechar(); Estado.roda([Quickshell.env("HOME") + "/.config/tiling/tui.sh", "bluetui"]) } }
        }
        Repeater {
            model: ScriptModel { values: Bluetooth.devices.values.filter(d => d.paired).sort((a, b) => b.connected - a.connected || a.name.localeCompare(b.name)) }
            Rectangle {
                id: li; required property var modelData
                width: col.width; height: 50; radius: 18; color: m.containsMouse ? Tema.cartao2 : Tema.cartao
                MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: li.modelData.connected = !li.modelData.connected }
                Icone { x: 18; anchors.verticalCenter: parent.verticalCenter; color: li.modelData.connected ? Tema.acento : Tema.fraco
                    text: ({ "input-keyboard": "\uf11c", "input-mouse": "\udb80\udf7d", "audio-headset": "\uf025", "audio-headphones": "\uf025", "audio-card": "\uf028" })[li.modelData.icon] ?? "\uf293" }
                Column { x: 48; anchors.verticalCenter: parent.verticalCenter
                    Texto { text: li.modelData.name; font.weight: Font.DemiBold }
                    Texto { font.pixelSize: 11; color: Tema.fraco; text: BluetoothDeviceState.toString(li.modelData.state) === "Connecting" ? "Conectando…" : li.modelData.connected ? "Conectado" + (li.modelData.batteryAvailable ? " · " + Math.round(li.modelData.battery * 100) + "%" : "") : "Desconectado" } }
                Rectangle { anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter } width: 8; height: 8; radius: 4; color: Tema.acento; visible: li.modelData.connected }
            }
        }
    }
}
