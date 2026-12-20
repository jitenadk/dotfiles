import QtQuick
import qs.config

Rectangle {
    id: root
    property real value: 0   // 0..1
    property string icon: ""
    signal moved(real v)
    implicitHeight: 34
    implicitWidth: 200
    radius: height / 2
    color: Theme.surface
    Rectangle {
        height: parent.height
        width: Math.max(height, parent.width * Math.min(1, root.value))
        radius: height / 2
        color: Theme.accent
    }
    Icon { x: 9; anchors.verticalCenter: parent.verticalCenter; size: 18; text: root.icon; color: Theme.onAccent; filled: true }
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        function set(x) { root.moved(Math.max(0, Math.min(1, x / width))); }
        onPressed: e => set(e.x)
        onPositionChanged: e => set(e.x)
        onWheel: e => root.moved(Math.max(0, Math.min(1, root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
