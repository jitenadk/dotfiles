import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Next wallpaper from the folder. Right click: a random one.
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "wallpaper"
    onClicked: Wallpapers.next()
    onRightClicked: Wallpapers.random()
    tip: "Next wallpaper  ·  right click for a random one"
}
