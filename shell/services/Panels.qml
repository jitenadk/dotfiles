pragma Singleton
import Quickshell
import Quickshell.Hyprland

// Which panel is open, and on which screen. Only one is open at a time.
Singleton {
    property string current: ""
    property string screen: ""
    function toggle(name: string) {
        if (current === name) return close();
        screen = Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name;
        current = name;
    }
    function close() { current = ""; }
}
