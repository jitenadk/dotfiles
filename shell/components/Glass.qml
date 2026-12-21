import QtQuick
import QtQuick.Effects
import qs.config

// The see-through, lit-edge surface that islands, panels and popups are made of
Item {
    id: root
    property real radius: Theme.radius
    property color fill: Theme.glass
    property real shadow: 1
    property bool flip: false
    RectangularShadow {
        anchors.fill: parent
        visible: root.shadow > 0 && Config.appearance.shadows
        radius: (Theme.corner(root.radius, 0) + Theme.corner(root.radius, 1)) / 2
        blur: 26
        spread: -4
        offset.y: 8
        color: Qt.alpha("black", 0.3 * root.shadow)
    }
    Shaped {
        anchors.fill: parent
        radius: root.radius
        flip: root.flip
        color: root.fill
        border { width: 1; color: Theme.stroke }
    }
    // Light falls from the top
    Shaped {
        anchors { fill: parent; margins: 1 }
        radius: Math.max(0, root.radius - 1)
        flip: root.flip
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(Theme.text, 0.06) }
            GradientStop { position: 0.45; color: "transparent" }
        }
    }
}
