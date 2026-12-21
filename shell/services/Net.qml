pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth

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
    function toggleBluetooth() { if (adapter) adapter.enabled = !adapter.enabled; }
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
