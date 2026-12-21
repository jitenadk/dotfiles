import QtQuick
import QtQuick.Effects
import qs.config

// The see-through, lit-edge surface that islands, panels and popups are made of
Item {
    id: root
    property real radius: Theme.radius
    property color fill: Theme.glass
    property real shadow: 1
    RectangularShadow {
        anchors.fill: parent
        visible: root.shadow > 0
        radius: root.radius
        blur: 26
        spread: -4
        offset.y: 8
        color: Qt.alpha("black", 0.3 * root.shadow)
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.fill
        border { width: 1; color: Theme.stroke }
    }
    // Light falls from the top
    Rectangle {
        anchors { fill: parent; margins: 1 }
        radius: Math.max(0, root.radius - 1)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(Theme.text, 0.06) }
            GradientStop { position: 0.45; color: "transparent" }
        }
    }
}
