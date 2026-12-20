//@ pragma UseQApplication
import Quickshell
import qs.config
import qs.services
import qs.panels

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
    Shortcuts {}
}
