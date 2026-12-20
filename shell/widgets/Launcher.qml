import qs.components
import qs.config
import qs.services

Button {
    implicitWidth: Config.bar.thickness - 12
    implicitHeight: implicitWidth
    icon: "apps"
    tint: Theme.accent
    active: Panels.current === "launcher"
    onClicked: Panels.toggle("launcher")
}
