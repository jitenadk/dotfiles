import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Pick a colour from the screen; its hex code is copied
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "colorize"
    onClicked: Quickshell.execDetached(["hyprpicker", "-a"])
    tip: "Pick a colour  ·  Super + Shift + C"
}
