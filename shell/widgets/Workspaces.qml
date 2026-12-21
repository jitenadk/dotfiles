import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.components
import qs.config

// Dots (or numbers) for workspaces. Point at one to see its windows. The bright blob stretches as it moves to the one you're on:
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

    Shaped {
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
                readonly property var windows: Hyprland.toplevels.values.filter(t => t.workspace?.id === ws)
                width: root.cell; height: root.cell
                Label {
                    anchors.centerIn: parent
                    visible: Config.bar.workspaceStyle === "numbers" && !slot.here
                    text: slot.ws
                    font { family: Theme.mono; pixelSize: Theme.fs - 1; bold: slot.used }
                    color: slot.used ? Theme.text : Theme.subtext
                    opacity: slot.used ? 0.9 : 0.45
                    scale: area.containsMouse ? 1.25 : 1
                    Behavior on scale { NumberAnimation { duration: Theme.dur(250); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                }
                Rectangle {
                    anchors.centerIn: parent
                    visible: !slot.here && Config.bar.workspaceStyle !== "numbers"
                    width: area.containsMouse ? 10 : slot.used ? 7 : 5
                    height: width; radius: width / 2
                    color: slot.used ? Theme.text : Theme.subtext
                    opacity: slot.used ? 0.85 : 0.4
                    Behavior on width { NumberAnimation { duration: Theme.dur(250); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                }
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go(slot.ws) }
                HoverTip {
                    card: Column {
                        spacing: 4
                        Label { text: "Workspace " + slot.ws + (slot.here ? "  ·  here" : ""); font.bold: true }
                        Label { visible: slot.windows.length === 0; text: "Empty"; color: Theme.subtext }
                        Repeater {
                            model: slot.windows.slice(0, 8)
                            Row {
                                required property var modelData
                                readonly property string app: modelData.wayland?.appId ?? modelData.lastIpcObject?.class ?? ""
                                spacing: 8
                                IconImage { implicitSize: 18; source: Quickshell.iconPath(DesktopEntries.heuristicLookup(parent.app)?.icon ?? parent.app, "application-x-executable") }
                                Label { width: Math.min(implicitWidth, 280); text: parent.modelData.title || parent.app; font.pixelSize: Theme.fs - 1 }
                            }
                        }
                    }
                }
            }
        }
    }
    WheelHandler { onWheel: e => root.go(Math.max(1, root.current + (e.angleDelta.y > 0 ? -1 : 1))) }
}
