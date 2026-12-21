import QtQuick
import qs.config

// Capsule that groups things on the bar and follows the bar's direction.
Rectangle {
    id: root
    default property alias content: grid.data
    property int spacing: 4
    property int padding: 5
    readonly property int across: Config.bar.thickness - 8
    implicitWidth: Config.vertical ? across : grid.implicitWidth + padding * 2
    implicitHeight: Config.vertical ? grid.implicitHeight + padding * 2 : across
    radius: Math.min(across / 2, Theme.radius)
    color: "transparent"      // the island is the background
    Grid {
        id: grid
        anchors.centerIn: parent
        columns: Config.vertical ? 1 : 99
        spacing: root.spacing
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
    }
}
