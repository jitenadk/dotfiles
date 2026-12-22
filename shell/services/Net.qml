pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Io

// Wi-Fi, wired and Bluetooth state, plus the lists the menus show
Singleton {
    id: root

    // ---- Wi-Fi
    readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var active: {
        for (const d of Networking.devices.values)
            for (const n of d.networks?.values ?? [])
                if (n.connected) return n;
        return null;
    }
    readonly property bool wired: Networking.devices.values.some(d => d.connected && d.type === DeviceType.Wired)
    readonly property string name: wired ? "Ethernet" : (active?.name ?? (Networking.wifiEnabled ? "Not connected" : "Off")) || ""
    readonly property string icon: wired ? "lan" : !Networking.wifiEnabled ? "wifi_off" : signalIcon(active?.signalStrength ?? -1)
    // Connected first, then saved, then strongest. Hidden networks have no name.
    readonly property var networks: [...(wifiDevice?.networks?.values ?? [])].filter(n => n.name)
        .sort((a, b) => b.connected - a.connected || b.known - a.known || b.signalStrength - a.signalStrength)
    property int scanUsers: 0   // scans only while a menu is open
    Binding { target: root.wifiDevice; property: "scannerEnabled"; value: root.scanUsers > 0; when: root.wifiDevice !== null }

    function signalIcon(s: real): string {
        return s < 0 ? "signal_wifi_0_bar" : s < 0.3 ? "wifi_1_bar" : s < 0.6 ? "wifi_2_bar" : "wifi";
    }
    function isOpen(n): bool { return n.security === WifiSecurityType.Open || n.security === WifiSecurityType.Owe; }
    function toggleWifi() { Networking.wifiEnabled = !Networking.wifiEnabled; }

    // ---- Bluetooth
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool bluetooth: adapter?.enabled ?? false
    readonly property var btDevice: adapter?.devices.values.find(d => d.connected) ?? null
    readonly property string btIcon: !bluetooth ? "bluetooth_disabled" : btDevice ? "bluetooth_connected" : "bluetooth"
    // Connected first, then paired, then by name. Unnamed devices are hidden.
    readonly property var btDevices: [...(adapter?.devices.values ?? [])].filter(d => d.deviceName)
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
    property int searchUsers: 0   // looks for new devices only while a menu is open
    Binding { target: root.adapter; property: "discovering"; value: root.bluetooth && root.searchUsers > 0; when: root.adapter !== null }
    // Turning it on: if the radio is switched off (rfkill "soft blocked", which is how a laptop's
    // airplane key or a past "off" leaves it), unblock it first, then power the adapter on.
    readonly property bool btBlocked: !adapter || adapter.state === BluetoothAdapterState.Blocked
    function toggleBluetooth() {
        if (bluetooth) { adapter.enabled = false; return; }
        if (btBlocked) { unblock.running = true; return; }
        adapter.enabled = true;
    }
    Process {
        id: unblock
        command: ["rfkill", "unblock", "bluetooth"]
        onExited: { powerOn.tries = 0; powerOn.start(); }
    }
    // The adapter needs a moment after rfkill before it can be powered on
    Timer {
        id: powerOn
        property int tries: 0
        interval: 250; repeat: true
        onTriggered: {
            if (root.adapter && !root.btBlocked) { root.adapter.enabled = true; stop(); }
            else if (++tries > 20) { stop(); console.warn("Bluetooth: still blocked after rfkill unblock"); }
        }
    }
    function deviceIcon(icon: string): string {
        if (icon.startsWith("audio")) return "headphones";
        if (icon.includes("phone")) return "smartphone";
        if (icon.includes("mouse")) return "mouse";
        if (icon.includes("keyboard")) return "keyboard";
        if (icon.includes("gaming")) return "sports_esports";
        if (icon.includes("computer")) return "computer";
        return "bluetooth";
    }
}
