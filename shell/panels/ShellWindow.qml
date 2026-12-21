import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// One transparent window per screen holding the frame, bar and panels
PanelWindow {
    id: win
    readonly property string panel: Panels.screen === screen.name ? Panels.current : ""
    readonly property int l: Config.inset("left")
    readonly property int r: Config.inset("right")
    readonly property int t: Config.inset("top")
    readonly property int b: Config.inset("bottom")

    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "myshell"
    WlrLayershell.keyboardFocus: panel ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Clicks pass through except on these. An open panel takes the whole screen.
    mask: Region {
        item: win.panel ? full : bar
        Region { item: popups }
    }

    // While on, the screen doesn't lock or turn off by itself
    IdleInhibitor { window: win; enabled: Toggles.keepAwake }

    Item {
        id: full
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.close()
        MouseArea { anchors.fill: parent; enabled: win.panel !== ""; onClicked: Panels.close() }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: Theme.panel
                fillRule: ShapePath.OddEvenFill
                PathRectangle { width: win.width; height: win.height }
                PathRectangle {
                    x: win.l; y: win.t
                    width: win.width - win.l - win.r; height: win.height - win.t - win.b
                    radius: Config.frame.enabled ? Config.frame.rounding : 0
                }
            }
        }
        Bar {
            id: bar
            readonly property string pos: Config.bar.position
            x: pos === "right" ? win.width - width : 0
            y: pos === "bottom" ? win.height - height : 0
            width: Config.vertical ? Config.bar.thickness : win.width
            height: Config.vertical ? win.height : Config.bar.thickness
        }
        Item {
            id: inner
            anchors { fill: parent; leftMargin: win.l; rightMargin: win.r; topMargin: win.t; bottomMargin: win.b }

            Drawer {
                anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
                edge: "bottom"
                open: win.panel === "launcher"
                contentWidth: 600; contentHeight: 480
                content: Component { AppLauncher {} }
            }
            Drawer {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                edge: "right"
                open: win.panel === "control"
                contentWidth: 380; contentHeight: Math.min(760, inner.height - 80)
                content: Component { ControlCenter {} }
            }
            Drawer {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                edge: "right"
                open: win.panel === "session"
                contentWidth: 96; contentHeight: 420
                content: Component { SessionMenu {} }
            }
            Drawer {
                anchors { top: parent.top; horizontalCenter: parent.horizontalCenter }
                edge: "top"
                open: win.panel === "dashboard"
                contentWidth: Math.min(1120, inner.width - 80); contentHeight: 330
                content: Component { Dashboard {} }
            }
            Drawer {
                anchors { top: parent.top; horizontalCenter: parent.horizontalCenter }
                edge: "top"
                open: win.panel === "settings"
                contentWidth: Math.min(820, inner.width - 80); contentHeight: Math.min(600, inner.height - 80)
                content: Component { Settings {} }
            }
            Osd { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } blocked: win.panel !== "" }
            NotificationPopups {
                id: popups
                anchors { right: parent.right; top: parent.top; margins: 12 }
                hidden: win.panel === "control"
            }
        }
    }
}
