import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Log out, reboot and shut down ask for a second click
Item {
    id: root
    property string armed: ""
    Grid {
        anchors.centerIn: parent
        columns: Config.vertical ? 1 : 5
        spacing: 12
        Repeater {
            model: [
                { id: "lock", icon: "lock", name: "Lock" }, { id: "suspend", icon: "bedtime", name: "Sleep" },
                { id: "logout", icon: "logout", name: "Log out", ask: true },
                { id: "reboot", icon: "restart_alt", name: "Restart", ask: true },
                { id: "shutdown", icon: "power_settings_new", name: "Shut down", ask: true }
            ]
            Column {
                id: entry
                required property var modelData
                spacing: 6
                Button {
                    id: b
                    implicitWidth: 68; implicitHeight: 68
                    radius: root.armed === entry.modelData.id ? 34 : Theme.radius + 2
                    Behavior on radius { NumberAnimation { duration: Theme.dur(250) } }
                    base: Theme.card
                    tint: entry.modelData.id === "shutdown" ? Theme.error : Theme.text
                    active: root.armed === entry.modelData.id
                    icon: active ? "check" : entry.modelData.icon
                    onClicked: {
                        if (entry.modelData.ask && !active) { root.armed = entry.modelData.id; return; }
                        Panels.close();
                        if (entry.modelData.id === "lock") LockState.locked = true;
                        else Quickshell.execDetached(["sh", "-c", Config.session[entry.modelData.id]]);
                    }
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.armed === entry.modelData.id ? "Sure?" : entry.modelData.name
                    font.pixelSize: Theme.fs - 2
                    color: root.armed === entry.modelData.id ? Theme.accent : Theme.subtext
                }
            }
        }
    }
}
