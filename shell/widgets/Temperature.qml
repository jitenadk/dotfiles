import QtQuick
import qs.components
import qs.config
import qs.services

// CPU temperature. Turns red when it's hot.
Pill {
    readonly property bool shown: SysInfo.temp > 0
    padding: 8
    spacing: 2
    Component.onCompleted: SysInfo.users++
    Component.onDestruction: SysInfo.users--
    tip: "Processor temperature"
    Icon { text: "device_thermostat"; size: Theme.fs + 3; color: SysInfo.temp > 80 ? Theme.error : Theme.secondary }
    Label { text: Math.round(SysInfo.temp) + "°"; font.pixelSize: Theme.fs - 1 }
}
