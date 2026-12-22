import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Power saver, balanced or performance. Click for the next (that turns auto off),
// right click to go back to auto.
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: Power.icon
    active: Power.profile !== 1
    onClicked: Power.next()
    onRightClicked: Power.setAuto()
    tip: "Power: " + Power.name + (Power.auto ? " (auto, " + Power.reason + ")" : "") + "  ·  click to change, right click for auto"
}
