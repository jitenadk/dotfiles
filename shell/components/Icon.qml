import QtQuick
import qs.config

// An icon from the Material Symbols font: text is the icon's name, like "wifi".
// Names: https://fonts.google.com/icons
Text {
    property real size: Theme.fs + 7
    property bool filled: false
    font.family: "Material Symbols Rounded"
    font.pixelSize: size
    font.variableAxes: ({ "FILL": filled ? 1 : 0 })
    color: Theme.text
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
