import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Do not disturb
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: Config.notifications.doNotDisturb ? "notifications_off" : "notifications_active"
    active: Config.notifications.doNotDisturb
    onClicked: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb
    tip: Config.notifications.doNotDisturb ? "Do not disturb is on" : "Do not disturb"
}
