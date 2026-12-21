pragma Singleton
import QtQuick
import Quickshell
import qs.config

// The focus timer: counts down, then sends a notification. Kept while the shell runs.
Singleton {
    id: root
    property int length: Config.timer.minutes * 60   // seconds, of the current run
    property real endsAt: 0                          // ms since epoch, while running
    property int pausedLeft: -1                      // seconds left while paused, -1 = not paused
    property int left: length                        // seconds left
    readonly property bool running: endsAt > 0
    readonly property bool paused: pausedLeft >= 0
    readonly property bool active: running || paused
    readonly property real progress: length > 0 ? 1 - left / length : 0
    readonly property string text: {
        const m = Math.floor(left / 60), s = left % 60;
        return (m >= 60 ? Math.floor(m / 60) + ":" + String(m % 60).padStart(2, "0") : m) + ":" + String(s).padStart(2, "0");
    }

    function start(minutes = 0) {
        if (minutes > 0) length = minutes * 60;
        pausedLeft = -1;
        left = length;
        endsAt = Date.now() + length * 1000;
    }
    function pause() { if (running) { pausedLeft = left; endsAt = 0; } }
    function resume() { if (paused) { endsAt = Date.now() + pausedLeft * 1000; pausedLeft = -1; } }
    function toggle() { running ? pause() : paused ? resume() : start(); }
    function reset() { endsAt = 0; pausedLeft = -1; left = length; }
    function add(minutes: int) {
        if (running) endsAt += minutes * 60000;
        else if (paused) pausedLeft = Math.max(0, pausedLeft + minutes * 60);
        length = Math.max(60, length + minutes * 60);
        if (!active) left = length;
        tick();
    }
    function tick() {
        if (running) left = Math.max(0, Math.round((endsAt - Date.now()) / 1000));
        else if (paused) left = pausedLeft;
        if (running && left === 0) {
            endsAt = 0;
            Quickshell.execDetached(["notify-send", "-a", "Focus timer", "-i", "alarm", "Time's up", Math.round(length / 60) + " minutes are over."]);
            left = length;
        }
    }
    Timer { interval: 250; repeat: true; running: root.running; onTriggered: root.tick() }
    onLengthChanged: if (!active) left = length
}
