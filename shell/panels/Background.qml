import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

PanelWindow {
    visible: Config.wallpaper.enabled
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "myshell-background"
    color: Theme.bg
    Image {
        anchors.fill: parent
        source: Config.wallpaper.path ? "file://" + Config.expand(Config.wallpaper.path) : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(parent.width, 0)
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.dur(500) } }
    }
}
