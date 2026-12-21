import QtQuick
import Quickshell
import qs.components
import qs.config

// Pointing at the clock: seconds, the full date, and the month
Column {
    spacing: 8
    SystemClock { id: clock; precision: SystemClock.Seconds }
    Row {
        spacing: 2
        Label { id: hm; text: Qt.formatTime(clock.date, Config.appearance.clock24 ? "HH:mm" : "h:mm"); font.pixelSize: 30; font.weight: Font.DemiBold }
        Label { text: Qt.formatTime(clock.date, ":ss"); font { pixelSize: 18; family: Theme.mono } color: Theme.accent; anchors.baseline: hm.baseline }
    }
    Label {
        text: Qt.formatDate(clock.date, "dddd, d MMMM yyyy") + "  ·  week " + weekNumber(clock.date)
        color: Theme.subtext
        function weekNumber(d) {
            const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
            t.setUTCDate(t.getUTCDate() + 4 - (t.getUTCDay() || 7));
            return Math.ceil(((t - new Date(Date.UTC(t.getUTCFullYear(), 0, 1))) / 86400000 + 1) / 7);
        }
    }
    Calendar { width: 7 * 32 }
}
