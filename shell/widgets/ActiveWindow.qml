import QtQuick
import Quickshell.Wayland
import qs.cards
import qs.components
import qs.config

// The title of the focused window. Point at it for the whole title and the app.
Item {
    implicitWidth: Config.vertical ? label.height : label.width
    implicitHeight: Config.vertical ? label.width : label.height
    Label {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, 260)
        rotation: Config.vertical ? 90 : 0
        text: ToplevelManager.activeToplevel?.title ?? "Desktop"
        color: Theme.subtext
        leftPadding: Config.vertical ? 0 : 4
        rightPadding: Config.vertical ? 0 : 8
    }
    HoverTip { card: WindowCard {} }
}
