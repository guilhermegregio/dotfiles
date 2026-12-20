import QtQuick
// Fila horizontal com o escolhido no centro, usada por temas e papéis.
ListView {
    id: l
    property real larg: 128
    signal escolheu()
    orientation: ListView.Horizontal; spacing: 10; clip: true
    highlightRangeMode: ListView.StrictlyEnforceRange; highlightMoveDuration: 260
    preferredHighlightBegin: (width - larg) / 2; preferredHighlightEnd: (width + larg) / 2
    Keys.onLeftPressed: decrementCurrentIndex(); Keys.onRightPressed: incrementCurrentIndex()
    Keys.onReturnPressed: escolheu(); Keys.onEnterPressed: escolheu(); Keys.onEscapePressed: Estado.fechar()
}
