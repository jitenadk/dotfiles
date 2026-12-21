import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pam
import qs.config
import qs.services

// The lock screen. One surface per monitor; they share one password check.
Scope {
    id: root
    property string password: ""
    property string message: ""
    property int fails: 0           // the surfaces shake when this goes up
    readonly property bool checking: pam.active

    function lock() { LockState.locked = true; }
    function submit() {
        if (!password || pam.active) return;
        message = "";
        pam.start();
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.lock(); }
        function isLocked(): bool { return LockState.locked; }
    }
    GlobalShortcut { appid: "myshell"; name: "lock"; onPressed: root.lock() }

    PamContext {
        id: pam
        configDirectory: Quickshell.shellPath("pam")
        config: "lock"
        onResponseRequiredChanged: if (responseRequired) respond(root.password)
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success) {
                root.fails = 0;
                LockState.locked = false;
            } else {
                root.message = result === PamResult.MaxTries ? "Too many tries. Wait a bit, then try again." : "Wrong password";
                root.fails++;
            }
        }
        onError: e => { root.password = ""; root.message = "Couldn't check the password"; root.fails++; }
    }

    WlSessionLock {
        locked: LockState.locked
        WlSessionLockSurface {
            color: "black"
            LockSurface { anchors.fill: parent; lock: root }
        }
    }
}
