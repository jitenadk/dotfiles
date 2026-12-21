pragma Singleton
import Quickshell

// Whether the screen is locked. Set locked = true to lock; panels/Lock.qml does the rest.
Singleton {
    property bool locked: false
}
