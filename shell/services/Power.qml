pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.config

// Power profiles (saver, balanced, performance), through power-profiles-daemon.
// Auto (Config.power.auto) picks one by itself:
//   on battery, or the battery low   -> saver
//   plugged in                        -> balanced
//   game mode, or busy while plugged in (CPU above Config.power.busyAt for busyFor seconds) -> performance
// Game mode wins over "on battery", but not over a low battery. Picking a profile by hand turns
// auto off until you pick Auto again.
Singleton {
    id: root
    readonly property var names: ["Saver", "Balanced", "Performance"]
    readonly property var icons: ["energy_savings_leaf", "balance", "bolt"]
    readonly property int profile: PowerProfiles.profile
    readonly property string name: names[profile] ?? "Balanced"
    readonly property string icon: icons[profile] ?? "balance"

    readonly property bool auto: Config.power.auto
    readonly property bool onBattery: UPower.onBattery
    readonly property int percent: Math.round((UPower.displayDevice?.percentage ?? 1) * 100)
    readonly property bool low: onBattery && percent <= Config.power.lowAt
    property bool busy: false
    readonly property int wanted: low ? PowerProfile.PowerSaver
        : Config.gaming && Config.gameMode.performance ? PowerProfile.Performance
        : onBattery ? PowerProfile.PowerSaver
        : busy ? PowerProfile.Performance : PowerProfile.Balanced
    // Why auto chose it, for the control center
    readonly property string reason: low ? "battery low" : Config.gaming && Config.gameMode.performance ? "game mode" : onBattery ? "on battery" : busy ? "busy" : "plugged in"

    // Wait until power-profiles-daemon and UPower have answered, then follow wanted
    property bool ready: false
    Timer { running: true; interval: 3000; onTriggered: { root.ready = true; root.apply(); } }
    onWantedChanged: apply()
    onAutoChanged: apply()
    function apply() { if (ready && auto && PowerProfiles.profile !== wanted) PowerProfiles.profile = wanted; }

    function pick(p: int) { Config.power.auto = false; PowerProfiles.profile = p; }
    function setAuto() { Config.power.auto = true; apply(); }
    function next() { pick((profile + 1) % 3); }

    // Busy: CPU use, read from /proc/stat every 5 s, only while auto and plugged in
    property var last: [0, 0]
    property int over: 0        // seconds above busyAt
    property int under: 0       // seconds below it, once busy
    Timer {
        interval: 5000; repeat: true
        running: root.auto && !root.onBattery
        onRunningChanged: if (!running) { root.busy = false; root.over = 0; root.under = 0; }
        onTriggered: stat.reload()
    }
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = v.reduce((a, b) => a + b, 0), idle = v[3] + v[4];
            const dt = total - root.last[0], first = !root.last[0];
            const use = dt > 0 ? 1 - (idle - root.last[1]) / dt : 0;
            root.last = [total, idle];
            if (first) return;
            const at = Config.power.busyAt / 100;
            root.over = use > at ? root.over + 5 : 0;
            root.under = use < at * 0.6 ? root.under + 5 : 0;
            if (!root.busy && root.over >= Config.power.busyFor) root.busy = true;
            if (root.busy && root.under >= 60) root.busy = false;    // a minute of calm to go back
        }
    }
}
