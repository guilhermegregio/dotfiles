import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: janela
    readonly property bool ativa: Estado.telaAtiva === "" ? screen === Quickshell.screens[0] : screen.name === Estado.telaAtiva
    readonly property string modo: ativa ? Estado.visivel : "repouso"
    readonly property var paginas: ({
        repouso: pRepouso, midia: pMidia, areas: pAreas, osd: pOsd, aviso: pAviso, controle: pControle,
        bluetooth: pBluetooth, apps: pLista, atalhos: pLista, janelas: pLista, avisos: pLista, copias: pLista, projetos: pLista, agentes: pLista, videos: pVideos, processos: pProcessos, temas: pTemas, papeis: pPapeis, energia: pEnergia
    })
    anchors.top: true
    implicitWidth: 980; implicitHeight: 640
    exclusiveZone: 42
    color: "transparent"
    mask: Region { item: corpo }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ilha"
    WlrLayershell.keyboardFocus: ativa && Estado.modo !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Component { id: pRepouso; PgRepouso {} }
    Component { id: pMidia; PgMidia {} }
    Component { id: pAreas; PgAreas {} }
    Component { id: pOsd; PgOsd {} }
    Component { id: pAviso; PgAviso {} }
    Component { id: pControle; PgControle {} }
    Component { id: pBluetooth; PgBluetooth {} }
    Component { id: pLista; PgLista { fonte: janela.modo } }
    Component { id: pVideos; PgVideos {} }
    Component { id: pProcessos; PgProcessos {} }
    Component { id: pTemas; PgTemas {} }
    Component { id: pPapeis; PgPapeis {} }
    Component { id: pEnergia; PgEnergia {} }

    RectangularShadow {
        anchors.fill: corpo; radius: corpo.radius; blur: 34; spread: 1; offset.y: 8
        color: Qt.rgba(0, 0, 0, janela.modo === "repouso" ? 0.35 : 0.6)
    }
    ClippingRectangle {
        id: corpo
        y: 6; anchors.horizontalCenter: parent.horizontalCenter
        color: Tema.base
        width: folha.item ? folha.item.implicitWidth : 110
        height: folha.item ? folha.item.implicitHeight : 30
        radius: Math.min(height / 2, 26)
        onWidthChanged: Estado.largura = width
        // A mola é o que dá a sensação de "ilha": passa um pouco e volta.
        Behavior on width { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 0.7 } }
        Behavior on height { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 0.7 } }

        HoverHandler { onHoveredChanged: { if (hovered) { sai.stop(); Estado.telaAtiva = janela.screen.name; Estado.mouse = true } else sai.restart() } }
        Timer { id: sai; interval: 220; onTriggered: Estado.mouse = false }
        MouseArea { anchors.fill: parent; enabled: Estado.modo === ""; onClicked: Estado.alternar("controle") }

        FocusScope {
            anchors.fill: parent; focus: true
            Keys.onEscapePressed: Estado.fechar()
            Loader {
                id: folha
                anchors { top: parent.top; horizontalCenter: parent.horizontalCenter } focus: true // nasce do topo
                sourceComponent: janela.paginas[janela.modo]
                onLoaded: { entra.restart(); item.forceActiveFocus() }
                NumberAnimation { id: entra; target: folha; property: "opacity"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic }
            }
        }
    }
}
