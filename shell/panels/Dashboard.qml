import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import qs.components
import qs.config
import qs.services

// Drops from the top: time and weather, calendar, music, and the computer's health
RowLayout {
    id: root
    anchors { fill: parent; margins: 18 }
    spacing: 14
    Component.onCompleted: SysInfo.users++
    Component.onDestruction: SysInfo.users--
    SystemClock { id: clock; precision: SystemClock.Seconds }

    component Card: Rectangle {
        Layout.fillHeight: true
        radius: Theme.radius
        color: Theme.surface
    }

    // Time and weather
    Card {
        Layout.preferredWidth: 250
        Column {
            anchors { fill: parent; margins: 16 }
            spacing: 4
            Label { text: Qt.formatTime(clock.date, Config.appearance.clock24 ? "HH:mm" : "h:mm AP"); font.pixelSize: 46; font.bold: true; color: Theme.accent }
            Label { text: Qt.formatDate(clock.date, "dddd, d MMMM"); color: Theme.subtext }
            Item { width: 1; height: 14 }
            Row {
                visible: Weather.ready
                spacing: 10
                Icon { text: Weather.icon; size: 40; color: Theme.secondary; filled: true }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Label { text: Math.round(Weather.temperature) + Weather.unit + "  " + Weather.description; font.bold: true }
                    Label { text: Weather.place; color: Theme.subtext; font.pixelSize: Theme.fs - 1 }
                }
            }
            Row {
                visible: Weather.ready
                topPadding: 10
                spacing: 14
                Repeater {
                    model: Weather.days.slice(1)
                    Column {
                        required property var modelData
                        spacing: 2
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(new Date(modelData.date), "ddd"); color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.iconFor(modelData.code, true); size: 22 }
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(modelData.high) + "° " + Math.round(modelData.low) + "°"; font.pixelSize: Theme.fs - 2 }
                    }
                }
            }
            Label {
                visible: !Weather.ready
                width: parent.width
                wrapMode: Text.Wrap
                color: Theme.subtext
                text: !Config.weather.city ? "Set your city in Settings > Extras to see the weather." : Weather.error || "Getting the weather…"
            }
        }
    }

    Card {
        Layout.preferredWidth: 256
        Calendar { anchors { fill: parent; margins: 14 } }
    }

    // Music
    Card {
        Layout.fillWidth: true
        Layout.minimumWidth: 220
        readonly property var player: Player.active
        Timer { interval: 1000; repeat: true; running: parent.player?.isPlaying ?? false; onTriggered: parent.player.positionChanged() }
        Image {
            id: art
            anchors.fill: parent
            source: parent.player?.trackArtUrl ?? ""
            fillMode: Image.PreserveAspectCrop
            opacity: 0.25
            visible: status === Image.Ready
        }
        Column {
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 16 }
            spacing: 6
            Icon { anchors.horizontalCenter: parent.horizontalCenter; visible: !parent.parent.player; text: "music_off"; size: 40; color: Theme.subtext }
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Player.title; font.bold: true; font.pixelSize: Theme.fs + 2 }
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Player.artist; color: Theme.subtext }
            Rectangle {
                visible: (parent.parent.player?.length ?? 0) > 0
                width: parent.width; height: 4; radius: 2
                color: Theme.surfaceHigh
                Rectangle { height: parent.height; radius: 2; color: Theme.accent; width: parent.width * Math.min(1, (parent.parent.parent.player?.position ?? 0) / (parent.parent.parent.player?.length || 1)) }
            }
            Row {
                visible: parent.parent.player !== null
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6
                Button { icon: "skip_previous"; implicitWidth: 40; onClicked: Player.active.previous() }
                Button { icon: Player.active?.isPlaying ? "pause" : "play_arrow"; active: true; implicitWidth: 52; implicitHeight: 40; onClicked: Player.active.togglePlaying() }
                Button { icon: "skip_next"; implicitWidth: 40; onClicked: Player.active.next() }
            }
        }
    }

    // Health of the computer
    Card {
        Layout.preferredWidth: 200
        component Meter: Column {
            property string label
            property real value
            property string detail
            width: parent.width
            spacing: 3
            Row {
                width: parent.width
                Label { width: parent.width / 2; text: parent.parent.label; font.pixelSize: Theme.fs - 1 }
                Label { width: parent.width / 2; horizontalAlignment: Text.AlignRight; text: parent.parent.detail; color: Theme.subtext; font.pixelSize: Theme.fs - 1 }
            }
            Rectangle {
                width: parent.width; height: 6; radius: 3; color: Theme.surfaceHigh
                Rectangle { height: parent.height; radius: 3; width: parent.width * Math.min(1, parent.parent.value); color: parent.parent.value > 0.85 ? Theme.error : Theme.accent
                    Behavior on width { NumberAnimation { duration: Theme.dur(400) } } }
            }
        }
        Column {
            anchors { fill: parent; margins: 16 }
            spacing: 12
            Meter { label: "CPU"; value: SysInfo.cpu; detail: Math.round(SysInfo.cpu * 100) + "%" }
            Meter { label: "Memory"; value: SysInfo.ram; detail: Math.round(SysInfo.ram * 100) + "%" }
            Meter { label: "Disk"; value: SysInfo.disk; detail: Math.round(SysInfo.disk * 100) + "%" }
            Meter { label: "CPU heat"; value: SysInfo.temp / 100; detail: Math.round(SysInfo.temp) + "°C" }
            Label { text: "Up " + SysInfo.uptime; color: Theme.subtext; font.pixelSize: Theme.fs - 1 }
        }
    }
}
