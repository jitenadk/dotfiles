pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

// Receives notifications from apps. popups: the ones on screen now. all: every one kept.
Singleton {
    id: root
    property var popups: []
    readonly property var all: [...server.trackedNotifications.values].reverse()
    function hide(n) { popups = popups.filter(p => p !== n); }
    function clear() { for (const n of [...server.trackedNotifications.values]) n.dismiss(); }
    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        keepOnReload: true
        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hide(n));
            if (!Config.notifications.doNotDisturb || n.urgency === NotificationUrgency.Critical)
                root.popups = [n, ...root.popups].slice(0, Math.max(1, Config.notifications.max));
        }
    }
}
