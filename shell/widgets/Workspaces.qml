import QtQuick
import Quickshell.Hyprland
import qs.components
import qs.config

// Dots for workspaces. The bright blob stretches as it moves to the one you're on:
// its front edge leads and the back edge catches up.
Item {
    id: root
    readonly property bool vertical: Config.vertical
    readonly property int count: Config.bar.workspaces
    readonly property int current: Hyprland.focusedWorkspace?.id ?? 1
    // Pages of N workspaces: 1-5, 6-10, ...
    readonly property int first: Math.floor((Math.max(1, current) - 1) / count) * count + 1
    readonly property int index: Math.max(0, current - first)
    readonly property int cell: Config.bar.thickness - 14
    implicitWidth: vertical ? cell : cell * count
    implicitHeight: vertical ? cell * count : cell

    function go(n: int) {
        Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ workspace = "${n}" })` : `workspace ${n}`);
    }

    // Blob edges, in cells
    property real head: index
    property real tail: index
    property bool forward: true
    property int last: index
    onIndexChanged: { forward = index > last; last = index; head = index; tail = index; }
    Behavior on head { NumberAnimation { duration: Theme.dur(root.forward ? 200 : 420); easing.type: Easing.OutCubic } }
    Behavior on tail { NumberAnimation { duration: Theme.dur(root.forward ? 420 : 200); easing.type: Easing.OutCubic } }
    readonly property real lo: Math.min(head, tail)
    readonly property real hi: Math.max(head, tail)

    Rectangle {
        readonly property real start: root.lo * root.cell + 2
        readonly property real length: (root.hi - root.lo + 1) * root.cell - 4
        x: root.vertical ? 2 : start
        y: root.vertical ? start : 2
        width: root.vertical ? root.cell - 4 : length
        height: root.vertical ? length : root.cell - 4
        radius: (root.cell - 4) / 2
        color: Theme.accent
        Label {
            anchors.centerIn: parent
            text: root.current
            color: Theme.onAccent
            font { family: Theme.mono; bold: true; pixelSize: Theme.fs - 1 }
        }
    }
    Grid {
        columns: root.vertical ? 1 : root.count
        Repeater {
            model: root.count
            Item {
                id: slot
                required property int index
                readonly property int ws: root.first + index
                readonly property bool here: ws === root.current
                readonly property bool used: Hyprland.workspaces.values.some(w => w.id === ws)
                width: root.cell; height: root.cell
                Rectangle {
                    anchors.centerIn: parent
                    visible: !slot.here
                    width: area.containsMouse ? 10 : slot.used ? 7 : 5
                    height: width; radius: width / 2
                    color: slot.used ? Theme.text : Theme.subtext
                    opacity: slot.used ? 0.85 : 0.4
                    Behavior on width { NumberAnimation { duration: Theme.dur(250); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                }
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go(slot.ws) }
            }
        }
    }
    WheelHandler { onWheel: e => root.go(Math.max(1, root.current + (e.angleDelta.y > 0 ? -1 : 1))) }
}
