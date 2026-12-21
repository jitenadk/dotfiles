import qs.components
import qs.config
import qs.services

Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: Net.btIcon
    onClicked: Panels.toggle("control", "bluetooth")
    onRightClicked: Net.toggleBluetooth()
}
