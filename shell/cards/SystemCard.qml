import QtQuick
import qs.components
import qs.config
import qs.services

// Pointing at the system rings: CPU and memory graphs, temperature, disk, network speed
Column {
    spacing: 8
    width: 290
    Component.onCompleted: SysInfo.users++
    Component.onDestruction: SysInfo.users--
    component Meter: Column {
        property string title
        property real value
        property var history
        property color tint
        width: parent.width
        spacing: 2
        Row {
            width: parent.width
            Label { width: parent.width - pct.width; text: parent.parent.title; color: Theme.subtext }
            Label { id: pct; text: Math.round(parent.parent.value * 100) + "%"; font { family: Theme.mono; bold: true } color: parent.parent.tint }
        }
        Graph { width: parent.width; height: 34; values: parent.history; tint: parent.tint }
    }
    Meter { title: "Processor"; value: SysInfo.cpu; history: SysInfo.cpuHistory; tint: Theme.accent }
    Meter { title: "Memory"; value: SysInfo.ram; history: SysInfo.ramHistory; tint: Theme.secondary }
    InfoRow { width: parent.width; icon: "device_thermostat"; label: "Temperature"; value: SysInfo.temp ? Math.round(SysInfo.temp) + "°C" : "—"; tint: SysInfo.temp > 80 ? Theme.error : Theme.accent }
    InfoRow { width: parent.width; icon: "hard_drive"; label: "Disk used"; value: Math.round(SysInfo.disk * 100) + "%" }
    InfoRow { width: parent.width; icon: "swap_vert"; label: "Network"; value: "↓ " + SysInfo.speed(SysInfo.down) + "   ↑ " + SysInfo.speed(SysInfo.up) }
    InfoRow { width: parent.width; icon: "schedule"; label: "Up for"; value: SysInfo.uptime }
}
