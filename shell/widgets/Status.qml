import QtQuick
import Quickshell.Services.UPower
import qs.cards
import qs.components
import qs.config
import qs.services

// Network, Bluetooth, volume and battery. Click an icon for its menu; scroll on the
// speaker for volume, on the battery for brightness.
Pill {
    id: root
    padding: 9
    spacing: 8
    tipCard: StatusCard {}
    readonly property var battery: UPower.displayDevice
    readonly property int percent: Math.round((battery?.percentage ?? 0) * 100)
    readonly property bool charging: !UPower.onBattery
    component Entry: Icon {
        signal clicked()
        signal scrolled(real delta)
        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
            onWheel: e => parent.scrolled(e.angleDelta.y)
        }
    }
    Entry { text: Net.icon; onClicked: Panels.toggle("control", "wifi") }
    Entry { text: Net.btIcon; onClicked: Panels.toggle("control", "bluetooth") }
    Entry {
        text: Audio.icon
        onClicked: Audio.toggleMute()
        onScrolled: d => d > 0 ? Audio.up() : Audio.down()
    }
    Entry {
        visible: root.battery?.isLaptopBattery ?? false
        text: root.charging ? "battery_charging_full" : root.percent > 85 ? "battery_full" : root.percent > 55 ? "battery_5_bar"
            : root.percent > 25 ? "battery_3_bar" : "battery_alert"
        color: !root.charging && root.percent <= 25 ? Theme.error : Theme.text
        filled: true
        onClicked: Panels.toggle("control")
        onScrolled: d => d > 0 ? Brightness.up() : Brightness.down()
    }
    Label { visible: root.battery?.isLaptopBattery ?? false; text: root.percent; font.pixelSize: Theme.fs - 2; color: Theme.subtext }
}
