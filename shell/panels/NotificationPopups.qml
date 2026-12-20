import QtQuick
import qs.config
import qs.services

Column {
    id: root
    property bool hidden: false
    width: 350
    spacing: 8
    visible: !hidden
    Repeater {
        model: Notifs.popups
        NotificationCard {
            id: card
            required property var modelData
            notif: modelData
            width: root.width
            border { width: 1; color: Theme.surfaceHigh }
            Timer { interval: Config.notifications.timeout; running: true; onTriggered: Notifs.hide(card.modelData) }
        }
    }
}
