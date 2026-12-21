import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Wallpapers: click for the picker, right click for a random one, scroll for the next or last.
Button {
    implicitWidth: Config.bar.thickness - 8
    implicitHeight: implicitWidth
    icon: "wallpaper"
    onClicked: Panels.toggle("wallpapers")
    onRightClicked: Wallpapers.random()
    onScrolled: d => d > 0 ? Wallpapers.previous() : Wallpapers.next()
    tip: "Pick a wallpaper  ·  right click for a random one  ·  scroll for the next"
}
