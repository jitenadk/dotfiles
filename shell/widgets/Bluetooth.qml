import qs.components
import qs.config
import qs.services

// Bluetooth. Click for the device list, right click to turn it on or off.
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: Net.btIcon
    onClicked: Panels.toggle("control", "bluetooth")
    onRightClicked: Net.toggleBluetooth()
    tip: (Net.btDevice?.name ?? (Net.bluetooth ? "Bluetooth on" : "Bluetooth off")) + "  ·  right click to turn " + (Net.bluetooth ? "off" : "on")
}
