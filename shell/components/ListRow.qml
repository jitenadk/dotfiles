import QtQuick
import qs.config

// One entry in a menu list: icon, title, subtitle, and buttons on the right
Rectangle {
    id: root
    property string icon
    property string title
    property string subtitle
    property bool highlighted: false
    default property alias extra: side.data   // put Buttons here
    signal clicked()
    implicitHeight: 54
    radius: Theme.radius - 2
    color: highlighted ? Qt.alpha(Theme.accent, 0.16) : area.containsMouse ? Qt.alpha(Theme.text, 0.09) : Theme.tint
    Behavior on color { ColorAnimation { duration: Theme.dur(150) } }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: root.clicked() }
    Icon { id: glyph; x: 14; anchors.verticalCenter: parent.verticalCenter; text: root.icon; color: root.highlighted ? Theme.accent : Theme.text; filled: root.highlighted }
    Column {
        anchors { left: glyph.right; leftMargin: 12; right: side.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
        Label { width: parent.width; text: root.title; font.bold: root.highlighted }
        Label { width: parent.width; visible: text; text: root.subtitle; color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
    }
    Row { id: side; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } spacing: 2 }
}
