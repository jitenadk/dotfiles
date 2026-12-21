import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Clipboard history
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "content_paste"
    onClicked: Panels.toggle("launcher", ";")
    tip: "Clipboard  ·  Super + V"
}
