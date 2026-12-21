import QtQuick
import qs.config

// A rectangle in the shell's shape (Theme.shape): set radius, the corners follow.
// flip mirrors the shape left to right, for things on the other side of the screen.
Rectangle {
    property bool flip: false
    topLeftRadius: Theme.corner(radius, flip ? 1 : 0)
    topRightRadius: Theme.corner(radius, flip ? 0 : 1)
    bottomRightRadius: Theme.corner(radius, flip ? 3 : 2)
    bottomLeftRadius: Theme.corner(radius, flip ? 2 : 3)
}
