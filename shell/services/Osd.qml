pragma Singleton
import QtQuick
import Quickshell
import qs.config
import qs.services

// Volume or brightness just changed: the middle island shows it for a moment.
// While the pointer is on it, it stays, and you can scroll or click to change it.
// Turn it off in Settings > System (controls.osd).
Singleton {
    id: root
    property bool showing: false
    property bool bright: false
    property bool ready: false
    property bool held: false           // the pointer is on it
    function show(b) {
        if (!ready || !Config.controls.osd) return;
        bright = b; showing = true; hide.restart();
    }
    onHeldChanged: if (!held) hide.restart()
    Timer { id: hide; interval: 1600; onTriggered: if (root.held) restart(); else root.showing = false }
    Timer { interval: 1500; running: true; onTriggered: root.ready = true }  // ignore changes at startup
    Connections {
        target: Audio
        function onVolumeChanged() { root.show(false); }
        function onMutedChanged() { root.show(false); }
    }
    Connections { target: Brightness; function onChanged() { root.show(true); } }
}
