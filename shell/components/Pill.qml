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
    property string tip: ""             // shown when you point at it
    property Component tipCard: null    // or a whole card (see cards/)
    Grid {
        id: grid
        anchors.centerIn: parent
        columns: Config.vertical ? 1 : 99
        spacing: root.spacing
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
    }
    // Above the widgets, so it sees the mouse even over their click areas (clicks still go through)
    HoverTip { text: root.tip; card: root.tipCard; z: 1 }
}
