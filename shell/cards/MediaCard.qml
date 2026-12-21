import QtQuick
import qs.components
import qs.config
import qs.services

// Pointing at the music: cover, where it is in the song, and the buttons
Row {
    id: root
    spacing: 14
    readonly property var p: Player.active
    Shaped {
        width: 96; height: 96; radius: Theme.radius
        color: Theme.card
        clip: true
        Image { id: art; anchors.fill: parent; source: root.p?.trackArtUrl ?? ""; sourceSize: Qt.size(192, 192); fillMode: Image.PreserveAspectCrop }
        Icon { anchors.centerIn: parent; visible: art.status !== Image.Ready; text: "music_note"; size: 40; color: Theme.accent }
    }
    Column {
        width: 220
        spacing: 3
        anchors.verticalCenter: parent.verticalCenter
        Label { width: parent.width; text: Player.title; font.bold: true; font.pixelSize: Theme.fs + 1 }
        Label { width: parent.width; text: Player.artist; color: Theme.subtext }
        Item { width: 1; height: 6 }
        // Where we are in the song
        Rectangle {
            width: parent.width; height: 4; radius: 2
            color: Theme.tint
            visible: (root.p?.length ?? 0) > 0
            Rectangle { height: parent.height; radius: 2; color: Theme.accent; width: parent.width * Math.min(1, (root.p?.position ?? 0) / Math.max(1, root.p?.length ?? 1)) }
        }
        Timer { interval: 1000; repeat: true; running: root.p?.isPlaying ?? false; onTriggered: root.p.positionChanged() }
        Row {
            spacing: 4
            topPadding: 4
            Button { implicitWidth: 36; icon: "skip_previous"; onClicked: root.p?.previous() }
            Button { implicitWidth: 44; icon: root.p?.isPlaying ? "pause" : "play_arrow"; active: true; onClicked: root.p?.togglePlaying() }
            Button { implicitWidth: 36; icon: "skip_next"; onClicked: root.p?.next() }
        }
    }
}
