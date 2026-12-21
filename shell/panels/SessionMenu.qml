import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Reboot and shutdown ask for a second click
Item {
    id: root
    property string armed: ""
    Column {
        anchors.centerIn: parent
        spacing: 10
        Repeater {
            model: [
                { id: "lock", icon: "lock" }, { id: "suspend", icon: "bedtime" }, { id: "logout", icon: "logout", ask: true },
                { id: "reboot", icon: "restart_alt", ask: true }, { id: "shutdown", icon: "power_settings_new", ask: true }
            ]
            Button {
                required property var modelData
                implicitWidth: 66; implicitHeight: 66
                base: Theme.surface
                tint: modelData.id === "shutdown" ? Theme.error : Theme.text
                active: root.armed === modelData.id
                icon: active ? "check" : modelData.icon
                onClicked: {
                    if (modelData.ask && !active) { root.armed = modelData.id; return; }
                    Panels.close();
                    if (modelData.id === "lock") LockState.locked = true;
                    else Quickshell.execDetached(["sh", "-c", Config.session[modelData.id]]);
                }
            }
        }
    }
}
