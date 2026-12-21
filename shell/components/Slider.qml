import QtQuick
import qs.config

// A rounded bar you drag or scroll. The filled part follows smoothly.
Rectangle {
    id: root
    property real value: 0   // 0..1
    property string icon: ""
    signal moved(real v)
    implicitHeight: 38
    implicitWidth: 200
    radius: height / 2
    color: Theme.tint
    Rectangle {
        id: fill
        height: parent.height
        width: Math.max(height, parent.width * Math.min(1, root.value))
        Behavior on width { enabled: !area.pressed; NumberAnimation { duration: Theme.dur(240); easing.type: Easing.OutCubic } }
        radius: height / 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.darker(Theme.accent, 1.15) }
            GradientStop { position: 1; color: Theme.accent }
        }
        // A small grip at the end
        Rectangle {
            visible: root.height >= 24
            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            width: 4; height: parent.height * 0.42; radius: 2
            color: Qt.alpha(Theme.onAccent, 0.55)
        }
    }
    Icon { x: Math.max(9, (root.height - width) / 2); anchors.verticalCenter: parent.verticalCenter; size: Math.min(18, root.height - 8); visible: root.icon && root.height >= 24; text: root.icon; color: Theme.onAccent; filled: true }
    MouseArea {
        id: area
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function set(x) { root.moved(Math.max(0, Math.min(1, x / width))); }
        onPressed: e => set(e.x)
        onPositionChanged: e => set(e.x)
        onWheel: e => root.moved(Math.max(0, Math.min(1, root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
