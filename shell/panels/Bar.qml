import QtQuick
import qs.config
import qs.widgets

// Loads widgets/<Name>.qml for each name in Config.bar.start, center and end
Item {
    id: root
    readonly property bool vertical: Config.vertical
    component Section: Grid {
        id: section
        property var names
        columns: root.vertical ? 1 : 99
        spacing: 8
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
        Repeater {
            model: section.names
            Loader {
                required property string modelData
                source: Qt.resolvedUrl("../widgets/" + modelData + ".qml")
                visible: status === Loader.Ready && (item?.shown ?? true)
                onStatusChanged: if (status === Loader.Error) console.warn("Bar widget failed to load:", modelData)
            }
        }
    }
    Section {
        names: Config.bar.start
        x: root.vertical ? (root.width - width) / 2 : 10
        y: root.vertical ? 10 : (root.height - height) / 2
    }
    Section { names: Config.bar.center; anchors.centerIn: parent }
    Section {
        names: Config.bar.end
        x: root.vertical ? (root.width - width) / 2 : root.width - width - 10
        y: root.vertical ? root.height - height - 10 : (root.height - height) / 2
    }
}
