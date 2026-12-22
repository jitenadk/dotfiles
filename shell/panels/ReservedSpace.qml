import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// Invisible strips that keep windows from covering the bar. A hidden bar keeps no space,
// so windows grow into it.
Scope {
    id: root
    required property var screen
    Variants {
        model: ["left", "right", "top", "bottom"]
        PanelWindow {
            required property string modelData
            readonly property bool side: modelData === "left" || modelData === "right"
            screen: root.screen
            anchors {
                left: modelData !== "right"; right: modelData !== "left"
                top: modelData !== "bottom"; bottom: modelData !== "top"
            }
            implicitWidth: 1
            implicitHeight: 1
            exclusiveZone: Panels.barHidden ? 0 : Config.inset(modelData)
            color: "transparent"
            mask: Region {}
            WlrLayershell.namespace: "myshell-space"
        }
    }
}
