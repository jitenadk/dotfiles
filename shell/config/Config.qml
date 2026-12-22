pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Every setting and its default. Your values live in ~/.config/myshell/settings.json (outside the
// repo, so they stay on this computer), which is reloaded when you save it and written when you use
// the Settings panel. A setting missing from it takes the default below.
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
    property alias hover: data.hover
    property alias sidebar: data.sidebar
    property alias launcher: data.launcher
    property alias desktop: data.desktop
    property alias idle: data.idle
    property alias timer: data.timer
    property alias controls: data.controls
    property alias keys: data.keys
    property alias power: data.power
    property alias gameMode: data.gameMode

    // Not saved: true while game mode is on (Toggles.gameMode). Theme turns animations off for it.
    property bool gaming: false

    readonly property bool vertical: bar.position === "left" || bar.position === "right"

    // Paths are saved with ~ so settings.json works on any computer
    readonly property string home: Quickshell.env("HOME")
    function expand(path: string): string { return path.startsWith("~/") ? home + path.slice(1) : path; }
    function shorten(path: string): string { return path.startsWith(home + "/") ? "~" + path.slice(home.length) : path; }

    // Space the bar keeps free on one screen edge (only its own edge)
    function inset(edge: string): int {
        return edge === bar.position ? bar.gap + bar.thickness : 0;
    }

    // Where your settings live. MYSHELL_CONFIG moves it (the tests use that).
    readonly property string dir: Quickshell.env("MYSHELL_CONFIG") || (Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/myshell"
    readonly property string settingsFile: dir + "/settings.json"
    // The first time: make the folder, and move over a settings.json from inside the repo
    // (where older versions kept it), so nothing you set is lost.
    Process {
        id: firstRun
        command: ["sh", "-c", 'mkdir -p "$1" && if [ -f "$2" ]; then mv "$2" "$1/settings.json" && echo moved; fi',
            "sh", root.dir, Quickshell.shellPath("settings.json")]
        stdout: StdioCollector { onStreamFinished: text.trim() === "moved" ? file.reload() : file.writeAdapter() }
    }
    FileView {
        id: file
        path: root.settingsFile
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()
        onAdapterUpdated: saveTimer.restart()
        onLoadFailed: error => { if (error === FileViewError.FileNotFound) firstRun.running = true; }

        JsonAdapter {
            id: data
            property JsonObject appearance: JsonObject {
                property string theme: "mocha"      // a file in themes/, or "wallpaper"
                property string font: "Google Sans Flex"  // any installed font
                property int fontSize: 13           // pixels; everything else scales from it
                property int rounding: 16           // corner radius of islands, panels and buttons
                property real opacity: 1.0          // glass thickness, 0.5 (clear) to 1.3 (solid)
                property real animationSpeed: 1.0   // 0 = off, 2 = twice as fast
                property bool clock24: true         // false = 3:04 PM
                property string shape: "leaf"       // leaf (two round corners, two tight), round, square
                property string motion: "bouncy"    // bouncy (springs past and settles) or calm
                property bool shadows: true         // soft shadows under islands and panels
                property real dim: 0.25             // how much big panels darken the screen, 0 to 0.6
                property bool borders: true         // window borders take the theme's accent
            }
            property JsonObject bar: JsonObject {
                property string position: "top"     // top, bottom, left, right
                property int thickness: 40          // how tall the islands are
                property int gap: 8                 // space between the islands and the screen edge
                property int workspaces: 5          // dots shown at once (1-5, then 6-10...)
                property string workspaceStyle: "dots"  // dots or numbers
                property bool showDate: true        // the date next to the bar's clock
                property bool seconds: false        // seconds on the bar's clock
                // Each list is one island. Names are files in widgets/
                property list<string> start: ["Launcher", "Workspaces", "ActiveWindow"]   // first island
                property list<string> center: ["Clock", "Media"]   // middle island
                property list<string> end: ["Tray", "Recording", "Timer", "SysMon", "Status", "Sidebar", "Session"]   // last island
            }
            property JsonObject wallpaper: JsonObject {
                property bool enabled: true         // draw the wallpaper (off: another program draws it)
                property string path: ""            // the picture now
                property string folder: "~/Pictures/Wallpapers" // where next/random wallpaper picks from
                property bool clock: true           // a clock on the desktop
                property string transition: "grow"  // how a new one comes in: grow (a circle from the middle), fade, slide
            }
            property JsonObject notifications: JsonObject {
                property bool doNotDisturb: false   // no popups (they still go to the inbox)
                property int timeout: 5000          // ms a popup stays
                property string position: "top-right"  // top-right, top-left, bottom-right, bottom-left
                property int max: 4                 // popups shown at once
            }
            property JsonObject apps: JsonObject {
                property string terminal: "foot"    // for apps that run in a terminal
            }
            property JsonObject weather: JsonObject {
                property string city: ""            // empty = no weather
                property string units: "celsius"    // or fahrenheit
            }
            property JsonObject nightLight: JsonObject {
                property bool enabled: false        // warm screen colours
                property int temperature: 4000      // kelvin, 2500 to 6000; lower is warmer
                property int fade: 800              // ms to ease from one warmth to the next
            }
            property JsonObject battery: JsonObject {
                property bool warnings: true        // a notification when the battery runs low
                property list<int> warnAt: [20, 10, 5]  // percent levels that warn
            }
            property JsonObject hover: JsonObject {
                property bool enabled: true         // details when you point at a bar widget
                property int delay: 350             // ms before it shows
            }
            property JsonObject sidebar: JsonObject {
                property string side: "right"       // left or right
                property int width: 420             // pixels
            }
            property JsonObject launcher: JsonObject {
                property int width: 660             // pixels
                property int height: 540            // pixels
                property bool hints: true           // the symbol chips at the bottom
            }
            property JsonObject desktop: JsonObject {
                property string clockPosition: "bottom-left"  // bottom-left, bottom-right, top-left, center
                property int clockSize: 150         // pixels, the size of the digits
                property real dim: 0                // darkens the wallpaper, 0 to 0.7
                property bool details: true         // weather and music under the clock
            }
            property JsonObject idle: JsonObject {
                property int lockAfter: 0           // minutes, 0 = never
                property int screenOffAfter: 0      // minutes, 0 = never
            }
            property JsonObject timer: JsonObject {
                property int minutes: 25            // focus timer length
            }
            property JsonObject controls: JsonObject {
                property int volumeStep: 5          // percent per key press or scroll
                property int brightnessStep: 5      // percent per key press or scroll
                property bool osd: true             // show the level in the middle island when it changes
            }
            property JsonObject power: JsonObject {
                property bool auto: true            // pick the power profile by itself (services/Power.qml)
                property int lowAt: 20              // percent: at or below this on battery, always saver
                property int busyAt: 75             // percent CPU that counts as busy (plugged in: performance)
                property int busyFor: 20            // seconds it must stay busy first
            }
            property JsonObject gameMode: JsonObject {
                property bool quiet: true           // do not disturb while it's on
                property bool performance: true     // the performance power profile (when auto is on)
                property bool auto: true            // turn on by itself while a game asks gamemode (gamemoderun, Steam...)
                // Programs to pause (stop) while it's on, then carry on after. Only your own.
                property list<string> pause: ["baloo_file", "baloo_file_extractor", "localsearch-3", "tracker-miner-fs-3"]
            }
            property JsonObject keys: JsonObject {
                // Load every key in hypr/keybinds.lua, not only the shell's (hypr/shellbinds.lua).
                // Matters while Hyprland runs another setup's config, like Caelestia's.
                property bool all: true
            }
            property JsonObject session: JsonObject {
                // Commands the power menu runs
                property string logout: "uwsm stop"            // log out
                property string suspend: "systemctl suspend"   // sleep
                property string reboot: "systemctl reboot"     // restart
                property string shutdown: "systemctl poweroff"  // shut down
            }
        }
    }
    // Wait for a slider to settle before writing
    Timer { id: saveTimer; interval: 250; onTriggered: file.writeAdapter() }
}
