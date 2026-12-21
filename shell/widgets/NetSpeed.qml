import QtQuick
import qs.components
import qs.config
import qs.services

// Download and upload speed
Pill {
    id: root
    padding: 8
    spacing: 4
    Component.onCompleted: SysInfo.users++
    Component.onDestruction: SysInfo.users--
    tip: "Download " + SysInfo.speed(SysInfo.down) + "  ·  upload " + SysInfo.speed(SysInfo.up)
    function short(b) { return b >= 1048576 ? (b / 1048576).toFixed(1) + "M" : b >= 1024 ? Math.round(b / 1024) + "K" : "0K"; }
    Icon { text: "arrow_downward"; size: 14; color: Theme.accent }
    Label { text: root.short(SysInfo.down); font { family: Theme.mono; pixelSize: Theme.fs - 2 } }
    Icon { text: "arrow_upward"; size: 14; color: Theme.secondary; visible: !Config.vertical }
    Label { text: root.short(SysInfo.up); font { family: Theme.mono; pixelSize: Theme.fs - 2 } visible: !Config.vertical }
}
