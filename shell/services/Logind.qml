pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.services

// Locks the screen before the computer sleeps (lid closed, sleep key, systemctl suspend, the
// power menu), and when something asks the session to lock (loginctl lock-session). So the
// screen is always locked when the lid opens again, with or without hypridle.
//
// How: the shell holds a "delay" sleep inhibitor (systemd-inhibit, or elogind-inhibit). When
// logind says the computer is about to sleep, the shell locks, waits until the lock screen is
// really on screen, then lets go so the sleep goes on. logind never waits longer than its
// InhibitDelayMaxSec (5 s by default), so this can't keep a computer awake.
// It also tells logind when the session is locked (LockedHint). If the shell restarts or crashes
// while locked, the new one reads that back and locks again at once (Hyprland's
// misc:allow_session_lock_restore lets it take the lock over), so you never get stuck on
// Hyprland's "lock screen died" screen, and the computer is never left open.
Singleton {
    id: root
    property string session: ""        // our session's D-Bus path
    property bool sleeping: false

    // Hold the inhibitor while awake. Closing its stdin lets go (sh's read ends).
    Process {
        id: hold
        running: true
        stdinEnabled: true
        command: ["sh", "-c", "i=$(command -v systemd-inhibit || command -v elogind-inhibit) || exit 0; "
            + "exec \"$i\" --what=sleep --mode=delay --who='Lock screen' --why='Locks the screen before sleeping' sh -c 'read _'"]
    }
    function release() { if (hold.running) hold.stdinEnabled = false; }
    // The hold ended without us letting go (killed?): take it again, unless we're going to sleep
    Connections { target: hold; function onExited() { if (!root.sleeping) regrab.start(); } }
    Timer { id: regrab; interval: 5000; onTriggered: if (!root.sleeping && !hold.running) root.grab() }
    function grab() { hold.stdinEnabled = true; hold.running = true; }

    // logind's signals: PrepareForSleep (true before sleep, false after) and our session's Lock
    Process {
        id: watch
        running: true
        command: ["sh", "-c", "id=${XDG_SESSION_ID:-$(loginctl show-user \"$USER\" -p Display --value 2>/dev/null)}; "
            + "echo \"session $(gdbus call --system --dest org.freedesktop.login1 --object-path /org/freedesktop/login1 "
            + "--method org.freedesktop.login1.Manager.GetSession \"$id\" 2>/dev/null | sed -E \"s/^\\(objectpath '([^']*)'.*/\\1/\")\"; "
            // Was the session locked when the shell (re)started? Then lock again at once.
            + "p=$(loginctl show-session \"$id\" -p LockedHint --value 2>/dev/null); echo \"hint $p\"; "
            + "exec gdbus monitor --system --dest org.freedesktop.login1"]
        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("session ")) { root.session = line.slice(8).trim(); return; }
                // The shell restarted (or crashed) while locked: take the lock back
                if (line.startsWith("hint ")) { if (line.slice(5).trim() === "yes") LockState.locked = true; return; }
                if (line.includes("Manager.PrepareForSleep (true")) root.goingToSleep();
                else if (line.includes("Manager.PrepareForSleep (false")) root.wokeUp();
                else if (line.includes(".Session.Lock ") && root.session && line.startsWith(root.session + ":")) LockState.locked = true;
            }
        }
        // gdbus gone (logind restarted?): watch again in a moment
        onExited: again.start()
    }
    Timer { id: again; interval: 3000; onTriggered: watch.running = true }

    function goingToSleep() {
        sleeping = true;
        LockState.locked = true;
        if (LockState.secure) settle.restart();      // already locked
    }
    // Locked and drawn: let the sleep go on
    Connections {
        target: LockState
        function onSecureChanged() { if (LockState.secure && root.sleeping) settle.restart(); }
        function onLockedChanged() {
            if (root.session) Quickshell.execDetached(["gdbus", "call", "--system", "--dest", "org.freedesktop.login1",
                "--object-path", root.session, "--method", "org.freedesktop.login1.Session.SetLockedHint", LockState.locked ? "true" : "false"]);
        }
    }
    Timer { id: settle; interval: 250; onTriggered: root.release() }   // a frame or two for the lock screen to show
    function wokeUp() {
        sleeping = false;
        grab();
        // Screen back on, in case it was turned off for idling before the sleep
        Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.dpms({ action = "on" })` : "dpms on");
    }
}
