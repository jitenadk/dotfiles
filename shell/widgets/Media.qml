import QtQuick
import qs.cards
import qs.components
import qs.config
import qs.services

// What's playing. Click: play/pause. Right click: next. Hidden when nothing plays.
Button {
    id: root
    readonly property bool shown: Player.active !== null
    implicitHeight: Config.bar.thickness - 8
    implicitWidth: Config.vertical ? implicitHeight : row.implicitWidth + 18
    onClicked: Player.active.togglePlaying()
    onRightClicked: Player.active.next()
    tipCard: MediaCard {}
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 7
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 22; height: 22; radius: 11
            color: Qt.alpha(Theme.secondary, 0.22)
            Icon { anchors.centerIn: parent; size: 16; text: Player.active?.isPlaying ? "pause" : "play_arrow"; color: Theme.secondary; filled: true }
        }
        Label {
            visible: !Config.vertical
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 200)
            text: Player.title
            color: Theme.subtext
        }
    }
}
