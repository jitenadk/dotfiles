import qs.components
import qs.config
import qs.services

// The power button: opens the power menu (log out, sleep, restart, shut down).
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "power_settings_new"
    tint: Theme.error
    onClicked: Panels.toggle("session")
    tip: "Power  ·  Super + Esc"
}
