pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config

// Window gaps: runs hypr/gaps.lua with where the bar is, whether it is hidden, and game mode.
// The bar's edge gets a small gap, set in hypr/settings.lua (bar_gap).
Singleton {
    id: root
    readonly property string code: `myshell_bar = { edge = "${Config.bar.position}", hidden = ${Panels.barHidden}, gaming = ${Config.gaming} }; `
        + `dofile("${Quickshell.shellPath("../hypr/gaps.lua")}")`
    onCodeChanged: apply.restart()
    Component.onCompleted: apply.restart()
    Timer { id: apply; interval: 60; onTriggered: if (Hyprland.usingLua) Quickshell.execDetached(["hyprctl", "eval", root.code]) }
    Connections {
        target: Hyprland
        function onRawEvent(event) { if (event.name === "configreloaded") apply.restart(); }
    }
}
