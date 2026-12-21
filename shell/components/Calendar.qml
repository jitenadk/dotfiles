import QtQuick
import qs.config

// A month grid, weeks starting on Monday. Arrows change the month.
Column {
    id: root
    property date shown: new Date()
    readonly property date today: new Date()
    readonly property int year: shown.getFullYear()
    readonly property int month: shown.getMonth()
    readonly property var cells: {
        const first = (new Date(year, month, 1).getDay() + 6) % 7;   // Monday = 0
        return Array.from({ length: 42 }, (_, i) => new Date(year, month, i - first + 1));
    }
    function move(by) { shown = new Date(year, month + by, 1); }
    spacing: 6
    Row {
        width: parent.width
        Label { width: parent.width - 68; text: Qt.formatDate(root.shown, "MMMM yyyy"); font.bold: true; leftPadding: 4 }
        Button { implicitWidth: 30; implicitHeight: 26; icon: "chevron_left"; onClicked: root.move(-1) }
        Button { implicitWidth: 30; implicitHeight: 26; icon: "chevron_right"; onClicked: root.move(1) }
    }
    Grid {
        columns: 7
        Repeater {
            model: ["M", "T", "W", "T", "F", "S", "S"]
            Label { required property string modelData; width: 32; height: 22; text: modelData; color: Theme.subtext; horizontalAlignment: Text.AlignHCenter; font.pixelSize: Theme.fs - 2 }
        }
        Repeater {
            model: root.cells
            Rectangle {
                required property date modelData
                readonly property bool isToday: modelData.toDateString() === root.today.toDateString()
                width: 32; height: 28; radius: 14
                color: isToday ? Theme.accent : "transparent"
                Label {
                    anchors.centerIn: parent
                    text: parent.modelData.getDate()
                    color: parent.isToday ? Theme.onAccent : parent.modelData.getMonth() === root.month ? Theme.text : Theme.subtext
                    opacity: parent.modelData.getMonth() === root.month ? 1 : 0.4
                    font.bold: parent.isToday
                }
            }
        }
    }
    MouseArea { width: parent.width; height: 0; onWheel: e => root.move(e.angleDelta.y > 0 ? -1 : 1) }
}
