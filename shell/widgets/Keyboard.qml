import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.components
import qs.config

// The keyboard layout, like "US". Click for the next layout.
Pill {
    id: root
    property string layout: ""
    padding: 8
    tip: "Keyboard layout  ·  click for the next"
    function short(name) {
        const inside = name.match(/\(([^)]+)\)/);
        return (inside ? inside[1] : name).slice(0, 2).toUpperCase();
    }
    // Ask for the main keyboard, so virtual keyboards (like wtype) don't change what's shown
    Process {
        id: query
        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const k = JSON.parse(text).keyboards;
                root.layout = root.short((k.find(x => x.main) ?? k[0])?.active_keymap ?? "");
            }
        }
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) { if (event.name === "activelayout") query.running = true; }
    }
    Label { text: root.layout; font.bold: true; font.pixelSize: Theme.fs - 1 }
    TapHandler { onTapped: Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"]) }
}
