import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Time and date. Click for the dashboard.
Item {
    id: root
    readonly property bool vertical: Config.vertical
    implicitWidth: grid.implicitWidth + 8
    implicitHeight: grid.implicitHeight + (vertical ? 8 : 0)
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Grid {
        id: grid
        anchors.centerIn: parent
        columns: root.vertical ? 1 : 2
        spacing: root.vertical ? 2 : 8
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter
        Label {
            text: Qt.formatDateTime(clock.date, root.vertical ? (Config.appearance.clock24 ? "HH\nmm" : "h\nmm") : (Config.appearance.clock24 ? "HH:mm" : "h:mm AP"))
            font.pixelSize: Theme.fs + 2
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
        }
        Label {
            text: Qt.formatDateTime(clock.date, root.vertical ? "ddd\nd" : "ddd d")
            font.pixelSize: Theme.fs - 1
            color: Theme.subtext
            horizontalAlignment: Text.AlignHCenter
        }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Panels.toggle("dashboard") }
}
