import QtQuick
import Quickshell.Wayland
import qs.components
import qs.config

Item {
    implicitWidth: Config.vertical ? label.height : label.width
    implicitHeight: Config.vertical ? label.width : label.height
    Label {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, 320)
        rotation: Config.vertical ? 90 : 0
        text: ToplevelManager.activeToplevel?.title ?? "Desktop"
        color: Theme.subtext
    }
}
