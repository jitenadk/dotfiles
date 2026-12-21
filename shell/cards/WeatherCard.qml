import QtQuick
import qs.components
import qs.config
import qs.services

// Pointing at the weather: now and the next days
Column {
    spacing: 10
    Row {
        spacing: 12
        Icon { text: Weather.icon; size: 44; color: Theme.secondary; filled: true }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Label { text: Math.round(Weather.temperature) + Weather.unit + "  " + Weather.description; font.bold: true; font.pixelSize: Theme.fs + 2 }
            Label { text: Weather.place; color: Theme.subtext }
        }
    }
    Row {
        spacing: 18
        Repeater {
            model: Weather.days
            Column {
                required property var modelData
                required property int index
                spacing: 2
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: index === 0 ? "Today" : Qt.formatDate(new Date(modelData.date), "ddd"); color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
                Icon { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.iconFor(modelData.code, true); size: 24 }
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(modelData.high) + "° " + Math.round(modelData.low) + "°"; font.pixelSize: Theme.fs - 2 }
            }
        }
    }
}
