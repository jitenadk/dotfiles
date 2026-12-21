import QtQuick
import qs.components
import qs.config
import qs.services

// Pointing at the bell: the newest few notifications
Column {
    spacing: 6
    width: 300
    Label {
        text: Config.notifications.doNotDisturb ? "Do not disturb is on" : Notifs.all.length ? Notifs.all.length + " notifications" : "All caught up"
        font.bold: true
    }
    Repeater {
        model: Notifs.all.slice(0, 3)
        Column {
            required property var modelData
            width: parent.width
            Label { width: parent.width; text: modelData.summary; font.pixelSize: Theme.fs - 1 }
            Label { width: parent.width; visible: text; text: modelData.appName; color: Theme.subtext; font.pixelSize: Theme.fs - 3 }
        }
    }
    Label { text: "Click for the side panel · right click for do not disturb"; color: Theme.subtext; font.pixelSize: Theme.fs - 3 }
}
