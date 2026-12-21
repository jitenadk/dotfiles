import QtQuick
import qs.components
import qs.config
import qs.services

// What the middle island shows when volume or brightness changes
Row {
    readonly property real value: Osd.bright ? Brightness.value : Audio.muted ? 0 : Audio.volume
    spacing: 12
    Icon { anchors.verticalCenter: parent.verticalCenter; text: Osd.bright ? "light_mode" : Audio.icon; color: Theme.accent; filled: true }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 190; height: 6; radius: 3
        color: Theme.tint
        Rectangle {
            width: parent.width * Math.min(1, parent.parent.value)
            height: parent.height; radius: 3
            color: Theme.accent
            Behavior on width { NumberAnimation { duration: Theme.dur(220); easing.type: Easing.OutCubic } }
        }
    }
    Label {
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        text: Math.round(parent.value * 100)
        font.family: Theme.mono
        color: Theme.subtext
        horizontalAlignment: Text.AlignRight
    }
}
