pragma Singleton
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth

Singleton {
    readonly property var active: {
        for (const d of Networking.devices.values)
            for (const n of d.networks?.values ?? [])
                if (n.connected) return n;
        return null;
    }
    readonly property bool wired: Networking.devices.values.some(d => d.connected && d.type === DeviceType.Wired)
    readonly property string name: wired ? "Ethernet" : (active?.name ?? (Networking.wifiEnabled ? "Not connected" : "Off")) || ""
    readonly property string icon: {
        if (wired) return "lan";
        if (!Networking.wifiEnabled) return "wifi_off";
        const s = active?.signalStrength ?? -1;
        return s < 0 ? "signal_wifi_0_bar" : s < 0.4 ? "wifi_1_bar" : s < 0.7 ? "wifi_2_bar" : "wifi";
    }
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool bluetooth: adapter?.enabled ?? false
    readonly property var btDevice: adapter?.devices.values.find(d => d.connected) ?? null
    readonly property string btIcon: !bluetooth ? "bluetooth_disabled" : btDevice ? "bluetooth_connected" : "bluetooth"
    function toggleWifi() { Networking.wifiEnabled = !Networking.wifiEnabled; }
    function toggleBluetooth() { if (adapter) adapter.enabled = !adapter.enabled; }
}
