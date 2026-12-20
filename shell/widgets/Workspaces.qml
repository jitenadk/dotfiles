import QtQuick
import Quickshell.Hyprland
import qs.components
import qs.config

Pill {
    id: root
    readonly property int current: Hyprland.focusedWorkspace?.id ?? 1
    // Pages of N workspaces: 1-5, 6-10, ...
    readonly property int first: Math.floor((Math.max(1, current) - 1) / Config.bar.workspaces) * Config.bar.workspaces + 1
    function go(n: int) {
        Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ workspace = "${n}" })` : `workspace ${n}`);
    }
    Repeater {
        model: Config.bar.workspaces
        Rectangle {
            id: dot
            required property int index
            readonly property int ws: root.first + index
            readonly property bool active: ws === root.current
            readonly property bool used: Hyprland.workspaces.values.some(w => w.id === ws)
            readonly property int size: root.across - 10
            readonly property int length: active ? size * 1.6 : size
            width: Config.vertical ? size : length
            height: Config.vertical ? length : size
            radius: size / 2
            color: active ? Theme.accent : area.containsMouse ? Theme.surfaceHigh : "transparent"
            Behavior on width { NumberAnimation { duration: Theme.dur(250); easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: Theme.dur(250); easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Theme.dur(200) } }
            Label {
                anchors.centerIn: parent
                text: dot.ws
                color: dot.active ? Theme.onAccent : dot.used ? Theme.text : Theme.subtext
                opacity: dot.active || dot.used ? 1 : 0.5
                font.bold: dot.active
            }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: root.go(dot.ws) }
        }
    }
}
