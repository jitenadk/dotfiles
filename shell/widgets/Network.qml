import qs.components
import qs.config
import qs.services

Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: Net.icon
    onClicked: Panels.toggle("control", "wifi")
    tip: Net.name
}
