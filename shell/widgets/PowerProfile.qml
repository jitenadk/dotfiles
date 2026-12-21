import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Power saver, balanced or performance. Click for the next.
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: Toggles.profileIcon
    active: Toggles.profileName !== "Balanced"
    onClicked: Toggles.nextProfile()
    tip: "Power: " + Toggles.profileName + "  ·  click to change"
}
