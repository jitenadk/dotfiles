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
    function set(t: string) { if (t === text) return; text = t; saved = false; later.restart(); }
    Timer { id: later; interval: 600; onTriggered: { mkdir.running = true; } }
    Process { id: mkdir; command: ["mkdir", "-p", root.path.replace(/\/[^/]*$/, "")]; onExited: { file.setText(root.text); root.saved = true; } }
    FileView {
        id: file
        path: root.path
        printErrors: false
        onLoaded: root.text = text()
    }
}
