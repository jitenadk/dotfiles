import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.components
import qs.config
import qs.services

// Every key Hyprland has, with what it does (the text after each bind in hypr/*.lua).
// Read live, so it is always right. Type to search.
Item {
    id: root
    property var rows: []           // [{ what, combos: [[keys]] }]
    property int unnamed: 0         // keys without a description (from another setup)

    Process {
        running: true
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector { onStreamFinished: root.read(text) }
    }
    readonly property var names: ({
        "mouse:272": "Left drag", "mouse:273": "Right drag", "mouse_down": "Scroll ↓", "mouse_up": "Scroll ↑",
        Return: "Enter", Slash: "/", Period: ".", Comma: ",", Minus: "-", Equal: "=", Backslash: "\\", Space: "Space",
        Page_Down: "PgDn", Page_Up: "PgUp", Escape: "Esc", Print: "PrtSc", Delete: "Del", Backspace: "⌫", TAB: "Tab", Tab: "Tab",
        left: "←", right: "→", up: "↑", down: "↓", Left: "←", Right: "→", Up: "↑", Down: "↓"
    })
    function keyName(k) {
        if (names[k]) return names[k];
        if (k.startsWith("XF86")) return k.slice(4).replace("Audio", "").replace("MonBrightness", "Brightness ").replace("Raise", "+").replace("Lower", "-");
        return k.length === 1 ? k.toUpperCase() : k;
    }
    function read(json) {
        let all;
        try { all = JSON.parse(json); } catch (e) { return; }
        const rows = [], byWhat = new Map();
        let unnamed = 0;
        for (const b of all) {
            if (b.submap) continue;
            if (!b.description) { unnamed++; continue; }
            const m = b.modmask, keys = [];
            if (m & 64) keys.push("Super");
            if (m & 4) keys.push("Ctrl");
            if (m & 8) keys.push("Alt");
            if (m & 1) keys.push("Shift");
            let what = b.description, key = keyName(b.key);
            // Workspace keys 1 to 0 become one line
            if (/^\d$/.test(b.key) && /\d+/.test(what)) { what = what.replace(/\d+/, "1 to 10"); key = "1…0"; }
            keys.push(key);
            if (!byWhat.has(what)) { const r = { what, combos: [] }; byWhat.set(what, r); rows.push(r); }
            const r = byWhat.get(what), id = keys.join("+");
            if (!r.combos.some(c => c.join("+") === id)) r.combos.push(keys);
        }
        root.rows = rows;
        root.unnamed = unnamed;
    }
    readonly property string term: search.text.trim().toLowerCase()
    readonly property var shown: rows.filter(r => !term || r.what.toLowerCase().includes(term)
        || r.combos.some(c => c.join(" ").toLowerCase().includes(term)))

    ColumnLayout {
        anchors { fill: parent; margins: 18 }
        spacing: 12
        RowLayout {
            spacing: 12
            Icon { text: "keyboard"; size: 26; color: Theme.accent }
            Label { text: "Keys"; font.pixelSize: Theme.fs + 6; font.weight: Font.DemiBold }
            Shaped {
                Layout.fillWidth: true
                implicitHeight: 38
                radius: Theme.radius
                color: Theme.card
                TextInput {
                    id: search
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    font { family: Config.appearance.font; pixelSize: Theme.fs + 1 }
                    focus: true
                    Component.onCompleted: forceActiveFocus()
                    Keys.onEscapePressed: Panels.close()
                    Label { anchors.fill: parent; visible: !parent.text; text: "Search, like “screenshot” or “super shift”"; color: Theme.subtext; font.pixelSize: Theme.fs + 1 }
                }
            }
        }
        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: root.shown
            cellWidth: width / 2
            cellHeight: 40
            boundsBehavior: Flickable.StopAtBounds
            delegate: Item {
                required property var modelData
                width: grid.cellWidth - 10
                height: grid.cellHeight
                Label {
                    anchors { left: parent.left; right: caps.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    text: modelData.what
                }
                Row {
                    id: caps
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 10
                    Repeater {
                        model: modelData.combos.slice(0, 2)
                        Row {
                            required property var modelData
                            spacing: 3
                            Repeater { model: parent.modelData; Keycap { required property string modelData; text: modelData } }
                        }
                    }
                }
            }
            Label { anchors.centerIn: parent; visible: grid.count === 0; text: root.rows.length ? "No key does that" : "Reading the keys…"; color: Theme.subtext }
        }
        Label {
            Layout.fillWidth: true
            visible: root.unnamed > 0
            text: root.unnamed + " more keys have no description (they come from another setup, or a bind without the text)."
            color: Theme.subtext
            font.pixelSize: Theme.fs - 2
        }
    }
}
