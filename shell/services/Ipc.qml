import Quickshell
import Quickshell.Io
import qs.config
import qs.services

// Commands for the terminal, scripts and keybinds: qs -p ~/dotfiles/shell ipc call <target> <function>
// List them all: qs -p ~/dotfiles/shell ipc show
Scope {
    IpcHandler {
        target: "panel"
        function toggle(name: string): void { Panels.toggle(name); }
        function open(name: string, text: string): void { Panels.toggle(name, text); }
        function close(): void { Panels.close(); }
    }
    IpcHandler {
        target: "brightness"
        function up(): void { Brightness.up(); }
        function down(): void { Brightness.down(); }
        function set(percent: int): void { Brightness.set(percent / 100); }
    }
    IpcHandler {
        target: "volume"
        function up(): void { Audio.up(); }
        function down(): void { Audio.down(); }
        function set(percent: int): void { Audio.setVolume(percent / 100); }
        function mute(): void { Audio.toggleMute(); }
        function mic(): void { Audio.toggleMic(); }
    }
    IpcHandler {
        target: "toggle"
        function nightLight(): void { Config.nightLight.enabled = !Config.nightLight.enabled; }
        function keepAwake(): void { Toggles.keepAwake = !Toggles.keepAwake; }
        function gameMode(): void { Toggles.gameMode = !Toggles.gameMode; }
        function quiet(): void { Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb; }
    }
    IpcHandler {
        target: "wallpaper"
        function pick(): void { Panels.toggle("wallpapers"); }
        function next(): void { Wallpapers.next(); }
        function previous(): void { Wallpapers.previous(); }
        function random(): void { Wallpapers.random(); }
        function set(path: string): void { Wallpapers.set(path); }
        function get(): string { return Config.wallpaper.path; }
    }
    // The to-do list: ipc call todo add "Buy milk" / list / done 2 / clearDone
    IpcHandler {
        target: "todo"
        function add(text: string): void { Todo.add(text); }
        function list(): string { return Todo.list(); }
        function done(n: int): void { Todo.toggle(n - 1); }     // tick or untick the nth (from 1)
        function clearDone(): void { Todo.clearDone(); }
    }
    IpcHandler {
        target: "shell"
        // A hard reload starts everything fresh. While locked, a soft one, which hands the
        // lock screen over to the new shell (a hard one would drop the lock and leave Hyprland's
        // "lock screen died" screen).
        function restart(): void { Quickshell.reload(!LockState.locked); }
    }
    IpcHandler {
        target: "bluetooth"
        function toggle(): void { Net.toggleBluetooth(); }
        function isOn(): bool { return Net.bluetooth; }
    }
    IpcHandler {
        target: "power"
        function auto(): void { Power.setAuto(); }
        function set(name: string): void { const i = ["saver", "balanced", "performance"].indexOf(name); if (i >= 0) Power.pick(i); }
        // The profiles this computer has, and the firmware's own mode
        function list(): string { return Power.choices.map(p => ["saver", "balanced", "performance"][p]).join(" "); }
        function firmware(): string { return Power.firmware; }
        function get(): string { return Power.name.toLowerCase() + (Power.auto ? " (auto: " + Power.reason + ")" : ""); }
    }
    IpcHandler {
        target: "nightLight"
        function toggle(): void { Config.nightLight.enabled = !Config.nightLight.enabled; }
        function warmth(kelvin: int): void { Config.nightLight.temperature = Math.max(2500, Math.min(6000, kelvin)); Config.nightLight.enabled = true; }
    }
    IpcHandler {
        target: "theme"
        function set(name: string): void { Config.appearance.theme = name; }
    }
    IpcHandler {
        target: "bar"
        function position(edge: string): void {
            if (["left", "right", "top", "bottom"].includes(edge)) Config.bar.position = edge;
        }
        function hide(): void { Panels.barHidden = !Panels.barHidden; }
    }
}
