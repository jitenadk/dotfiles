import QtQuick
import qs.config

// A short line between widgets
Rectangle {
    implicitWidth: Config.vertical ? 18 : 2
    implicitHeight: Config.vertical ? 2 : 18
    radius: 1
    color: Theme.surfaceHigh
}
