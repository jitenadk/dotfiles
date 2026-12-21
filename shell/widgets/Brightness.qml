import QtQuick
import qs.components
import qs.config
import qs.services

// Screen brightness. Scroll to change, click for the control center.
// Hidden on computers without a backlight (most desktops).
Pill {
    readonly property bool shown: Brightness.available
    padding: 8
    tip: "Brightness " + Math.round(Brightness.value * 100) + "%  ·  scroll to change"
    Icon { text: Brightness.value > 0.66 ? "brightness_high" : Brightness.value > 0.33 ? "brightness_medium" : "brightness_low" }
    Label { text: Math.round(Brightness.value * 100); font.pixelSize: Theme.fs - 2; color: Theme.subtext }
    TapHandler { onTapped: Panels.toggle("control") }
    WheelHandler { onWheel: e => e.angleDelta.y > 0 ? Brightness.up() : Brightness.down() }
}
