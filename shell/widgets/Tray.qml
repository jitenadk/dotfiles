import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.components
import qs.config

// Icons of running apps (the system tray). Click to open the app, right click for its menu.
Pill {
    id: root
    readonly property bool shown: SystemTray.items.values.length > 0
    padding: 8
    spacing: 8
    Repeater {
        model: SystemTray.items
        IconImage {
            id: entry
            required property var modelData
            implicitSize: 18
            source: modelData.icon
            HoverTip { text: entry.modelData.tooltipTitle || entry.modelData.title || entry.modelData.id }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: e => {
                    if (e.button === Qt.LeftButton && !entry.modelData.onlyMenu) return entry.modelData.activate();
                    if (!entry.modelData.hasMenu) return;
                    const p = entry.mapToItem(null, entry.width, entry.height);
                    entry.modelData.display(entry.QsWindow.window, p.x, p.y);
                }
            }
        }
    }
}
