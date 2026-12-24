import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// The power profile. The icon shows the one in use; click to pick one in the control center,
// scroll to step through the ones this computer has, right click to go back to auto.
// Hidden when the computer has no power profiles service.
Button {
    visible: Power.available
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: Power.icon
    active: Power.profile !== 1
    onClicked: Panels.toggle("control")
    onRightClicked: Power.setAuto()
    WheelHandler {
        onWheel: e => {
            const c = Power.choices, i = c.indexOf(Power.profile) + (e.angleDelta.y < 0 ? 1 : -1);
            if (i >= 0 && i < c.length) Power.pick(c[i]);
        }
    }
    tip: "Power: " + Power.name + (Power.auto ? " (auto, " + Power.reason + ")" : "")
        + (Power.firmware ? "\nFirmware: " + Power.firmware : "")
        + "\nClick to pick · scroll to change · right click for auto"
}
