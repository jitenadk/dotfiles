import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services

ColumnLayout {
    id: root
    anchors { fill: parent; margins: 18 }
    spacing: 12
    SystemClock { id: clock; precision: SystemClock.Minutes }
    component Toggle: Button {
        property string hint
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: 54
        base: Theme.surface
    }
    RowLayout {
        Column {
            Layout.fillWidth: true
            Label { text: Qt.formatDateTime(clock.date, "HH:mm"); font.pixelSize: 34; font.bold: true; color: Theme.accent }
            Label { text: Qt.formatDateTime(clock.date, "dddd, d MMMM"); color: Theme.subtext }
        }
        Button { icon: "settings"; base: Theme.surface; implicitWidth: 42; implicitHeight: 42; onClicked: Panels.toggle("settings") }
        Button { icon: "power_settings_new"; tint: Theme.error; base: Theme.surface; implicitWidth: 42; implicitHeight: 42; onClicked: Panels.toggle("session") }
    }
    GridLayout {
        columns: 2; columnSpacing: 8; rowSpacing: 8
        Toggle { icon: Net.icon; text: Net.name.slice(0, 14); active: Net.wired || Net.active !== null; onClicked: Net.toggleWifi() }
        Toggle { icon: Net.btIcon; text: (Net.btDevice?.name ?? "Bluetooth").slice(0, 14); active: Net.bluetooth; onClicked: Net.toggleBluetooth() }
        Toggle { icon: Audio.micMuted ? "mic_off" : "mic"; text: "Microphone"; active: !Audio.micMuted; onClicked: Audio.toggleMic() }
        Toggle {
            icon: "do_not_disturb_on"; text: "Quiet"
            active: Config.notifications.doNotDisturb
            onClicked: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb
        }
    }
    Slider { Layout.fillWidth: true; icon: Audio.icon; value: Audio.muted ? 0 : Audio.volume; onMoved: v => Audio.setVolume(v) }
    Slider { Layout.fillWidth: true; visible: Brightness.available; icon: "brightness_medium"; value: Brightness.value; onMoved: v => Brightness.set(v) }
    Rectangle {
        Layout.fillWidth: true
        visible: Player.active !== null
        implicitHeight: 84
        radius: Theme.radius
        color: Theme.surface
        clip: true
        Image { id: art; x: 12; y: 12; width: 60; height: 60; source: Player.active?.trackArtUrl ?? ""; sourceSize: Qt.size(120, 120); fillMode: Image.PreserveAspectCrop }
        Icon { anchors.centerIn: art; visible: art.status !== Image.Ready; text: "music_note"; size: 30; color: Theme.accent }
        Column {
            anchors { left: art.right; right: controls.left; margins: 10; verticalCenter: parent.verticalCenter }
            Label { width: parent.width; text: Player.title; font.bold: true }
            Label { width: parent.width; text: Player.artist; color: Theme.subtext }
        }
        Row {
            id: controls
            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            Button { implicitWidth: 34; icon: "skip_previous"; onClicked: Player.active.previous() }
            Button { implicitWidth: 34; icon: Player.active?.isPlaying ? "pause" : "play_arrow"; active: true; onClicked: Player.active.togglePlaying() }
            Button { implicitWidth: 34; icon: "skip_next"; onClicked: Player.active.next() }
        }
    }
    RowLayout {
        Label { Layout.fillWidth: true; text: "Notifications"; font.bold: true }
        Button { visible: Notifs.all.length > 0; text: "Clear"; implicitHeight: 28; onClicked: Notifs.clear() }
    }
    ListView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 8
        model: Notifs.all
        delegate: NotificationCard { required property var modelData; notif: modelData; width: ListView.view.width }
        Label { anchors.centerIn: parent; visible: parent.count === 0; text: "All caught up"; color: Theme.subtext }
    }
}
