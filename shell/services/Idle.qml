import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services

// Lock and turn the screen off after a while without input (Settings > System).
// Keep awake, and apps playing video, hold both off.
Scope {
    IdleMonitor {
        enabled: Config.idle.lockAfter > 0
        timeout: Config.idle.lockAfter * 60
        onIsIdleChanged: if (isIdle) LockState.locked = true
    }
    IdleMonitor {
        enabled: Config.idle.screenOffAfter > 0
        timeout: Config.idle.screenOffAfter * 60
        onIsIdleChanged: Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.dpms({ action = "${isIdle ? "off" : "on"}" })` : `dpms ${isIdle ? "off" : "on"}`)
    }
}
