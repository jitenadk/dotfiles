import QtQuick
import qs.components
import qs.config
import qs.services

// Scroll to change, click to mute, right click for the sound menu
Pill {
    padding: 8
    tip: (Audio.sink?.description ?? "Sound") + "  ·  scroll to change"
    Icon { text: Audio.icon }
    Label { text: Math.round(Audio.volume * 100); font.pixelSize: Theme.fs - 2; color: Theme.subtext }
    TapHandler { acceptedButtons: Qt.LeftButton | Qt.RightButton; onTapped: (p, b) => b === Qt.RightButton ? Panels.toggle("control", "sound") : Audio.toggleMute() }
    WheelHandler { onWheel: e => Audio.setVolume(Audio.volume + (e.angleDelta.y > 0 ? 0.05 : -0.05)) }
}
