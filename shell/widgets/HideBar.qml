import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Slides the bar away; Super + Shift + B brings it back
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "vertical_align_top"
    onClicked: Panels.barHidden = true
    tip: "Hide the bar  ·  Super + Shift + B"
}
