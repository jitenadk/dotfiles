import QtQuick
import QtQuick.Shapes
import qs.config

// A progress ring. value from 0 to 1 fills it clockwise from the top.
Item {
    id: root
    property real value: 0
    property color tint: Theme.accent
    property color track: Qt.alpha(Theme.text, 0.1)
    property real thickness: 3
    property bool smooth: true
    implicitWidth: 32
    implicitHeight: 32
    Behavior on value { enabled: root.smooth; NumberAnimation { duration: Theme.dur(500); easing.type: Easing.OutCubic } }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.track; strokeWidth: root.thickness; fillColor: "transparent"
            PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: Math.min(root.width, root.height) / 2 - root.thickness / 2; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
        }
        ShapePath {
            strokeColor: root.tint; strokeWidth: root.thickness; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: Math.min(root.width, root.height) / 2 - root.thickness / 2; radiusY: radiusX; startAngle: -90; sweepAngle: 360 * Math.max(0, Math.min(1, root.value)) }
        }
    }
}
