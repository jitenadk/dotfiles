import qs.components
import qs.config
import qs.services

Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "power_settings_new"
    tint: Theme.error
    onClicked: Panels.toggle("session")
    tip: "Power  ·  Super + Esc"
}
