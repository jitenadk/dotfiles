import QtQuick
import qs.config
import qs.services

// One floating island of the bar. It holds widgets, and can stretch into a
// panel (open) or into a wider strip for a moment (peek, used for volume).
// It places itself: align = start, center or end along the bar's edge.
Item {
    id: root
    property string align: "center"
    property var names: []                      // widget names, from Config.bar
    property string want: ""                    // name of the panel to open, "" = closed
    property var panels: ({})                   // name -> { w, h, item: Component }
    property bool peek: false
    property real peekLength: 300
    property Component peekItem

    readonly property string edge: Config.bar.position
    readonly property bool vertical: Config.vertical
    readonly property real gap: Config.bar.gap
    readonly property real thick: Config.bar.thickness
    readonly property real areaW: parent ? parent.width : 0
    readonly property real areaH: parent ? parent.height : 0
    readonly property real along: vertical ? areaH : areaW
    readonly property real across: vertical ? areaW : areaH
    readonly property bool farEdge: edge === "bottom" || edge === "right"

    // Keep the last panel while it closes, so it doesn't vanish mid-animation
    property string shown: ""
    onWantChanged: if (want) shown = want
    readonly property var spec: panels[shown] ?? ({ w: 0, h: 0 })

    // 0 = island, 1 = panel. It overshoots a little on the way open.
    property real p: want ? 1 : 0
    Behavior on p {
        NumberAnimation {
            duration: Theme.dur(root.want ? 560 : 260)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.want ? Theme.spring : Theme.exit
        }
    }
    readonly property real q: Math.max(0, Math.min(1, p))
    readonly property bool opened: p > 0.002

    // Island size along the edge: its widgets, or the peek strip
    readonly property real contentLength: (vertical ? section.implicitHeight : section.implicitWidth) + 2 * pad
    readonly property real pad: 6
    property real restLength: peek ? peekLength : contentLength
    Behavior on restLength { NumberAnimation { duration: Theme.dur(420); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    readonly property bool empty: contentLength <= 2 * pad + 1 && !peek && !opened

    property real openW: spec.w
    property real openH: spec.h
    Behavior on openW { enabled: root.p > 0.99; NumberAnimation { duration: Theme.dur(380); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    Behavior on openH { enabled: root.p > 0.99; NumberAnimation { duration: Theme.dur(380); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
    readonly property real openAlong: vertical ? openH : openW
    readonly property real openAcross: vertical ? openW : openH

    function place(len) {
        const a = align === "start" ? gap : align === "end" ? along - gap - len : (along - len) / 2;
        return Math.max(gap, Math.min(along - gap - len, a));
    }
    readonly property real a0: place(restLength)
    readonly property real a1: place(openAlong)
    // Hidden (SUPER+SHIFT+B): the islands slide off the edge, unless a panel is open
    property real tuck: Panels.barHidden && !want ? thick + gap + 24 : 0
    Behavior on tuck { NumberAnimation { duration: Theme.dur(450); easing.type: Easing.BezierSpline; easing.bezierCurve: Panels.barHidden ? Theme.exit : Theme.spring } }
    readonly property real c0: (farEdge ? across - gap - thick + tuck : gap - tuck)
    readonly property real c1: farEdge ? across - gap - openAcross : gap
    readonly property real curAlong: a0 + (a1 - a0) * p
    readonly property real curLen: restLength + (openAlong - restLength) * p
    readonly property real curAcross: c0 + (c1 - c0) * p
    readonly property real curThick: thick + (openAcross - thick) * p

    z: opened ? 2 : peek ? 1 : 0          // an open panel sits above the other islands
    visible: !empty && names.length + (peek ? 1 : 0) + (opened ? 1 : 0) > 0
    x: vertical ? curAcross : curAlong
    y: vertical ? curAlong : curAcross
    width: vertical ? curThick : curLen
    height: vertical ? curLen : curThick

    Glass {
        anchors.fill: parent
        flip: root.align === "end"
        radius: root.thick / 2 + (Theme.radius + 10 - root.thick / 2) * root.q
        shadow: 0.7 + 0.5 * root.q
    }
    MouseArea { anchors.fill: parent; enabled: root.opened }   // clicks on a panel don't close it

    Item {
        anchors.fill: parent
        clip: true

        // The widgets. They hold to the island's own end (start island: its start), so when the
        // island grows or shrinks (a longer window title) only its far end moves and the widgets
        // stay still. Centered, they would slide along with the island's springy resize.
        Grid {
            id: section
            readonly property real rest: root.align === "start" ? root.pad
                : root.align === "end" ? (root.vertical ? parent.height : parent.width) - (root.vertical ? height : width) - root.pad
                : ((root.vertical ? parent.height : parent.width) - (root.vertical ? height : width)) / 2
            x: root.vertical ? (parent.width - width) / 2 : rest
            y: root.vertical ? rest : (parent.height - height) / 2
            opacity: (root.peek ? 0 : 1) * Math.max(0, 1 - root.q * 3)
            visible: opacity > 0
            Behavior on opacity { enabled: !root.opened; NumberAnimation { duration: Theme.dur(160) } }
            columns: root.vertical ? 1 : 99
            spacing: 6
            horizontalItemAlignment: Grid.AlignHCenter
            verticalItemAlignment: Grid.AlignVCenter
            Repeater {
                model: root.names
                Loader {
                    required property string modelData
                    source: Qt.resolvedUrl("../widgets/" + modelData + ".qml")
                    visible: status === Loader.Ready && (item?.shown ?? true)
                    onStatusChanged: if (status === Loader.Error) console.warn("Bar widget failed to load:", modelData)
                }
            }
        }

        // The peek strip
        Loader {
            anchors.centerIn: parent
            active: root.peek || opacity > 0
            opacity: root.peek && !root.opened ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(180) } }
            sourceComponent: root.peekItem
        }

        // The panel. It stays put on screen while the island grows around it.
        Loader {
            active: root.opened || root.want !== ""    // load at once, so early keys reach it
            sourceComponent: root.spec.item ?? null
            width: root.openW
            height: root.openH
            x: (root.vertical ? root.c1 : root.a1) - root.x
            y: (root.vertical ? root.a1 : root.c1) - root.y + (root.farEdge ? 1 : -1) * 14 * (1 - root.q) * (root.vertical ? 0 : 1)
            opacity: Math.max(0, (root.q - 0.35) / 0.65)
        }
    }
}
