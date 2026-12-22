import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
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

    // Two pictures take turns. The new one loads out of sight, then comes in over the old one
    // (Config.wallpaper.transition): grow = a soft circle opens from the middle, fade, or slide.
    readonly property string source: Config.wallpaper.path ? "file://" + Config.expand(Config.wallpaper.path) : ""
    readonly property string transition: Config.wallpaper.transition
    property Paper front: a
    readonly property Paper back: front === a ? b : a
    onSourceChanged: if (source != front.source) back.source = source
    function arrive(paper: Paper) {
        paper.z = 1; front.z = 0;
        front = paper;
        reveal.restart();
    }
    property real r: 1          // 0 to 1: how far the newest picture has come in
    NumberAnimation {
        id: reveal
        target: root; property: "r"; from: 0; to: 1
        duration: Theme.dur(root.transition === "fade" ? 900 : 1200)
        easing.type: Easing.InOutCubic
    }
    component Paper: Image {
        id: paper
        readonly property bool newest: root.front === paper
        width: root.width; height: root.height
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(root.width, 0)
        asynchronous: true
        visible: status === Image.Ready
        opacity: newest && root.transition === "fade" ? root.r : 1
        scale: newest ? 1.06 - 0.06 * root.r : 1
        x: newest && root.transition === "slide" ? root.width * (1 - root.r) : 0
        onStatusChanged: if (status === Image.Ready && source == root.source && !newest) root.arrive(paper)
        // grow: the picture shows through a circle that widens past the corners, with a soft edge
        layer.enabled: newest && root.transition === "grow" && root.r < 1
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: circle
            maskThresholdMin: 0.5
            maskSpreadAtMin: 0.4
        }
    }
    // The circle for grow: solid in the middle, fading out over its last part, so the edge is soft
    Shape {
        id: circle
        anchors.fill: parent
        visible: false
        layer.enabled: true
        preferredRendererType: Shape.CurveRenderer
        readonly property real rad: Math.max(1, (Math.hypot(width, height) / 2 + 260) * root.r)
        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: circle.width / 2; centerY: circle.height / 2; centerRadius: circle.rad
                focalX: centerX; focalY: centerY
                GradientStop { position: 0; color: "white" }
                GradientStop { position: 0.72; color: "white" }
                GradientStop { position: 1; color: "transparent" }
            }
            PathAngleArc { centerX: circle.width / 2; centerY: circle.height / 2; radiusX: circle.rad; radiusY: circle.rad; sweepAngle: 360 }
        }
    }
    // Both pictures live in here, under the clock and the shade
    Item {
        id: papers
        anchors.fill: parent
        Paper { id: a; Component.onCompleted: source = root.source }
        Paper { id: b }
    }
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
            font { family: Theme.mono; pixelSize: 15; letterSpacing: 15 }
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
