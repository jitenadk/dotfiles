import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

Pill {
    padding: 8
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Label {
        text: Qt.formatDateTime(clock.date, Config.vertical ? "HH\nmm" : "HH:mm")
        font.pixelSize: Theme.fs + 3
        font.bold: true
        color: Theme.accent
        horizontalAlignment: Text.AlignHCenter
        MouseArea { anchors.fill: parent; onClicked: Panels.toggle("control") }
    }
    Label {
        text: Qt.formatDateTime(clock.date, Config.vertical ? "ddd\nd" : "ddd d MMM")
        font.pixelSize: Theme.fs - 2
        color: Theme.subtext
        horizontalAlignment: Text.AlignHCenter
    }
}
