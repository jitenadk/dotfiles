import QtQuick
import qs.config

// One key, drawn like a keyboard key
Shaped {
    property alias text: label.text
    implicitWidth: Math.max(implicitHeight, label.implicitWidth + 14)
    implicitHeight: 24
    radius: 6
    color: Theme.tint
    border { width: 1; color: Theme.stroke }
    Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 } height: 2; radius: 1; color: Qt.alpha("black", 0.18) }
    Label { id: label; anchors.centerIn: parent; anchors.verticalCenterOffset: -1; font { family: Theme.mono; pixelSize: Theme.fs - 3 } color: Theme.text }
}
