import QtQuick
import QtQuick.Effects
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
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Column {
        visible: Config.wallpaper.clock
        anchors { right: parent.right; bottom: parent.bottom; rightMargin: Config.inset("right") + 48; bottomMargin: Config.inset("bottom") + 40 }
        layer.enabled: true
        layer.effect: MultiEffect { shadowEnabled: true; shadowBlur: 1; shadowOpacity: 0.6 }
        Text {
            anchors.right: parent.right
            text: Qt.formatTime(clock.date, Config.appearance.clock24 ? "HH:mm" : "h:mm")
            font { family: Config.appearance.font; pixelSize: 96; weight: Font.Light }
            color: "white"
        }
        Text {
            anchors.right: parent.right
            text: Qt.formatDate(clock.date, "dddd, d MMMM")
            font { family: Config.appearance.font; pixelSize: 22 }
            color: Theme.accent
        }
    }
}
