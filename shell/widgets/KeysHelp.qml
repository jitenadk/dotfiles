import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Shows every key
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "keyboard"
    onClicked: Panels.toggle("keys")
    tip: "Keys  ·  Super + /"
}
