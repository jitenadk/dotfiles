import QtQuick
import qs.cards
import qs.components
import qs.config
import qs.services

// Opens the side panel. A dot shows when there are notifications.
Button {
    id: root
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: Config.sidebar.side === "left" ? "left_panel_open" : "right_panel_open"
    active: Panels.current === "sidebar"
    onClicked: Panels.toggle("sidebar")
    tipCard: InboxCard {}
    Rectangle {
        visible: Notifs.all.length > 0 && !root.active
        anchors { right: parent.right; top: parent.top; margins: 5 }
        width: 8; height: 8; radius: 4
        color: Config.notifications.doNotDisturb ? Theme.subtext : Theme.accent
        border { width: 2; color: Theme.bg }
    }
}
