import QtQuick
import qs.components
import qs.config
import qs.services

// Current temperature. Click for the dashboard.
Pill {
    readonly property bool shown: Weather.ready
    padding: 8
    Icon { text: Weather.icon; color: Theme.secondary; filled: true; size: Theme.fs + 5 }
    Label { text: Math.round(Weather.temperature) + "°"; font.pixelSize: Theme.fs - 1 }
    TapHandler { onTapped: Panels.toggle("dashboard") }
}
