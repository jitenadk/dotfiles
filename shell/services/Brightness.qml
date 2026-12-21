pragma Singleton
import Quickshell
import Quickshell.Io
import qs.config

// Screen brightness through brightnessctl, and the steps the keys and scrolling use.
Singleton {
    id: root
    property real value: 1
    property bool available: false
    signal changed()
    // One step, as set in Settings > System
    readonly property real step: (Config.controls.brightnessStep || 5) / 100
    function up() { set(value + step); }
    function down() { set(value - step); }
    function set(v: real) {
        value = Math.max(0.01, Math.min(1, v));
        Quickshell.execDetached(["brightnessctl", "-q", "s", Math.round(value * 100) + "%"]);
        changed();
    }
    Process {
        running: true
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                const pct = parseInt(text.split("\n")[0].split(",")[3]);
                if (!isNaN(pct)) { root.value = pct / 100; root.available = true; }
            }
        }
    }
}
