import QtQuick
import qs.components
import qs.config
import qs.services

// The focus timer, while it runs. Click to pause, right click for the side panel.
Pill {
    id: root
    readonly property bool shown: Focus.active
    padding: 8
    spacing: 6
    tip: Focus.paused ? "Paused  ·  click to go on" : "Focus timer  ·  click to pause"
    Ring {
        width: root.across - 14; height: width
        value: Focus.progress
        smooth: false
        tint: Focus.paused ? Theme.subtext : Theme.accent
        thickness: 2.5
    }
    Label { text: Focus.text; font { family: Theme.mono; pixelSize: Theme.fs - 1 } color: Focus.paused ? Theme.subtext : Theme.text; visible: !Config.vertical }
    TapHandler { acceptedButtons: Qt.LeftButton | Qt.RightButton; onTapped: (p, b) => b === Qt.RightButton ? Panels.toggle("sidebar", "focus") : Focus.toggle() }
}
