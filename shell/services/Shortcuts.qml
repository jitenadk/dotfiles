import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.config
import qs.services

// What Hyprland keybinds can trigger: hl.dsp.global("myshell:<name>").
// The keys themselves are in hypr/shellbinds.lua (and hypr/keybinds.lua for the rest).
Scope {
    component Key: GlobalShortcut { appid: "myshell" }

    Key { name: "launcher"; onPressed: Panels.toggle("launcher") }
    Key { name: "commands"; onPressed: Panels.toggle("launcher", "/") }
    Key { name: "clipboard"; onPressed: Panels.toggle("launcher", ";") }
    Key { name: "emoji"; onPressed: Panels.toggle("launcher", ":") }
    Key { name: "windows"; onPressed: Panels.toggle("launcher", "#") }
    Key { name: "dashboard"; onPressed: Panels.toggle("dashboard") }
    Key { name: "control"; onPressed: Panels.toggle("control") }
    Key { name: "notifications"; onPressed: Panels.toggle("sidebar", "inbox") }
    Key { name: "sidebar"; onPressed: Panels.toggle("sidebar") }
    Key { name: "keys"; onPressed: Panels.toggle("keys") }
    Key { name: "settings"; onPressed: Panels.toggle("settings") }
    Key { name: "session"; onPressed: Panels.toggle("session") }
    Key { name: "bar"; onPressed: Panels.barHidden = !Panels.barHidden }
    Key { name: "quiet"; onPressed: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb }
    Key { name: "wallpapers"; onPressed: Panels.toggle("wallpapers") }
    Key { name: "wallpaperNext"; onPressed: Wallpapers.next() }
    Key { name: "wallpaperRandom"; onPressed: Wallpapers.random() }
    Key { name: "focusTimer"; onPressed: Focus.toggle() }
    Key { name: "clearNotifications"; onPressed: Notifs.clear() }
    Key { name: "volumeUp"; onPressed: Audio.up() }
    Key { name: "volumeDown"; onPressed: Audio.down() }
    Key { name: "brightnessUp"; onPressed: Brightness.up() }
    Key { name: "brightnessDown"; onPressed: Brightness.down() }
    Key { name: "mediaToggle"; onPressed: Player.active?.togglePlaying() }
    Key { name: "mediaNext"; onPressed: Player.active?.next() }
    Key { name: "mediaPrevious"; onPressed: Player.active?.previous() }
    Key { name: "mediaStop"; onPressed: Player.active?.stop() }

    // Make sure the keys are there. Inside another setup's Hyprland (trying the shell
    // beside Caelestia), every config reload brings that setup's keys back, so load
    // ours again after each one. In our own config this changes nothing.
    // Settings > Keys picks every key (keybinds.lua) or only the shell's (shellbinds.lua).
    readonly property string binds: Quickshell.shellPath(Config.keys.all ? "../hypr/keybinds.lua" : "../hypr/shellbinds.lua")
    onBindsChanged: again.restart()
    Process {
        id: load
        command: ["hyprctl", "eval", `dofile("${binds}")`]
        // A config without Lua can't load them; that only matters if it's ours, which loads them itself
        stdout: StdioCollector { onStreamFinished: if (text.trim() !== "ok" && Hyprland.usingLua) console.warn("Couldn't load the shell's keys:", text.trim()) }
    }
    Timer { id: again; interval: 300; running: true; onTriggered: { load.running = false; load.running = true; } }
    Connections {
        target: Hyprland
        function onRawEvent(event) { if (event.name === "configreloaded" && Hyprland.usingLua) again.restart(); }
    }
}
