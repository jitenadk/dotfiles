import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config

// A control center page: back arrow, title, on/off switch, then a list
ColumnLayout {
    id: root
    property string title
    property bool on
    property string empty: "Nothing found"
    property alias model: list.model
    property alias delegate: list.delegate
    default property alias below: extra.data
    signal back()
    signal toggled()
    spacing: 12
    RowLayout {
        Button { icon: "arrow_back"; implicitWidth: 38; implicitHeight: 38; base: Theme.surface; onClicked: root.back() }
        Label { Layout.fillWidth: true; leftPadding: 6; text: root.title; font.pixelSize: Theme.fs + 5; font.bold: true }
        Button { text: root.on ? "On" : "Off"; active: root.on; base: Theme.surface; implicitWidth: 60; onClicked: root.toggled() }
    }
    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 6
        visible: root.on
        boundsBehavior: Flickable.StopAtBounds
        Label { anchors.centerIn: parent; visible: list.count === 0; text: root.empty; color: Theme.subtext }
    }
    Label { Layout.fillHeight: true; Layout.alignment: Qt.AlignHCenter; visible: !root.on; text: root.title + " is off"; color: Theme.subtext }
    Item { id: extra; Layout.fillWidth: true; implicitHeight: childrenRect.height }
}
