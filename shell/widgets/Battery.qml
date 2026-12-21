import QtQuick
import qs.cards
import qs.components
import qs.config
import qs.services

// Battery level, red when low. Hidden on computers without a battery.
Pill {
    readonly property bool shown: Battery.present
    padding: 8
    tipCard: StatusCard {}
    Icon {
        text: Battery.charging ? "battery_charging_full" : Battery.percent > 85 ? "battery_full" : Battery.percent > 55 ? "battery_5_bar"
            : Battery.percent > 25 ? "battery_3_bar" : "battery_alert"
        color: !Battery.charging && Battery.percent <= 20 ? Theme.error : Theme.text
        filled: true
    }
    Label { text: Battery.percent; font.pixelSize: Theme.fs - 2; color: Theme.subtext }
}
