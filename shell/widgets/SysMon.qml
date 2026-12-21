import QtQuick
import qs.components
import qs.config
import qs.services
import qs.cards

// CPU and memory rings. Point at it for graphs and the busiest programs.
Pill {
    id: root
    Component.onCompleted: SysInfo.users++
    Component.onDestruction: SysInfo.users--
    component Gauge: Item {
        property alias value: ring.value
        property alias tint: ring.tint
        property string icon
        width: root.across - 10
        height: width
        Ring { id: ring; anchors.fill: parent; track: Theme.surfaceHigh }
        Icon { anchors.centerIn: parent; size: 14; text: parent.icon; color: Theme.subtext }
    }
    Gauge { value: SysInfo.cpu; icon: "memory"; tint: Theme.accent }
    Gauge { value: SysInfo.ram; icon: "memory_alt"; tint: Theme.secondary }
    TapHandler { onTapped: Panels.toggle("sidebar", "system") }
    tipCard: SystemCard {}
}
