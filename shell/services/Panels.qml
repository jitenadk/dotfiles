pragma Singleton
import Quickshell
import Quickshell.Hyprland

// Which panel is open, and on which screen. Only one is open at a time.
Singleton {
    property string current: ""
    property string screen: ""
    property string query: ""       // what the panel starts with: launcher text, or a page
    property bool barHidden: false
    // The same key again closes it. A key for another mode of the same panel switches to it.
    function toggle(name: string, text = "") {
        if (current === name && query === text) return close();
        open(name, text);
    }
    function open(name: string, text = "") {
        screen = Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name;
        query = text;
        current = name;
    }
    function close() { current = ""; }
}
