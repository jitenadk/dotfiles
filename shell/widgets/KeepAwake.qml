import qs.components
import qs.config
import qs.services

// Click to keep the screen from locking or turning off
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "coffee"
    active: Toggles.keepAwake
    onClicked: Toggles.keepAwake = !Toggles.keepAwake
    tip: Toggles.keepAwake ? "Staying awake: click to allow sleep" : "Keep the screen awake"
}
