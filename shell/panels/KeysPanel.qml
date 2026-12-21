import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.components
import qs.config
import qs.services

// Every key Hyprland has, with what it does, under headings. Read live, so it is always right.
// The text comes from hypr/keybinds.lua and hypr/shellbinds.lua as "Heading · text";
// a ★ (a * in the Lua file) also lists the key under "Most used" at the top. Type to search.
Item {
    id: root
    property var groups: []         // [{ name, rows: [{ what, star, combos: [[keys]] }] }]
    property int unnamed: 0         // keys without a description (from another setup)

    Process {
        running: true
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector { onStreamFinished: root.read(text) }
    }
    readonly property var names: ({
        "mouse:272": "Left drag", "mouse:273": "Right drag", "mouse_down": "Scroll ↓", "mouse_up": "Scroll ↑",
        Return: "Enter", Slash: "/", Period: ".", Comma: ",", Minus: "-", Equal: "=", Backslash: "\\", Space: "Space",
        bracketleft: "[", bracketright: "]",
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
        const groups = [], byGroup = new Map(), byWhat = new Map();
        const top = { name: "Most used", rows: [] };
        let unnamed = 0;
        for (const b of all) {
            if (b.submap) continue;
            if (!b.description) { unnamed++; continue; }
            const m = b.modmask, keys = [];
            if (m & 64) keys.push("Super");
            if (m & 4) keys.push("Ctrl");
            if (m & 8) keys.push("Alt");
            if (m & 1) keys.push("Shift");
            // "Heading · ★ text" (keys from elsewhere may have no heading)
            const at = b.description.indexOf(" · ");
            const group = at > 0 ? b.description.slice(0, at) : "Other";
            let what = at > 0 ? b.description.slice(at + 3) : b.description;
            const star = what.startsWith("★ ");
            if (star) what = what.slice(2);
            let key = keyName(b.key);
            // Workspace keys 1 to 0 become one line
            if (/^\d$/.test(b.key) && /\d+/.test(what)) { what = what.replace(/\d+/, "1 to 10"); key = "1…0"; }
            keys.push(key);
            if (!byGroup.has(group)) { const g = { name: group, rows: [] }; byGroup.set(group, g); groups.push(g); }
            const id = group + "|" + what;
            if (!byWhat.has(id)) {
                const r = { what, star: false, combos: [] };
                byWhat.set(id, r);
                byGroup.get(group).rows.push(r);
            }
            const r = byWhat.get(id), combo = keys.join("+");
            if (star && !r.star) { r.star = true; top.rows.push(r); }
            if (!r.combos.some(c => c.join("+") === combo)) r.combos.push(keys);
        }
        root.groups = top.rows.length ? [top].concat(groups) : groups;
        root.unnamed = unnamed;
    }
    readonly property string term: search.text.trim().toLowerCase()
    function matches(r) {
        return !term || r.what.toLowerCase().includes(term) || r.combos.some(c => c.join(" ").toLowerCase().includes(term));
    }
    // While searching, skip "Most used" so nothing shows twice
    readonly property var shown: groups.filter(g => !(term && g.name === "Most used"))
        .map(g => ({ name: g.name, rows: term && g.name.toLowerCase().includes(term) ? g.rows : g.rows.filter(r => matches(r)) }))
        .filter(g => g.rows.length)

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
        Flickable {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentHeight: sections.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: sections
                width: list.width
                spacing: 14
                Repeater {
                    model: root.shown
                    Column {
                        id: section
                        required property var modelData
                        width: sections.width
                        spacing: 2
                        Label {
                            text: section.modelData.name
                            color: Theme.accent
                            font.bold: true
                            bottomPadding: 4
                        }
                        Grid {
                            width: parent.width
                            columns: 2
                            columnSpacing: 24
                            Repeater {
                                model: section.modelData.rows
                                Item {
                                    required property var modelData
                                    width: (sections.width - 24) / 2
                                    height: 36
                                    Label {
                                        anchors { left: parent.left; right: caps.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                        text: modelData.what
                                        elide: Text.ElideRight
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
                            }
                        }
                    }
                }
            }
            Label { anchors.centerIn: parent; visible: root.shown.length === 0; text: root.groups.length ? "No key does that" : "Reading the keys…"; color: Theme.subtext }
        }
        Label {
            Layout.fillWidth: true
            visible: root.unnamed > 0
            text: (root.unnamed === 1 ? "1 more key has" : root.unnamed + " more keys have") + " no text: they come from another setup, or a bind without it. Settings > Keys can load ours over them."
            color: Theme.subtext
            font.pixelSize: Theme.fs - 2
        }
    }
}
