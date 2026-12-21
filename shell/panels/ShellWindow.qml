import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// One transparent window per screen: the three islands, their panels and popups.
// Which island opens which panel, and how big, is set below.
PanelWindow {
    id: win
    readonly property string panel: Panels.screen === screen.name ? Panels.current : ""
    readonly property bool vertical: Config.vertical
    // Room left for a panel between the islands' edge and the far side
    readonly property real room: (vertical ? width : height) - Config.bar.gap * 2

    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "myshell"
    WlrLayershell.keyboardFocus: panel ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Clicks pass through except on these. An open panel takes the whole screen.
    mask: Region {
        item: win.panel ? full : startIsland
        Region { item: centerIsland }
        Region { item: endIsland }
        Region { item: popups }
        Region { item: hover.on ? hover : null }
    }

    // While on, the screen doesn't lock or turn off by itself
    IdleInhibitor { window: win; enabled: Toggles.keepAwake }

    Item {
        id: full
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.close()

        // Dim the desktop a little behind the bigger panels
        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: ["launcher", "settings", "keys"].includes(win.panel) ? Config.appearance.dim
                : win.panel === "sidebar" ? Config.appearance.dim * 0.5 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.dur(300) } }
        }
        MouseArea { anchors.fill: parent; enabled: win.panel !== ""; onClicked: Panels.close() }

        Island {
            id: startIsland
            align: "start"
            names: Config.bar.start
        }
        Island {
            id: centerIsland
            align: "center"
            names: Config.bar.center
            want: ["launcher", "dashboard", "settings", "keys", "wallpapers"].includes(win.panel) ? win.panel : ""
            peek: Osd.showing && !win.panel
            peekItem: Component { OsdPeek {} }
            panels: ({
                launcher: { w: Math.min(Config.launcher.width, win.width - 40), h: Math.min(Config.launcher.height, win.room), item: launcher },
                keys: { w: Math.min(900, win.width - 40), h: Math.min(620, win.room), item: keys },
                dashboard: { w: Math.min(1040, win.width - 40), h: Math.min(350, win.room), item: dashboard },
                settings: { w: Math.min(880, win.width - 40), h: Math.min(620, win.room), item: settings },
                wallpapers: { w: Math.min(1180, win.width - 40), h: Math.min(320, win.room), item: wallpapers }
            })
        }
        Island {
            id: endIsland
            align: "end"
            names: Config.bar.end
            want: ["control", "session"].includes(win.panel) ? win.panel : ""
            panels: ({
                control: { w: 400, h: Math.min(760, win.room), item: control },
                session: win.vertical ? { w: 132, h: 470, item: session } : { w: 460, h: 140, item: session }
            })
        }
        Component { id: launcher; AppLauncher {} }
        Component { id: dashboard; Dashboard {} }
        Component { id: settings; Settings {} }
        Component { id: control; ControlCenter {} }
        Component { id: session; SessionMenu {} }
        Component { id: keys; KeysPanel {} }
        Component { id: wallpapers; WallpaperPicker {} }

        SidePanel { open: win.panel === "sidebar" }

        // Details about the bar widget under the mouse
        HoverCard { id: hover; area: full; allowed: !win.panel }

        NotificationPopups {
            id: popups
            readonly property string at: Config.notifications.position
            readonly property bool onLeft: at.endsWith("left")
            readonly property bool onBottom: at.startsWith("bottom")
            fromLeft: onLeft
            x: onLeft ? Config.inset("left") + 12 : parent.width - width - Config.inset("right") - 12
            y: onBottom ? parent.height - height - Config.inset("bottom") - 12 : Config.inset("top") + 12
            hidden: win.panel === "control" || win.panel === "sidebar"
        }
    }
}
