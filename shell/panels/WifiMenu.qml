import QtQuick
import Quickshell.Networking
import qs.components
import qs.config
import qs.services

// The control center's Wi-Fi page: turn it on or off, the networks around, and joining one.
MenuPage {
    id: page
    title: "Wi-Fi"
    on: Networking.wifiEnabled
    empty: "Looking for networks…"
    onToggled: Net.toggleWifi()
    Component.onCompleted: Net.scanUsers++
    Component.onDestruction: Net.scanUsers--
    property var asking: null   // the network we need a password for
    property string error: ""

    model: Net.networks
    delegate: Column {
        id: entry
        required property var modelData
        readonly property var net: modelData
        readonly property bool busy: net.state === ConnectionState.Connecting
        width: ListView.view.width
        spacing: 6
        ListRow {
            width: parent.width
            icon: Net.signalIcon(entry.net.signalStrength)
            title: entry.net.name
            highlighted: entry.net.connected
            subtitle: entry.busy ? "Connecting…" : entry.net.connected ? "Connected" : entry.net.known ? "Saved"
                : Net.isOpen(entry.net) ? "Open" : "Secured"
            onClicked: {
                page.error = "";
                if (entry.net.connected || entry.busy) return;
                if (entry.net.known || Net.isOpen(entry.net)) entry.net.connect();
                else page.asking = page.asking === entry.net ? null : entry.net;
            }
            Icon { visible: !Net.isOpen(entry.net) && !entry.net.known; anchors.verticalCenter: parent.verticalCenter; text: "lock"; size: 16; color: Theme.subtext }
            Button { visible: entry.net.connected; text: "Disconnect"; implicitHeight: 30; onClicked: entry.net.disconnect() }
            Button { visible: entry.net.known && !entry.net.connected; icon: "delete"; implicitWidth: 30; implicitHeight: 30; tint: Theme.subtext; onClicked: entry.net.forget() }
        }
        Connections {
            target: entry.net
            function onConnectionFailed(reason) {
                page.error = reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout
                    ? "Wrong password for " + entry.net.name : "Couldn't connect to " + entry.net.name;
                if (!entry.net.known && !Net.isOpen(entry.net)) page.asking = entry.net;
            }
            function onConnectedChanged() { if (entry.net.connected) { page.asking = null; page.error = ""; } }
        }
        // Password box, shown under the network being joined
        Rectangle {
            visible: page.asking === entry.net
            width: parent.width
            height: visible ? 46 : 0
            radius: Math.min(height / 2, Theme.radius)
            color: Theme.card
            border { width: 1; color: Theme.accent }
            TextInput {
                id: password
                anchors { left: parent.left; right: join.left; margins: 14; verticalCenter: parent.verticalCenter }
                echoMode: show.active ? TextInput.Normal : TextInput.Password
                color: Theme.text
                font { family: Config.appearance.font; pixelSize: Theme.fs + 1 }
                clip: true
                onVisibleChanged: if (visible) { text = ""; forceActiveFocus(); }
                onAccepted: join.clicked()
                Label { anchors.fill: parent; visible: !parent.text; text: "Password"; color: Theme.subtext }
            }
            Button { id: show; anchors { right: join.left; verticalCenter: parent.verticalCenter } implicitWidth: 30; implicitHeight: 30; icon: active ? "visibility_off" : "visibility"; tint: Theme.subtext; onClicked: active = !active }
            Button {
                id: join
                anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                implicitHeight: 34; text: "Join"; active: password.text.length >= 8
                onClicked: if (active) { page.error = ""; entry.net.connectWithPsk(password.text); }
            }
        }
    }
    Label { width: parent.width; visible: page.error; text: page.error; color: Theme.error; wrapMode: Text.Wrap }
}
