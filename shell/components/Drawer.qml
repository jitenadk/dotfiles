import QtQuick
import QtQuick.Shapes
import qs.config

// A panel that grows out of a screen edge, with curved joins to the frame.
Item {
    id: root
    property string edge: "bottom"
    property bool open: false
    property real contentWidth: 400
    property real contentHeight: 300
    property Component content
    readonly property bool flat: edge === "top" || edge === "bottom"

    property real progress: open ? 1 : 0
    Behavior on progress {
        NumberAnimation { duration: Theme.dur(root.open ? 420 : 260); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }
    }
    visible: progress > 0.002
    width: flat ? contentWidth : Math.round(contentWidth * progress)
    height: flat ? Math.round(contentHeight * progress) : contentHeight

    // Draw in (along the edge, away from the edge) and map to x/y
    readonly property string path: {
        const len = flat ? width : height, depth = flat ? height : width;
        const r = Math.min(Config.frame.rounding, depth / 2);
        const p = (a, d) => edge === "bottom" ? `${a} ${height - d}` : edge === "top" ? `${a} ${d}`
            : edge === "right" ? `${width - d} ${a}` : `${d} ${a}`;
        const inner = edge === "bottom" || edge === "left" ? 0 : 1, outer = 1 - inner;
        const arc = (s, a, d) => `A ${r} ${r} 0 0 ${s} ${p(a, d)} `;
        return `M ${p(-r, 0)} ` + arc(inner, 0, r) + `L ${p(0, depth - r)} ` + arc(outer, r, depth)
            + `L ${p(len - r, depth)} ` + arc(outer, len, depth - r) + `L ${p(len, r)} ` + arc(inner, len + r, 0) + "Z";
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: -1; fillColor: Theme.panel; PathSvg { path: root.path } }
    }
    MouseArea { anchors.fill: parent }  // clicks here don't close the panel
    Item {
        anchors.fill: parent
        clip: true
        Loader {
            active: root.visible
            width: root.contentWidth
            height: root.contentHeight
            x: root.edge === "left" ? parent.width - width : 0
            y: root.edge === "top" ? parent.height - height : 0
            sourceComponent: root.content
        }
    }
}
