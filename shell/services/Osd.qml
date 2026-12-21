pragma Singleton
import QtQuick
import Quickshell
import qs.services

// Volume or brightness just changed: the middle island shows it for a moment
Singleton {
    id: root
    property bool showing: false
    property bool bright: false
    property bool ready: false
    function show(b) { if (ready) { bright = b; showing = true; hide.restart(); } }
    Timer { id: hide; interval: 1600; onTriggered: root.showing = false }
    Timer { interval: 1500; running: true; onTriggered: root.ready = true }  // ignore changes at startup
    Connections {
        target: Audio
        function onVolumeChanged() { root.show(false); }
        function onMutedChanged() { root.show(false); }
    }
    Connections { target: Brightness; function onChanged() { root.show(true); } }
}
