//@ pragma UseQApplication
import Quickshell
import qs.config
import qs.services
import qs.panels
import qs.cards      // hover cards: the bar widgets load later, so tell Quickshell about the folder here

ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            id: scope
            required property var modelData
            Background { screen: scope.modelData }
            ReservedSpace { screen: scope.modelData }
            ShellWindow { screen: scope.modelData }
        }
    }
    Ipc {}
    Lock {}
    Shortcuts {}
    Idle {}
    // Start these now, so battery warnings, recording state and the automatic power
    // profile work before any panel opens
    readonly property var services: [Battery, Toggles, Power, Gaps, Todo, Logind]
}
