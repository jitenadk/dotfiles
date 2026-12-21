import QtQuick
import qs.config

// Text in the shell's font, size and colour. Use it instead of Text.
Text {
    font.family: Config.appearance.font
    font.pixelSize: Theme.fs
    color: Theme.text
    elide: Text.ElideRight
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
}
