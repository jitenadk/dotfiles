import QtQuick
import qs.components
import qs.config
import qs.services

// What the middle island shows when volume or brightness changes (when: services/Osd.qml).
// Point at it to keep it; scroll or click on the bar to change the level, click the icon to mute.
Row {
    id: root
    readonly property real value: Osd.bright ? Brightness.value : Audio.muted ? 0 : Audio.volume
    function setTo(v) { Osd.bright ? Brightness.set(Math.max(0.01, v)) : Audio.setVolume(v); }
    spacing: 12
    HoverHandler { onHoveredChanged: Osd.held = hovered }
    WheelHandler { onWheel: e => Osd.bright ? (e.angleDelta.y > 0 ? Brightness.up() : Brightness.down()) : (e.angleDelta.y > 0 ? Audio.up() : Audio.down()) }
    Icon {
        anchors.verticalCenter: parent.verticalCenter
        text: Osd.bright ? "light_mode" : Audio.icon
        color: Theme.accent
        filled: true
        TapHandler { enabled: !Osd.bright; onTapped: Audio.toggleMute() }
    }
    Item {
        anchors.verticalCenter: parent.verticalCenter
        width: 190; height: 20
        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width; height: 6; radius: 3
            color: Theme.tint
            Rectangle {
                width: parent.width * Math.min(1, root.value)
                height: parent.height; radius: 3
                color: Theme.accent
                Behavior on width { NumberAnimation { duration: Theme.dur(220); easing.type: Easing.OutCubic } }
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: e => root.setTo(e.x / width)
            onPositionChanged: e => { if (pressed) root.setTo(Math.max(0, Math.min(1, e.x / width))); }
        }
    }
    Label {
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        text: Math.round(root.value * 100)
        font.family: Theme.mono
        color: Theme.subtext
        horizontalAlignment: Text.AlignRight
    }
}
