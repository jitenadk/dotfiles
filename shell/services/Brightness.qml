pragma Singleton
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property real value: 1
    property bool available: false
    signal changed()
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
