import qs.components
import qs.config
import qs.services

// Click to keep the screen from locking or turning off
Button {
    implicitWidth: Config.bar.thickness - 12
    implicitHeight: implicitWidth
    base: Theme.surface
    icon: "coffee"
    active: Toggles.keepAwake
    onClicked: Toggles.keepAwake = !Toggles.keepAwake
}
