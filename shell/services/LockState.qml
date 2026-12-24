pragma Singleton
import Quickshell

// Whether the screen is locked. Set locked = true to lock; panels/Lock.qml does the rest.
// It survives a shell restart (PersistentProperties), so a restart while locked hands the lock
// straight to the new lock screen instead of leaving Hyprland's "lock screen died" screen.
Singleton {
    PersistentProperties {
        id: keep
        reloadableId: "lockState"
        property bool locked: false
    }
    property alias locked: keep.locked
    // The lock screen is really on screen (the compositor said so). Set by panels/Lock.qml.
    property bool secure: false
}
