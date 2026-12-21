pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Every setting and its default. Values live in settings.json, which is
// reloaded when you save it and written when you use the Settings panel.
// New setting = one new property here, then use it as Config.<group>.<name>.
Singleton {
    id: root
    property alias appearance: data.appearance
    property alias bar: data.bar
    property alias wallpaper: data.wallpaper
    property alias notifications: data.notifications
    property alias apps: data.apps
    property alias session: data.session
    property alias weather: data.weather
    property alias nightLight: data.nightLight
    property alias battery: data.battery

    readonly property bool vertical: bar.position === "left" || bar.position === "right"

    // Paths are saved with ~ so settings.json works on any computer
    readonly property string home: Quickshell.env("HOME")
    function expand(path: string): string { return path.startsWith("~/") ? home + path.slice(1) : path; }
    function shorten(path: string): string { return path.startsWith(home + "/") ? "~" + path.slice(home.length) : path; }

    // Space the bar keeps free on one screen edge (only its own edge)
    function inset(edge: string): int {
        return edge === bar.position ? bar.gap + bar.thickness : 0;
    }

    FileView {
        id: file
        path: Quickshell.shellPath("settings.json")
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()
        onAdapterUpdated: saveTimer.restart()
        onLoadFailed: error => { if (error === FileViewError.FileNotFound) writeAdapter(); }

        JsonAdapter {
            id: data
            property JsonObject appearance: JsonObject {
                property string theme: "mocha"      // a file in themes/, or "wallpaper"
                property string font: "Google Sans Flex"
                property int fontSize: 13
                property int rounding: 16
                property real opacity: 1.0
                property real animationSpeed: 1.0   // 0 = off, 2 = twice as fast
                property bool clock24: true
            }
            property JsonObject bar: JsonObject {
                property string position: "top"     // top, bottom, left, right
                property int thickness: 40          // how tall the islands are
                property int gap: 8                 // space between the islands and the screen edge
                property int workspaces: 5
                // Each list is one island. Names are files in widgets/
                property list<string> start: ["Launcher", "Workspaces", "ActiveWindow"]
                property list<string> center: ["Clock", "Media"]
                property list<string> end: ["Tray", "Recording", "SysMon", "Status", "Session"]
            }
            property JsonObject wallpaper: JsonObject {
                property bool enabled: true
                property string path: ""
                property string folder: "~/Pictures/Wallpapers"
                property bool clock: true           // a clock on the desktop
            }
            property JsonObject notifications: JsonObject {
                property bool doNotDisturb: false
                property int timeout: 5000
            }
            property JsonObject apps: JsonObject {
                property string terminal: "foot"
            }
            property JsonObject weather: JsonObject {
                property string city: ""            // empty = no weather
                property string units: "celsius"    // or fahrenheit
            }
            property JsonObject nightLight: JsonObject {
                property bool enabled: false
                property int temperature: 4000      // lower is warmer
            }
            property JsonObject battery: JsonObject {
                property bool warnings: true
                property list<int> warnAt: [20, 10, 5]
            }
            property JsonObject session: JsonObject {
                property string logout: "uwsm stop"
                property string suspend: "systemctl suspend"
                property string reboot: "systemctl reboot"
                property string shutdown: "systemctl poweroff"
            }
        }
    }
    // Wait for a slider to settle before writing
    Timer { id: saveTimer; interval: 250; onTriggered: file.writeAdapter() }
}
