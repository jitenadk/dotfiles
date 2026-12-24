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
        // The system's own login rule in /etc/pam.d, the same one hyprlock uses.
        // (A rule file in this repo can't "include login": PAM would look for login here too.)
        config: "login"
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
        // The check itself broke (not a wrong password). Say how to get out.
        onError: e => {
            console.warn("Lock screen: password check failed:", PamError.toString(e));
            root.password = "";
            root.message = "Couldn't check the password. Press Ctrl+Alt+F3, log in, run: pkill qs";
            root.fails++;
        }
    }

    WlSessionLock {
        id: sessionLock
        locked: LockState.locked
        onSecureStateChanged: LockState.secure = secure
        WlSessionLockSurface {
            color: "black"
            LockSurface { anchors.fill: parent; lock: root }
        }
    }
}
