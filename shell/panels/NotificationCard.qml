import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config

// One notification: icon or picture, app, title, text and its buttons. Click to dismiss.
// Used by the popups and the side panel.
Shaped {
    id: root
    required property var notif
    readonly property string image: notif?.image || (notif?.appIcon ? Quickshell.iconPath(notif.appIcon, true) : "")
    implicitHeight: col.implicitHeight + 24
    radius: Theme.radius
    color: Theme.card
    MouseArea { anchors.fill: parent; onClicked: root.notif.dismiss() }
    Rectangle {
        id: badge
        x: 12; y: 12
        width: 36; height: 36; radius: 18
        color: Theme.surfaceHigh
        Icon { anchors.centerIn: parent; visible: !root.image; text: "notifications"; color: Theme.accent }
        IconImage { anchors.centerIn: parent; visible: root.image; implicitSize: 24; source: root.image }
    }
    Column {
        id: col
        anchors { left: badge.right; right: parent.right; top: parent.top; margins: 12 }
        spacing: 3
        Label { width: parent.width; text: root.notif?.summary ?? ""; font.bold: true }
        Label {
            width: parent.width
            visible: text
            text: root.notif?.body ?? ""
            textFormat: Text.StyledText
            color: Theme.subtext
            wrapMode: Text.Wrap
            maximumLineCount: 4
        }
        Row {
            spacing: 6
            visible: (root.notif?.actions.length ?? 0) > 0
            Repeater {
                model: root.notif?.actions ?? []
                Button {
                    required property var modelData
                    implicitHeight: 28
                    base: Theme.surfaceHigh
                    text: modelData.text
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
