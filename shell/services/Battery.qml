pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.config

// Warns once at each level in Config.battery.warnAt while on battery
Singleton {
    id: root
    readonly property var device: UPower.displayDevice
    readonly property bool present: device?.isLaptopBattery ?? false
    readonly property int percent: Math.round((device?.percentage ?? 0) * 100)
    readonly property bool charging: !UPower.onBattery
    property int warned: 101

    onChargingChanged: if (charging) warned = 101
    onPercentChanged: {
        if (!present || charging || !Config.battery.warnings) return;
        const level = [...Config.battery.warnAt].sort((a, b) => a - b).find(l => percent <= l && l < warned);
        if (level === undefined) return;
        warned = level;
        const last = level === Math.min(...Config.battery.warnAt);
        Quickshell.execDetached(["notify-send", "-a", "Battery", "-i", "battery-caution", "-u", last ? "critical" : "normal",
            `Battery at ${percent}%`, last ? "Plug in now, or the laptop will sleep soon." : "Time to find a charger."]);
    }
}
