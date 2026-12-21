import QtQuick
import qs.cards
import qs.components
import qs.config
import qs.services

// A bell with the number of notifications. Right click toggles do not disturb.
Button {
    id: root
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: Config.notifications.doNotDisturb ? "notifications_off" : Notifs.all.length ? "notifications_unread" : "notifications"
    onClicked: Panels.toggle("sidebar")
    tipCard: InboxCard {}
    onRightClicked: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb
    Rectangle {
        visible: Notifs.all.length > 0 && !Config.notifications.doNotDisturb
        anchors { right: parent.right; top: parent.top; margins: 3 }
        width: Math.max(16, count.implicitWidth + 8); height: 16; radius: 8
        color: Theme.accent
        Label { id: count; anchors.centerIn: parent; text: Math.min(99, Notifs.all.length); color: Theme.onAccent; font.pixelSize: 10; font.bold: true }
    }
}
