import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Warm screen at night. Scroll to change how warm.
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "nightlight"
    active: Config.nightLight.enabled
    onClicked: Config.nightLight.enabled = !Config.nightLight.enabled
    onScrolled: d => Config.nightLight.temperature = Math.max(2500, Math.min(6000, Config.nightLight.temperature + (d > 0 ? -250 : 250)))
    tip: (Config.nightLight.enabled ? "Night light on, " + Config.nightLight.temperature + " K" : "Night light off") + "  ·  scroll for warmth"
}
