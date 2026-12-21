import QtQuick
import qs.components
import qs.config
import qs.services

// Shows while recording. Click to stop.
Button {
    readonly property bool shown: Toggles.recording
    implicitWidth: Config.bar.thickness - 12
    implicitHeight: implicitWidth
    base: Theme.surface
    icon: "stop_circle"
    tint: Theme.error
    onClicked: Toggles.toggleRecording()
    SequentialAnimation on opacity {
        running: Toggles.recording; loops: Animation.Infinite
        NumberAnimation { to: 0.4; duration: 800 } NumberAnimation { to: 1; duration: 800 }
    }
}
