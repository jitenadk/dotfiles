import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// One glass card that follows the mouse along the bar: it glides from widget to
// widget instead of popping up a new tip each time.
Item {
    id: root
    required property Item area            // what to place it in (the window's content)
    property bool allowed: true
    readonly property bool on: Hover.target !== null && Hover.window === QsWindow.window && allowed && Config.hover.enabled
    readonly property string edge: Config.bar.position
    readonly property bool vertical: Config.vertical
    readonly property real gap: 10

    // Where the widget is, taken when it changes (islands don't move while you point)
    property rect at: Qt.rect(0, 0, 0, 0)
    function measure() {
        if (!Hover.target) return;
        const p = Hover.target.mapToItem(area, 0, 0);
        at = Qt.rect(p.x, p.y, Hover.target.width, Hover.target.height);
    }
    Connections { target: Hover; function onTargetChanged() { root.measure(); } }

    readonly property real w: content.implicitWidth + 28
    readonly property real h: content.implicitHeight + 24
    readonly property real island: Config.bar.gap + Config.bar.thickness + gap
    function clampX(v) { return Math.max(gap, Math.min(area.width - w - gap, v)); }
    function clampY(v) { return Math.max(gap, Math.min(area.height - h - gap, v)); }
    readonly property real tx: edge === "left" ? island : edge === "right" ? area.width - island - w : clampX(at.x + at.width / 2 - w / 2)
    readonly property real ty: edge === "top" ? island : edge === "bottom" ? area.height - island - h : clampY(at.y + at.height / 2 - h / 2)

    // It slides in from the bar's side and settles with a small spring
    property real away: on ? 0 : 10
    Behavior on away { NumberAnimation { duration: Theme.dur(300); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    property bool placed: false
    x: tx + (edge === "left" ? -away : edge === "right" ? away : 0)
    y: ty + (edge === "top" ? -away : edge === "bottom" ? away : 0)
    width: w
    height: h
    Behavior on x { enabled: root.placed && root.on; NumberAnimation { duration: Theme.dur(380); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    Behavior on y { enabled: root.placed && root.on; NumberAnimation { duration: Theme.dur(380); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    Behavior on width { enabled: root.placed && root.on; NumberAnimation { duration: Theme.dur(300); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    Behavior on height { enabled: root.placed && root.on; NumberAnimation { duration: Theme.dur(300); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    onOnChanged: placed = on
    opacity: on ? 1 : 0
    scale: on ? 1 : 0.96
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: Theme.dur(180) } }
    Behavior on scale { NumberAnimation { duration: Theme.dur(300); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }

    Glass { anchors.fill: parent; radius: Theme.radius + 2; shadow: 0.8 }
    HoverHandler { onHoveredChanged: Hover.overCard = hovered }
    Item {
        anchors.fill: parent
        clip: true
        Loader {
            id: content
            x: 14; y: 12
            sourceComponent: Hover.card ?? tip
        }
    }
    Component {
        id: tip
        Label { text: Hover.text; font.pixelSize: Theme.fs - 1 }
    }
}
