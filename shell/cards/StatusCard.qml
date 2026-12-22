import QtQuick
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.services

// Pointing at the status icons: network, Bluetooth, sound and battery in words
Column {
    spacing: 2
    width: 280
    readonly property var battery: UPower.displayDevice
    function hours(s) { const m = Math.round(s / 60); return m >= 60 ? Math.floor(m / 60) + " h " + m % 60 + " min" : m + " min"; }
    InfoRow { width: parent.width; icon: Net.icon; label: Net.wired ? "Wired" : "Wi-Fi"; value: Net.name }
    InfoRow { width: parent.width; icon: Net.btIcon; label: "Bluetooth"; value: !Net.bluetooth ? "Off" : Net.btDevice?.name ?? "On" }
    InfoRow { width: parent.width; icon: Audio.icon; label: "Volume"; value: Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "%" }
    InfoRow { width: parent.width; icon: Audio.micMuted ? "mic_off" : "mic"; label: "Microphone"; value: Audio.micMuted ? "Muted" : "On" }
    InfoRow { width: parent.width; icon: Power.icon; label: "Power"; value: Power.name + (Power.auto ? " (auto)" : "") }
    InfoRow {
        width: parent.width
        visible: parent.battery?.isLaptopBattery ?? false
        icon: UPower.onBattery ? "battery_5_bar" : "battery_charging_full"
        label: "Battery " + Math.round((parent.battery?.percentage ?? 0) * 100) + "%"
        value: UPower.onBattery ? (parent.battery?.timeToEmpty > 0 ? parent.hours(parent.battery.timeToEmpty) + " left" : "")
            : (parent.battery?.timeToFull > 0 ? "full in " + parent.hours(parent.battery.timeToFull) : "Charging")
    }
    Label { width: parent.width; topPadding: 6; wrapMode: Text.Wrap; text: "Click an icon for its menu · scroll on the speaker for volume"; color: Theme.subtext; font.pixelSize: Theme.fs - 3 }
}
