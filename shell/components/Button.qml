import QtQuick
import qs.config

// A rounded clickable area. Put anything inside, or just set icon/text.
Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    property bool active: false
    property color tint: Theme.text
    property color base: "transparent"
    readonly property color fg: active ? Theme.onAccent : tint
    signal clicked()
    signal rightClicked()
    signal scrolled(real delta)
    implicitWidth: row.implicitWidth + 20
    implicitHeight: 34
    radius: Math.min(height / 2, Theme.radius)
    color: active ? Theme.accent : area.containsMouse ? Theme.surfaceHigh : base
    Behavior on color { ColorAnimation { duration: Theme.dur(150) } }
    scale: area.pressed ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: Theme.dur(120) } }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Icon { visible: root.icon; text: root.icon; color: root.fg; filled: root.active; anchors.verticalCenter: parent.verticalCenter }
        Label { visible: root.text; text: root.text; color: root.fg; anchors.verticalCenter: parent.verticalCenter }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: e => { root.scrolled(e.angleDelta.y); e.accepted = false; }
    }
}
