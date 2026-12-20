import QtQuick
import qs.config

Text {
    font.family: Config.appearance.font
    font.pixelSize: Theme.fs
    color: Theme.text
    elide: Text.ElideRight
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
}
