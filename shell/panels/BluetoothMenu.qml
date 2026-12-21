import QtQuick
import Quickshell.Bluetooth
import qs.components
import qs.config
import qs.services

// The control center's Bluetooth page: turn it on or off, pair, connect and forget devices.
MenuPage {
    id: page
    title: "Bluetooth"
    on: Net.bluetooth
    empty: "Looking for devices…"
    onToggled: Net.toggleBluetooth()
    Component.onCompleted: Net.searchUsers++
    Component.onDestruction: Net.searchUsers--

    model: Net.btDevices
    delegate: ListRow {
        id: row
        required property var modelData
        readonly property var dev: modelData
        readonly property bool busy: dev.pairing || dev.state === BluetoothDeviceState.Connecting
            || dev.state === BluetoothDeviceState.Disconnecting
        width: ListView.view.width
        icon: Net.deviceIcon(dev.icon)
        title: dev.name
        highlighted: dev.connected
        subtitle: dev.pairing ? "Pairing…" : dev.state === BluetoothDeviceState.Connecting ? "Connecting…"
            : dev.connected ? "Connected" + (dev.batteryAvailable ? " · " + Math.round(dev.battery * 100) + "%" : "")
            : dev.paired ? "Paired" : "Tap to pair"
        onClicked: {
            if (busy) return;
            if (dev.connected) dev.disconnect();
            else if (dev.paired) dev.connect();
            else dev.pair();
        }
        Connections {
            target: row.dev
            // A newly paired device is trusted, so it reconnects by itself later
            function onPairedChanged() { if (row.dev.paired) { row.dev.trusted = true; row.dev.connect(); } }
        }
        Button { visible: row.dev.paired && !row.busy; icon: "delete"; implicitWidth: 30; implicitHeight: 30; tint: Theme.subtext; onClicked: row.dev.forget() }
    }
}
