import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Click: screenshot of an area. Right click: the whole screen.
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    readonly property string script: Quickshell.shellPath("../hypr/scripts/screenshot.sh")
    icon: "screenshot_region"
    onClicked: Quickshell.execDetached([script, "area"])
    onRightClicked: Quickshell.execDetached([script, "screen"])
    tip: "Screenshot  ·  right click for the whole screen"
}
