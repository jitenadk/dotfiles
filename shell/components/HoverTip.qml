import QtQuick
import Quickshell
import qs.services

// Put inside a bar widget: pointing at the widget shows a card under it.
// Set card (any component) for details, or just text for a short tip.
Item {
    id: tip
    property Component card: null
    property string text: ""
    readonly property var win: QsWindow.window
    anchors.fill: parent
    HoverHandler {
        enabled: tip.card !== null || tip.text !== ""
        onHoveredChanged: hovered ? Hover.enter(tip.parent, tip.win, tip.card, tip.text) : Hover.leave(tip.parent)
    }
}
