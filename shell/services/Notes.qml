pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The side panel's notes, kept in ~/.local/state/myshell/notes.md
Singleton {
    id: root
    readonly property string path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/myshell/notes.md"
    property string text: ""
    property bool saved: true
    // Saved a moment after you stop typing, and at once when the side panel closes
    function set(t: string) { if (t === text) return; text = t; saved = false; later.restart(); }
    Timer { id: later; interval: 600; onTriggered: root.save() }
    function save() { later.stop(); if (!saved) { file.setText(text); saved = true; } }
    Process { running: true; command: ["mkdir", "-p", root.path.replace(/\/[^/]*$/, "")] }
    FileView {
        id: file
        path: root.path
        blockWrites: true       // each save is finished before the next step
        printErrors: false
        onLoaded: root.text = text()
    }
}
