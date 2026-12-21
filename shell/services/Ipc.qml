import Quickshell
import Quickshell.Io
import qs.config
import qs.services

// Commands for keybinds: qs -p ~/dotfiles/shell ipc call <target> <function>
Scope {
    IpcHandler {
        target: "panel"
        function toggle(name: string): void { Panels.toggle(name); }
        function open(name: string, text: string): void { Panels.toggle(name, text); }
        function close(): void { Panels.close(); }
    }
    IpcHandler {
        target: "brightness"
        function up(): void { Brightness.set(Brightness.value + 0.05); }
        function down(): void { Brightness.set(Brightness.value - 0.05); }
    }
    IpcHandler {
        target: "toggle"
        function nightLight(): void { Config.nightLight.enabled = !Config.nightLight.enabled; }
        function keepAwake(): void { Toggles.keepAwake = !Toggles.keepAwake; }
        function gameMode(): void { Toggles.gameMode = !Toggles.gameMode; }
        function quiet(): void { Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb; }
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
    }
}
