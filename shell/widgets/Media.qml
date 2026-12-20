import QtQuick
import qs.components
import qs.config
import qs.services

// Click: play/pause. Right click: next. Hidden when nothing is playing.
Button {
    readonly property bool shown: Player.active !== null
    implicitWidth: Config.bar.thickness - 12
    implicitHeight: implicitWidth
    base: Theme.surface
    tint: Theme.secondary
    icon: Player.active?.isPlaying ? "pause" : "play_arrow"
    onClicked: Player.active.togglePlaying()
    onRightClicked: Player.active.next()
}
