import QtQuick
import QtQuick.Shapes
import qs.components
import qs.config
import qs.services

// CPU and memory rings
Pill {
    id: root
    Component.onCompleted: SysInfo.users++
    Component.onDestruction: SysInfo.users--
    component Ring: Item {
        id: ring
        property real value: 0
        property string icon
        property color tint
        width: root.across - 10
        height: width
        Behavior on value { NumberAnimation { duration: Theme.dur(500) } }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.surfaceHigh; strokeWidth: 3; fillColor: "transparent"
                PathAngleArc { centerX: ring.width / 2; centerY: centerX; radiusX: centerX - 2; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: ring.tint; strokeWidth: 3; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                PathAngleArc { centerX: ring.width / 2; centerY: centerX; radiusX: centerX - 2; radiusY: radiusX; startAngle: -90; sweepAngle: 360 * ring.value }
            }
        }
        Icon { anchors.centerIn: parent; size: 14; text: ring.icon; color: Theme.subtext }
    }
    Ring { value: SysInfo.cpu; icon: "memory"; tint: Theme.accent }
    Ring { value: SysInfo.ram; icon: "memory_alt"; tint: Theme.secondary }
}
