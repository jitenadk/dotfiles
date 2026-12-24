pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.config

// Power profiles (saver, balanced, performance), through power-profiles-daemon (or tuned-ppd,
// which answers the same way), so it works on any computer that has one of them.
// Everything shown comes from the computer itself:
//   choices    the profiles it really has: every computer has saver and balanced, performance
//              only where the CPU or firmware supports it
//   firmware   the laptop's own mode, as the firmware reports it (/sys/firmware/acpi/
//              platform_profile, for example low-power, balanced, performance), empty if it has none
//   degraded   why performance is held back right now (too hot, lap detected), if it is
// A picked profile is checked a moment later; if the computer didn't take it, a notification says so.
// Auto (Config.power.auto) picks one by itself:
//   on battery, or the battery low   -> saver
//   plugged in                        -> balanced
//   game mode, or busy while plugged in (CPU above Config.power.busyAt for busyFor seconds) -> performance
// Game mode wins over "on battery", but not over a low battery. Picking a profile by hand turns
// auto off until you pick Auto again. Without performance, auto uses balanced instead.
Singleton {
    id: root
    readonly property var names: ["Saver", "Balanced", "Performance"]
    readonly property var icons: ["energy_savings_leaf", "balance", "bolt"]
    // Whether a power profiles service answers at all; without one there is nothing to pick
    property bool available: false
    readonly property bool hasPerformance: PowerProfiles.hasPerformanceProfile
    readonly property var choices: hasPerformance ? [0, 1, 2] : [0, 1]
    readonly property int profile: PowerProfiles.profile
    readonly property string name: available ? names[profile] ?? "Balanced" : "Not available"
    readonly property string icon: icons[profile] ?? "balance"
    readonly property string degraded: PowerProfiles.degradationReason === PerformanceDegradationReason.None ? ""
        : PerformanceDegradationReason.toString(PowerProfiles.degradationReason)
    readonly property string firmware: firmwareFile.text().trim()

    readonly property bool auto: Config.power.auto
    readonly property bool onBattery: UPower.onBattery
    readonly property int percent: Math.round((UPower.displayDevice?.percentage ?? 1) * 100)
    readonly property bool low: onBattery && percent <= Config.power.lowAt
    property bool busy: false
    readonly property int fast: hasPerformance ? PowerProfile.Performance : PowerProfile.Balanced
    readonly property int wanted: low ? PowerProfile.PowerSaver
        : Config.gaming && Config.gameMode.performance ? fast
        : onBattery ? PowerProfile.PowerSaver
        : busy ? fast : PowerProfile.Balanced
    // Why auto chose it, for the control center
    readonly property string reason: low ? "battery low" : Config.gaming && Config.gameMode.performance ? "game mode" : onBattery ? "on battery" : busy ? "busy" : "plugged in"

    // Wait until power-profiles-daemon and UPower have answered, then follow wanted
    property bool ready: false
    Timer { running: true; interval: 3000; onTriggered: { root.ready = true; root.apply(); } }
    onWantedChanged: apply()
    onAutoChanged: apply()
    onProfileChanged: firmwareRead.restart()
    function apply() { if (ready && available && auto && PowerProfiles.profile !== wanted) set(wanted); }

    function pick(p: int) { Config.power.auto = false; set(p); }
    function setAuto() { Config.power.auto = true; apply(); }
    function next() { const i = choices.indexOf(profile); pick(choices[(i + 1) % choices.length]); }

    property int asked: -1
    function set(p: int) {
        if (!available || choices.indexOf(p) < 0) return;
        asked = p; PowerProfiles.profile = p; check.restart();
    }
    Timer {
        id: check
        interval: 1500
        onTriggered: {
            if (root.asked >= 0 && root.profile !== root.asked)
                Quickshell.execDetached(["notify-send", "-a", "Power", "-i", "dialog-warning", "Power profile didn't change",
                    root.names[root.asked] + " was asked for, but the computer stayed on " + root.names[root.profile]
                    + (root.degraded ? " (" + root.degraded + ")" : "") + "."]);
            root.asked = -1;
        }
    }

    // Is there a power profiles service? Asked once at start, again if it fails (it may start late)
    Process {
        id: probe
        running: true
        // busctl on systemd systems, gdbus (GLib) elsewhere
        command: ["sh", "-c", "for d in org.freedesktop.UPower.PowerProfiles net.hadess.PowerProfiles; do "
            + "busctl --system status $d >/dev/null 2>&1 && exit 0; "
            + "gdbus introspect --system --dest $d --object-path /$(echo $d | tr . /) >/dev/null 2>&1 && exit 0; done; exit 1"]
        onExited: code => { root.available = code === 0; if (code !== 0) retry.start(); }
    }
    Timer { id: retry; interval: 30000; onTriggered: probe.running = true }

    // The firmware's own mode (sysfs has no change events: read again after each change)
    FileView { id: firmwareFile; path: "/sys/firmware/acpi/platform_profile"; printErrors: false }
    Timer { id: firmwareRead; interval: 500; onTriggered: firmwareFile.reload() }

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
