import QtQuick
import qs.components
import qs.config
import qs.services

// Opens the launcher. A small accent dot that turns into a ring while it's open.
Button {
    id: root
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    onClicked: Panels.toggle("launcher")
    tip: "Apps  ·  Super + Space"
    readonly property bool on: Panels.current === "launcher"
    Rectangle {
        anchors.centerIn: parent
        width: root.on ? 18 : 14; height: width
        radius: width / 2
        color: root.on ? "transparent" : Theme.accent
        border { width: root.on ? 3 : 0; color: Theme.accent }
        Behavior on width { NumberAnimation { duration: Theme.dur(400); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
        Rectangle { anchors.centerIn: parent; visible: !root.on; width: 5; height: 5; radius: 3; color: Theme.onAccent }
    }
}
