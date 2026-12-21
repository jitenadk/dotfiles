import QtQuick
import qs.config

// icon   label ................ value      (used in hover cards and the side panel)
Item {
    id: root
    property string icon
    property string label
    property string value
    property color tint: Theme.accent
    implicitWidth: 260
    implicitHeight: 28
    Icon { id: glyph; anchors.verticalCenter: parent.verticalCenter; text: root.icon; size: Theme.fs + 4; color: root.tint }
    Label { anchors { left: glyph.right; leftMargin: 10; verticalCenter: parent.verticalCenter } text: root.label; color: Theme.subtext }
    Label {
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width: Math.min(implicitWidth, root.width * 0.6)
        horizontalAlignment: Text.AlignRight
        text: root.value
        font.weight: Font.DemiBold
    }
}
