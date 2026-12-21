pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.config

// Quick settings that aren't saved: keep awake, game mode, power profile, recording
Singleton {
    id: root
    property bool keepAwake: false      // used by the IdleInhibitor in ShellWindow
    property bool gameMode: false
    property bool recording: false

    onGameModeChanged: Quickshell.execDetached(gameMode
        ? ["hyprctl", "eval", "hl.config({ animations = { enabled = false }, decoration = { blur = { enabled = false }, shadow = { enabled = false } }, general = { gaps_in = 0, gaps_out = 0 } })"]
        : ["hyprctl", "reload"])

    readonly property var profiles: [PowerProfile.PowerSaver, PowerProfile.Balanced]
        .concat(PowerProfiles.hasPerformanceProfile ? [PowerProfile.Performance] : [])
    readonly property string profileName: ["Saver", "Balanced", "Performance"][PowerProfiles.profile] ?? "Balanced"
    readonly property string profileIcon: ["energy_savings_leaf", "balance", "bolt"][PowerProfiles.profile] ?? "balance"
    function nextProfile() {
        const i = profiles.indexOf(PowerProfiles.profile);
        PowerProfiles.profile = profiles[(i + 1) % profiles.length];
    }

    // Night light: hyprsunset runs while it's on
    Process {
        id: sunset
        running: Config.nightLight.enabled
        command: ["hyprsunset", "-t", String(Config.nightLight.temperature)]
    }
    Connections {
        target: Config.nightLight
        function onTemperatureChanged() { if (sunset.running) { sunset.running = false; sunset.running = true; } }
    }

    // Recording: hypr/scripts/record.sh reports start and stop
    readonly property string recorder: Quickshell.shellPath("../hypr/scripts/record.sh")
    function toggleRecording() { Quickshell.execDetached([recorder, "screen"]); }
    IpcHandler {
        target: "recording"
        function started(): void { root.recording = true; }
        function stopped(): void { root.recording = false; }
    }
    Process {
        running: true   // in case a recording was already going when the shell started
        command: ["pgrep", "-f", "^gpu-screen-recorder "]
        onExited: code => root.recording = code === 0
    }
}
