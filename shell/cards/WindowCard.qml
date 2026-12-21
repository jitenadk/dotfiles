import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.components
import qs.config

// Pointing at the window title: the whole title and what the window is
Row {
    spacing: 12
    readonly property var w: Hyprland.activeToplevel
    readonly property var info: w?.lastIpcObject ?? ({})
    readonly property string app: w?.wayland?.appId ?? info.class ?? ""
    IconImage { implicitSize: 40; source: Quickshell.iconPath(DesktopEntries.heuristicLookup(parent.app)?.icon ?? parent.app, "application-x-executable"); anchors.verticalCenter: parent.verticalCenter }
    Column {
        width: 300
        spacing: 2
        Label { width: parent.width; text: parent.parent.w?.title ?? "Desktop"; font.bold: true; wrapMode: Text.Wrap; maximumLineCount: 3 }
        Label { width: parent.width; text: parent.parent.app || "No window"; color: Theme.subtext }
        Label {
            width: parent.width
            visible: parent.parent.w !== null
            text: "Workspace " + (parent.parent.w?.workspace?.name ?? "?") + (parent.parent.info.floating ? "  ·  floating" : "  ·  tiled")
                + (parent.parent.info.size ? "  ·  " + parent.parent.info.size[0] + "×" + parent.parent.info.size[1] : "")
            color: Theme.subtext; font.pixelSize: Theme.fs - 2
        }
    }
}
