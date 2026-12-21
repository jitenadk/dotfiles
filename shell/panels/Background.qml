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
    // Settings > Desktop: darken the wallpaper
    Rectangle { anchors.fill: parent; color: "black"; opacity: Config.desktop.dim }

    // Home: a large clock (bottom left by default), over a soft shade for contrast
    readonly property string at: Config.desktop.clockPosition
    readonly property bool atTop: at.startsWith("top")
    readonly property bool atCenter: at === "center"
    readonly property bool atRight: at.endsWith("right")
    Rectangle {
        visible: Config.wallpaper.clock && !root.atCenter
        anchors { left: parent.left; right: parent.right }
        y: root.atTop ? 0 : parent.height * 0.5
        height: parent.height * 0.5
        gradient: Gradient {
            GradientStop { position: 0; color: root.atTop ? Qt.alpha("black", 0.42) : "transparent" }
            GradientStop { position: 1; color: root.atTop ? "transparent" : Qt.alpha("black", 0.42) }
        }
    }
    Rectangle { visible: Config.wallpaper.clock && root.atCenter; anchors.fill: parent; color: Qt.alpha("black", 0.18) }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Column {
        id: home
        visible: Config.wallpaper.clock
        readonly property real side: 64
        x: root.atCenter ? (parent.width - width) / 2 : root.atRight ? parent.width - width - Config.inset("right") - side : Config.inset("left") + side
        y: root.atCenter ? (parent.height - height) / 2 : root.atTop ? Config.inset("top") + 48 : parent.height - height - Config.inset("bottom") - 56
        Behavior on x { NumberAnimation { duration: Theme.dur(600); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
        Behavior on y { NumberAnimation { duration: Theme.dur(600); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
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
                font { family: Config.appearance.font; pixelSize: Config.desktop.clockSize; weight: Font.Light; letterSpacing: -Config.desktop.clockSize / 38 }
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
            visible: Config.desktop.details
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
