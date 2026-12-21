import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services

// What Hyprland keybinds can trigger: hl.dsp.global("myshell:<name>")
Scope {
    component Key: GlobalShortcut { appid: "myshell" }

    Key { name: "launcher"; onPressed: Panels.toggle("launcher") }
    Key { name: "clipboard"; onPressed: Panels.toggle("launcher", ";") }
    Key { name: "emoji"; onPressed: Panels.toggle("launcher", ":") }
    Key { name: "dashboard"; onPressed: Panels.toggle("dashboard") }
    Key { name: "control"; onPressed: Panels.toggle("control") }
    Key { name: "settings"; onPressed: Panels.toggle("settings") }
    Key { name: "session"; onPressed: Panels.toggle("session") }
    Key { name: "clearNotifications"; onPressed: Notifs.clear() }
    Key { name: "brightnessUp"; onPressed: Brightness.set(Brightness.value + 0.05) }
    Key { name: "brightnessDown"; onPressed: Brightness.set(Brightness.value - 0.05) }
    Key { name: "mediaToggle"; onPressed: Player.active?.togglePlaying() }
    Key { name: "mediaNext"; onPressed: Player.active?.next() }
    Key { name: "mediaPrevious"; onPressed: Player.active?.previous() }
    Key { name: "mediaStop"; onPressed: Player.active?.stop() }
}
