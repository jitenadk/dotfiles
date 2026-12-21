import qs.components
import qs.config
import qs.services

Button {
    implicitWidth: Config.bar.thickness - 12
    implicitHeight: implicitWidth
    base: Theme.surface
    icon: Net.icon
    onClicked: Panels.toggle("control", "wifi")
}
