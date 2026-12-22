pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Quick settings that aren't saved: keep awake, game mode, recording.
// And the night light (its settings are saved, in Config.nightLight)
Singleton {
    id: root
    property bool keepAwake: false      // used by the IdleInhibitor in ShellWindow
    property bool gameMode: false
    property bool recording: false

    // Game mode: everything for the game. Off puts it all back.
    //  - Hyprland: no animations, blur, shadows, rounding or gaps; full-screen games skip the
    //    compositor (direct scanout). Off reloads Hyprland's config.
    //  - The shell: no animations, no system polling, do not disturb (gameMode.quiet), keep awake.
    //  - Power: the performance profile (gameMode.performance, with power.auto on).
    //  - Programs in gameMode.pause are stopped, and carry on after.
    //  - gamemode (Feral), when installed, is asked for: it sets the CPU, GPU and I/O for games.
    //    And a game that asks gamemode itself (gamemoderun, Steam, Lutris, Heroic) turns game
    //    mode on, and off again when it quits (gameMode.auto).
    property var before: null           // what to put back
    onGameModeChanged: {
        Config.gaming = gameMode;
        const names = [...Config.gameMode.pause];
        if (gameMode) {
            before = { quiet: Config.notifications.doNotDisturb, awake: keepAwake };
            if (Config.gameMode.quiet) Config.notifications.doNotDisturb = true;
            keepAwake = true;
            Quickshell.execDetached(["hyprctl", "eval", "hl.config({ animations = { enabled = false }, "
                + "decoration = { blur = { enabled = false }, shadow = { enabled = false }, rounding = 0, dim_inactive = false }, "
                + "render = { direct_scanout = 1 } })"]);     // gaps: services/Gaps.qml
            if (names.length) Quickshell.execDetached(["pkill", "-STOP", "-u", Quickshell.env("USER"), "-x", names.join("|")]);
        } else {
            autoOn = false;
            offAt = Date.now();
            if (before) { Config.notifications.doNotDisturb = before.quiet; keepAwake = before.awake; }
            before = null;
            Quickshell.execDetached(["hyprctl", "reload"]);
            if (names.length) Quickshell.execDetached(["pkill", "-CONT", "-u", Quickshell.env("USER"), "-x", names.join("|")]);
        }
    }

    // ---- gamemode
    property bool hasGamemode: false
    Process {
        running: true
        command: ["sh", "-c", "command -v gamemoded"]
        onExited: code => root.hasGamemode = code === 0
    }
    // Our own request: held while game mode is on, dropped when it goes off
    Process {
        id: hold
        running: root.gameMode && root.hasGamemode
        command: ["gamemoded", "-r"]
    }
    // Every 5 s: how many programs have asked gamemode, not counting ours
    property bool autoOn: false         // game mode was turned on by a game, so turn it off after
    property int quiet: 0               // readings in a row with no game
    // gamemode takes a few seconds to drop our own request after game mode goes off: until then
    // it still counts one, which must not look like a game
    property real offAt: 0
    Timer {
        interval: 5000; repeat: true
        running: root.hasGamemode && Config.gameMode.auto
        onTriggered: count.running = true
    }
    Process {
        id: count
        command: ["gdbus", "call", "--session", "--dest", "com.feralinteractive.GameMode", "--object-path", "/com/feralinteractive/GameMode",
            "--method", "org.freedesktop.DBus.Properties.Get", "com.feralinteractive.GameMode", "ClientCount"]
        stdout: StdioCollector {
            onStreamFinished: {
                const n = parseInt((text.match(/\d+/) ?? ["0"])[0]);
                const games = n - (hold.running ? 1 : 0);
                if (games > 0 && !root.gameMode && Date.now() - root.offAt > 15000) { root.autoOn = true; root.gameMode = true; }
                root.quiet = games > 0 ? 0 : root.quiet + 1;
                if (root.autoOn && root.quiet >= 2) root.gameMode = false;   // 10 s with no game
            }
        }
    }

    // Night light. One hyprsunset runs for the whole session, and the shell tells it the
    // warmth over hyprctl, so the screen eases between levels instead of jumping.
    // Off = the identity matrix (no change). A hyprsunset that is already running is reused.
    readonly property int warmth: Config.nightLight.enabled ? Config.nightLight.temperature : 6500
    property real shownWarmth: 6500
    Behavior on shownWarmth { NumberAnimation { duration: Theme.dur(Config.nightLight.fade); easing.type: Easing.InOutQuad } }
    onWarmthChanged: if (sunsetReady) shownWarmth = warmth
    property bool sunsetReady: false
    property int sentWarmth: -1
    Process {      // is one already running?
        running: true
        command: ["hyprctl", "hyprsunset", "temperature"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (/^\s*\d+/.test(text)) { root.sunsetReady = true; root.shownWarmth = parseInt(text); root.shownWarmth = root.warmth; }
                else sunset.running = true;
            }
        }
    }
    Process {
        id: sunset
        command: ["hyprsunset", "-i"]
        onStarted: wake.start()
    }
    Timer { id: wake; interval: 400; onTriggered: { root.sunsetReady = true; root.shownWarmth = root.warmth; } }
    // Every 40 ms, send the eased value if it moved. One line at a time, in order.
    Timer {
        interval: 40; repeat: true
        running: root.sunsetReady && Math.round(root.shownWarmth / 25) * 25 !== root.sentWarmth
        onTriggered: {
            const t = Math.round(root.shownWarmth / 25) * 25;
            root.sentWarmth = t;
            sender.write((t >= 6500 ? "identity" : "temperature " + t) + "\n");
        }
    }
    Process {
        id: sender
        running: root.sunsetReady
        stdinEnabled: true
        command: ["sh", "-c", "while read -r a b; do hyprctl -q hyprsunset $a $b; done"]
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
