import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// The desktop: wallpaper (cross-fades when changed) and the home clock
PanelWindow {
    id: root
    visible: Config.wallpaper.enabled
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "myshell-background"
    color: Theme.bg

    // Two pictures take turns, so a new wallpaper fades and settles in over the old one
    readonly property string source: Config.wallpaper.path ? "file://" + Config.expand(Config.wallpaper.path) : ""
    property bool useB: false
    onSourceChanged: (useB ? a : b).source = source
    component Paper: Image {
        id: paper
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(root.width, 0)
        asynchronous: true
        property bool front: false
        opacity: front && status === Image.Ready ? 1 : 0
        scale: front ? 1 : 1.04
        Behavior on opacity { NumberAnimation { duration: Theme.dur(900); easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.dur(1400); easing.type: Easing.OutCubic } }
        onStatusChanged: if (status === Image.Ready && source == root.source && !front) {
            root.useB = paper === b; a.front = paper === a; b.front = paper === b;
        }
    }
    Paper { id: a; front: true; Component.onCompleted: source = root.source }
    Paper { id: b }

    // Home: a large clock in the bottom left, over a soft shade for contrast
    Rectangle {
        visible: Config.wallpaper.clock
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: parent.height * 0.5
        gradient: Gradient {
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: Qt.alpha("black", 0.42) }
        }
    }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Column {
        visible: Config.wallpaper.clock
        anchors {
            left: parent.left; bottom: parent.bottom
            leftMargin: Config.inset("left") + 64
            bottomMargin: Config.inset("bottom") + 56
        }
        spacing: 2
        layer.enabled: true
        layer.effect: MultiEffect { shadowEnabled: true; shadowBlur: 0.9; shadowOpacity: 0.45; shadowVerticalOffset: 3 }

        Label {
            text: Qt.formatDate(clock.date, "dddd").toUpperCase()
            font { family: Theme.mono; pixelSize: 15; letterSpacing: 6 }
            color: Theme.accent
            leftPadding: 6
        }
        Row {
            id: time
            readonly property string h: Qt.formatTime(clock.date, Config.appearance.clock24 ? "HH" : "h")
            readonly property string m: Qt.formatTime(clock.date, "mm")
            spacing: 0
            component Digits: Text {
                font { family: Config.appearance.font; pixelSize: 150; weight: Font.Light; letterSpacing: -4 }
                color: "white"
            }
            Digits { text: time.h }
            Digits { text: ":"; color: Theme.accent; font.weight: Font.Thin; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: -8 }
            Digits {
                id: minutes
                text: time.m
                // A new minute rises into place
                onTextChanged: rise.restart()
                transform: Translate { id: lift }
                SequentialAnimation {
                    id: rise
                    PropertyAction { target: minutes; property: "opacity"; value: 0 }
                    PropertyAction { target: lift; property: "y"; value: 18 }
                    ParallelAnimation {
                        NumberAnimation { target: minutes; property: "opacity"; to: 1; duration: Theme.dur(500) }
                        NumberAnimation { target: lift; property: "y"; to: 0; duration: Theme.dur(700); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring }
                    }
                }
            }
        }
        Label {
            text: Qt.formatDate(clock.date, "d MMMM yyyy")
            font.pixelSize: 22
            color: Qt.alpha("white", 0.85)
            leftPadding: 6
        }
        // Weather and what's playing, when there is any
        Row {
            spacing: 18
            topPadding: 14
            leftPadding: 6
            Row {
                visible: Weather.ready
                spacing: 6
                Icon { text: Weather.icon; color: "white"; anchors.verticalCenter: parent.verticalCenter }
                Label { text: Math.round(Weather.temperature) + "°  " + Weather.description; color: Qt.alpha("white", 0.85); anchors.verticalCenter: parent.verticalCenter }
            }
            Row {
                visible: Player.active?.isPlaying ?? false
                spacing: 6
                Icon { text: "graphic_eq"; color: Theme.secondary; anchors.verticalCenter: parent.verticalCenter }
                Label {
                    width: Math.min(implicitWidth, 420)
                    text: Player.title + (Player.artist ? "  ·  " + Player.artist : "")
                    color: Qt.alpha("white", 0.85)
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
