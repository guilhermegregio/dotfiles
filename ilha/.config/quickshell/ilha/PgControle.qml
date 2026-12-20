import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Widgets
Item {
    id: p
    readonly property var t: Estado.tocador
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property var ligados: Bluetooth.devices.values.filter(d => d.connected)
    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi)
    readonly property var rede: wifi ? wifi.networks.values.find(r => r.connected) : null
    readonly property string tiling: Quickshell.env("HOME") + "/.config/tiling/"
    // O endereço da rota padrão: deixa de fora Docker e Tailscale.
    property string ip: ""
    property bool copiado: false
    Process {
        id: leIp; command: ["ip", "-j", "-4", "route", "show", "default"]
        stdout: StdioCollector { onStreamFinished: { try { p.ip = JSON.parse(text)[0].prefsrc ?? "" } catch (e) { p.ip = "" } } }
    }
    Timer { interval: 3000; repeat: true; triggeredOnStart: true; running: true; onTriggered: leIp.running = true }
    Timer { id: volta; interval: 1500; onTriggered: p.copiado = false }
    implicitWidth: 500; implicitHeight: col.implicitHeight + 28
    Column {
        id: col; x: 14; y: 14; width: parent.width - 28; spacing: 10
        Row {
            spacing: 10
            Column {
                spacing: 10
                Azulejo { icone: "\uf1eb"; titulo: "Wi-Fi"; aceso: Networking.wifiEnabled; estado: !Networking.wifiEnabled ? "Desligado" : rede ? rede.name : "Sem rede"
                    onLigar: Networking.wifiEnabled = !Networking.wifiEnabled
                    onAbrir: { Estado.fechar(); Estado.roda([p.tiling + "tui.sh", "nmtui"]) } }
                Azulejo { icone: "\uf293"; titulo: "Bluetooth"; aceso: bt ? bt.enabled : false
                    estado: !bt || !bt.enabled ? "Desligado" : ligados.length ? ligados.map(d => d.name).join(", ") : "Nada conectado"
                    onLigar: Estado.modo = "bluetooth"; onAbrir: Estado.modo = "bluetooth" }
            }
            ClippingRectangle {
                width: 212; height: 122; radius: 24; color: Tema.cartao
                Image { anchors.fill: parent; source: t ? t.trackArtUrl : ""; fillMode: Image.PreserveAspectCrop; opacity: 0.35; asynchronous: true }
                Column {
                    x: 14; y: 12; width: parent.width - 28
                    Texto { width: parent.width; text: t ? t.trackTitle || "Sem título" : "Nada tocando"; font.weight: Font.DemiBold }
                    Texto { width: parent.width; text: t ? t.trackArtist || t.identity : ""; font.pixelSize: 11; color: Tema.fraco }
                }
                Row {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 20 }
                    spacing: 8; visible: !!t
                    Botao { implicitWidth: 34; implicitHeight: 34; color: "transparent"; icone: "\uf048"; tam: 13; onClicou: t.previous() }
                    Botao { implicitWidth: 36; implicitHeight: 36; aceso: true; color: Tema.texto; icone: t && t.isPlaying ? "\uf04c" : "\uf04b"; tam: 13; onClicou: t.togglePlaying() }
                    Botao { implicitWidth: 34; implicitHeight: 34; color: "transparent"; icone: "\uf051"; tam: 13; onClicou: t.next() }
                }
                Rectangle {
                    x: 14; width: parent.width - 28; height: 3; radius: 2; color: "#33ffffff"; anchors { bottom: parent.bottom; bottomMargin: 11 }
                    visible: !!t && t.lengthSupported && t.length > 0
                    Rectangle { height: 3; radius: 2; color: Tema.texto; width: t && t.length > 0 ? parent.width * Math.min(1, t.position / t.length) : 0 }
                    Timer { running: !!t && t.isPlaying; interval: 1000; repeat: true; onTriggered: t.positionChanged() }
                }
            }
        }
        Row {
            spacing: 10
            Azulejo { icone: "\uf186"; titulo: "Não perturbe"; aceso: Estado.foco; estado: Estado.foco ? "Avisos em silêncio" : "Desligado"; onLigar: Estado.foco = !Estado.foco; onAbrir: Estado.foco = !Estado.foco }
            Row {
                spacing: 8
                Botao { implicitWidth: 47; implicitHeight: 56; radius: 24; icone: "\uf11c"; onClicou: Estado.roda([p.tiling + "luz-teclado.sh", "ciclo"]) }
                Botao { implicitWidth: 47; implicitHeight: 56; radius: 24; icone: "\uf111"; aceso: Estado.gravando; onClicou: { Estado.fechar(); Estado.roda([p.tiling + "gravar.sh"]) } }
                Botao { implicitWidth: 47; implicitHeight: 56; radius: 24; icone: "\uf023"; onClicou: { Estado.fechar(); Estado.roda([Quickshell.env("HOME") + "/.config/hypr/bloqueia.sh"]) } }
                Botao { implicitWidth: 47; implicitHeight: 56; radius: 24; icone: "\uf011"; onClicou: Estado.modo = "energia" }
            }
        }
        component Barra: Rectangle {
            property alias nome: r.text; default property alias resto: dentro.data
            width: col.width; height: 72; radius: 22; color: Tema.cartao
            Texto { id: r; x: 16; y: 9; font.pixelSize: 12; font.weight: Font.DemiBold }
            Item { id: dentro; x: 10; y: 31; width: parent.width - 20; height: 30 }
        }
        Barra { nome: "Tela"; Deslizante { width: parent.width; icone: "\uf185"; valor: Estado.brilho; onMoveu: v => Estado.poeBrilho(v) } }
        Barra { nome: "Som"; Deslizante { width: parent.width; icone: Estado.mudo ? "\uf026" : "\uf028"; apagado: Estado.mudo; valor: Estado.volume; onMoveu: v => Estado.poeVolume(v) } }
        component Medida: Rectangle {
            id: md; property string icone; property string valor; property color cor: Tema.texto; signal clicou()
            width: ml.implicitWidth + 26; height: 32; radius: 16; color: mm.containsMouse ? Tema.cartao2 : Tema.cartao
            MouseArea { id: mm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: md.clicou() }
            Row { id: ml; anchors.centerIn: parent; spacing: 8
                Icone { text: md.icone; font.pixelSize: 13; color: md.cor; anchors.verticalCenter: parent.verticalCenter }
                Texto { text: md.valor; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter } }
        }
        Row {
            spacing: 8
            function btop() { Estado.fechar(); Estado.roda([p.tiling + "tui.sh", "btop"]) }
            Medida { icone: "\uf2db"; cor: Tema.atual.cores[3]; valor: Math.round(Estado.cpu * 100) + "%"; onClicou: parent.btop() }
            Medida { icone: "\uefc5"; cor: Tema.atual.cores[1]; valor: Estado.ram.toFixed(1) + " GB"; onClicou: parent.btop() }
            Medida { visible: UPower.displayDevice.isLaptopBattery; icone: UPower.onBattery ? "\uf241" : "\uf1e6"; cor: Tema.atual.cores[2]; valor: Math.round(UPower.displayDevice.percentage * 100) + "%" }
            Repeater {
                model: SystemTray.items
                Rectangle {
                    id: bj; required property var modelData
                    width: 32; height: 32; radius: 16; color: mb.containsMouse ? Tema.cartao2 : Tema.cartao
                    IconImage { anchors.centerIn: parent; implicitSize: 16; source: bj.modelData.icon }
                    MouseArea {
                        id: mb; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor
                        onClicked: m => {
                            const i = bj.modelData
                            if (i.hasMenu && (m.button === Qt.RightButton || i.onlyMenu)) { const q = bj.mapToItem(null, 0, bj.height); i.display(bj.QsWindow.window, q.x, q.y) }
                            else { i.activate(); Estado.fechar() }
                        }
                    }
                }
            }
        }
        Rectangle {
            width: parent.width; height: 32; radius: 16; color: mi.containsMouse && p.ip ? Tema.cartao2 : Tema.cartao
            MouseArea { id: mi; anchors.fill: parent; enabled: p.ip !== ""; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: { Estado.roda(["wl-copy", p.ip]); p.copiado = true; volta.restart() } }
            Row { x: 13; spacing: 8; anchors.verticalCenter: parent.verticalCenter
                Icone { text: "\uf0ac"; font.pixelSize: 13; color: Tema.acento; anchors.verticalCenter: parent.verticalCenter }
                Texto { text: "IP na rede local"; font.pixelSize: 12; color: Tema.fraco; anchors.verticalCenter: parent.verticalCenter }
                Texto { text: p.ip || "Sem rede"; font.pixelSize: 12; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter } }
            Texto { visible: p.ip !== ""; text: p.copiado ? "Copiado" : "Copiar"; font.pixelSize: 11; color: Tema.acento; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } }
        }
        Rectangle { width: parent.width; height: 1; color: Tema.cartao2 }
        Item {
            width: parent.width; height: 16
            Texto { text: "Avisos"; font.pixelSize: 11; color: Tema.fraco }
            Texto {
                anchors.right: parent.right; visible: Estado.historico.length > 0; font.pixelSize: 11; color: Tema.acento; text: "Ver todos (" + Estado.historico.length + ")"
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Estado.modo = "avisos" }
            }
        }
        Texto { visible: Estado.historico.length === 0; text: "Nenhum aviso"; font.pixelSize: 12 }
        Repeater {
            model: Estado.historico.slice(0, 3)
            Rectangle {
                required property var modelData
                width: col.width; height: 46; radius: 16; color: Tema.cartao
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { const a = parent.modelData; Estado.fechar(); Estado.abreAviso(a) } }
                Column { x: 14; width: parent.width - 60; anchors.verticalCenter: parent.verticalCenter
                    Texto { width: parent.width; text: modelData.titulo; font.pixelSize: 12; font.weight: Font.DemiBold }
                    Texto { width: parent.width; text: modelData.corpo.replace(/\n/g, " "); font.pixelSize: 11; color: Tema.fraco } }
                Botao { anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter } implicitWidth: 32; implicitHeight: 32; color: "transparent"; icone: "\uf00d"; tam: 12; onClicou: Estado.tiraAviso(modelData) }
            }
        }
    }
}
