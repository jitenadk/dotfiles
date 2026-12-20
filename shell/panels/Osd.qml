import QtQuick
import qs.components
import qs.config
import qs.services

// Pops up when volume or brightness changes
Drawer {
    id: root
    property bool blocked: false
    property bool bright: false
    property bool ready: false
    edge: "bottom"
    open: timer.running && !blocked
    contentWidth: 300; contentHeight: 66
    function show(b) { if (ready) { bright = b; timer.restart(); } }
    Timer { id: timer; interval: 1500 }
    Timer { interval: 1500; running: true; onTriggered: root.ready = true }  // ignore startup changes
    Connections {
        target: Audio
        function onVolumeChanged() { root.show(false); }
        function onMutedChanged() { root.show(false); }
    }
    Connections { target: Brightness; function onChanged() { root.show(true); } }
    content: Component {
        Item {
            Slider {
                anchors { left: parent.left; right: parent.right; margins: 18; verticalCenter: parent.verticalCenter }
                icon: root.bright ? "brightness_medium" : Audio.icon
                value: root.bright ? Brightness.value : Audio.muted ? 0 : Audio.volume
                onMoved: v => root.bright ? Brightness.set(v) : Audio.setVolume(v)
            }
        }
    }
}
