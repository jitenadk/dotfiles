import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Widgets
import Qt.labs.folderlistmodel
import qs.components
import qs.config
import qs.services

// Type to find apps.  "/" the command palette   ";" clipboard   "=" calculator   ":" emoji   "#" open windows   "?" web search
Item {
    id: root
    property var clips: []
    property string answer: ""
    readonly property string query: input.text
    readonly property string mode: ["/", ";", "=", ":", "#", "?"].includes(query[0]) ? query[0] : ""
    readonly property string term: (mode ? query.slice(1) : query).trim().toLowerCase()

    FolderListModel { id: themes; folder: Qt.resolvedUrl("../themes"); nameFilters: ["*.json"]; showDirs: false }
    Process {
        running: true
        command: ["cliphist", "list"]
        stdout: StdioCollector { onStreamFinished: root.clips = text.split("\n").filter(l => l).slice(0, 200) }
    }
    // Loaded the first time emoji mode is used
    FileView { id: emojiFile; path: Qt.resolvedUrl("../data/emoji.tsv"); blockLoading: true; preload: false }
    readonly property var emojis: mode === ":" ? emojiFile.text().split("\n").filter(l => l && l[0] !== "#").map(l => l.split("\t")) : []
    Process { id: calc; stdout: StdioCollector { onStreamFinished: root.answer = text.trim() } }
    Timer {
        id: calcDelay
        interval: 150
        onTriggered: { calc.running = false; calc.command = ["qalc", "-t", "--", root.term]; calc.running = true; }
    }
    onTermChanged: { list.currentIndex = 0; if (mode === "=" && term) calcDelay.restart(); }

    function score(name, other) {
        const n = name.toLowerCase();
        if (n.startsWith(term)) return 3;
        if (n.split(/[\s-]+/).some(w => w.startsWith(term))) return 2;
        return n.includes(term) ? 1 : other.toLowerCase().includes(term) ? 0.5 : 0;
    }
    readonly property var results: {
        if (mode === "=") return term && answer ? [{ name: answer, hint: "Enter to copy", icon: "calculate", run: () => Quickshell.execDetached(["wl-copy", "--", answer]) }] : [];
        if (mode === "#") return Hyprland.toplevels.values.map(w => ({ w, app: w.wayland?.appId ?? w.lastIpcObject?.class ?? "" }))
            .filter(x => !term || (x.w.title + " " + x.app).toLowerCase().includes(term))
            .map(x => ({ name: x.w.title || x.app, hint: x.app + (x.w.workspace ? "  ·  workspace " + x.w.workspace.name : ""),
                image: DesktopEntries.heuristicLookup(x.app)?.icon ?? x.app, run: () => focusWindow(x.w.address) }));
        if (mode === "?") return term ? [{ name: "Search the web for “" + query.slice(1).trim() + "”", hint: "Opens in your browser", icon: "travel_explore",
            run: () => Quickshell.execDetached(["xdg-open", "https://duckduckgo.com/?q=" + encodeURIComponent(query.slice(1).trim())]) }] : [];
        if (mode === ":") return emojis.filter(e => !term || e[1].includes(term) || e[2].includes(term)).slice(0, 60).map(e => ({
            name: e[1], hint: e[2], glyph: e[0],
            // Copy it, then type it into the window that had focus
            run: () => Quickshell.execDetached(["sh", "-c", 'wl-copy -- "$1"; sleep 0.25; wtype -- "$1"', "sh", e[0]])
        }));
        if (mode === ";") return clips.filter(c => c.toLowerCase().includes(term)).slice(0, 50).map(c => ({
            name: c.replace(/^\d+\t/, ""), hint: "", icon: "content_paste",
            run: () => Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist decode | wl-copy', "sh", c])
        }));
        if (mode === "/") {
            // The command palette, in groups (shown as headings, in this order).
            // Add a line to add a command: group, name, hint, icon (fonts.google.com/icons), run.
            // keep: true leaves the launcher open (for commands that open a panel or another mode).
            const sc = Quickshell.shellPath("../hypr/scripts/");
            const later = cmd => Quickshell.execDetached(["sh", "-c", "sleep 0.4; " + cmd]);
            const go = text => () => { input.text = text; input.cursorPosition = text.length; };
            const cmds = [
                { group: "Panels", name: "Settings", hint: "Customize the shell", icon: "settings", run: () => Panels.open("settings"), keep: true },
                { group: "Panels", name: "Control center", hint: "Wi-Fi, Bluetooth, sound, quick toggles", icon: "tune", run: () => Panels.open("control"), keep: true },
                { group: "Panels", name: "Dashboard", hint: "Time, weather, calendar, music", icon: "dashboard", run: () => Panels.open("dashboard"), keep: true },
                { group: "Panels", name: "Side panel", hint: "Notifications, notes, focus timer, system", icon: "right_panel_open", run: () => Panels.open("sidebar"), keep: true },
                { group: "Panels", name: "Notes", hint: "Quick notes in the side panel", icon: "edit_note", run: () => Panels.open("sidebar", "notes"), keep: true },
                { group: "Panels", name: "Keys", hint: "Every keyboard shortcut", icon: "keyboard", run: () => Panels.open("keys"), keep: true },
                { group: "Panels", name: "Power menu", hint: "Lock, log out, shut down", icon: "power_settings_new", run: () => Panels.open("session"), keep: true },

                { group: "Search", name: "Clipboard", hint: "Type ; — what you copied before", icon: "content_paste", run: go(";"), keep: true },
                { group: "Search", name: "Emoji", hint: "Type : — find one and type it", icon: "mood", run: go(":"), keep: true },
                { group: "Search", name: "Calculator", hint: "Type = — like =12*7 or =5 km to mi", icon: "calculate", run: go("="), keep: true },
                { group: "Search", name: "Open windows", hint: "Type # — go to one", icon: "select_window", run: go("#"), keep: true },
                { group: "Search", name: "The web", hint: "Type ? — search in your browser", icon: "travel_explore", run: go("?"), keep: true },
                { group: "Search", name: "Apps", hint: "Clear the box — every app", icon: "apps", run: go(""), keep: true },

                { group: "Wallpaper", name: "Wallpaper: pick", hint: "The picker, with every picture in " + Config.wallpaper.folder, icon: "photo_library", run: () => Panels.open("wallpapers"), keep: true },
                { group: "Wallpaper", name: "Wallpaper: next", hint: "From " + Config.wallpaper.folder, icon: "skip_next", run: () => Wallpapers.next() },
                { group: "Wallpaper", name: "Wallpaper: random", hint: "From " + Config.wallpaper.folder, icon: "shuffle", run: () => Wallpapers.random() },

                { group: "Tools", name: "Screenshot an area", hint: "Saved to ~/Pictures/Screenshots and copied", icon: "screenshot_region", run: () => later('exec "' + sc + 'screenshot.sh" area') },
                { group: "Tools", name: "Screenshot the screen", hint: "Saved to ~/Pictures/Screenshots and copied", icon: "screenshot_monitor", run: () => later('exec "' + sc + 'screenshot.sh"') },
                { group: "Tools", name: Toggles.recording ? "Stop recording" : "Record the screen", hint: "Saved to ~/Videos/Recordings", icon: Toggles.recording ? "stop_circle" : "screen_record", run: () => Toggles.toggleRecording() },
                { group: "Tools", name: "Pick a colour", hint: "Its code is copied", icon: "colorize", run: () => later("hyprpicker -a") },
                { group: "Tools", name: Focus.running ? "Focus timer: pause" : "Focus timer: start " + Config.timer.minutes + " minutes", hint: "Counts down, then notifies you", icon: "timer", run: () => Focus.running ? Focus.toggle() : Focus.start(Config.timer.minutes) },

                { group: "Switches", name: "Do not disturb", hint: Config.notifications.doNotDisturb ? "On — turn off" : "Off — turn on", icon: "notifications_off", run: () => Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb, keep: true },
                { group: "Switches", name: "Night light", hint: Config.nightLight.enabled ? "On — turn off" : "Off — turn on", icon: "nightlight", run: () => Config.nightLight.enabled = !Config.nightLight.enabled, keep: true },
                { group: "Switches", name: "Keep awake", hint: Toggles.keepAwake ? "On — turn off" : "Off — the screen won't lock or sleep", icon: "coffee", run: () => Toggles.keepAwake = !Toggles.keepAwake, keep: true },
                { group: "Switches", name: "Game mode", hint: Toggles.gameMode ? "On — turn off" : "Off — no animations, blur or gaps", icon: "sports_esports", run: () => Toggles.gameMode = !Toggles.gameMode, keep: true },
                { group: "Switches", name: "Power profile: " + Toggles.profileName, hint: "Switch to the next one", icon: Toggles.profileIcon, run: () => Toggles.nextProfile(), keep: true },
                { group: "Switches", name: "Hide the bar", hint: "Super + Shift + B brings it back", icon: "vertical_align_top", run: () => Panels.barHidden = true },

                { group: "Themes", name: "Theme: wallpaper", hint: "Colours from your wallpaper", icon: "wallpaper", run: () => Config.appearance.theme = "wallpaper", keep: true },

                { group: "Session", name: "Lock", hint: "Lock the screen", icon: "lock", run: () => LockState.locked = true },
                { group: "Session", name: "Restart the shell", hint: "Reloads everything", icon: "restart_alt", run: () => Quickshell.reload(false) }
            ];
            // One "Theme: <name>" per file in shell/themes/, before Session (or at the end).
            // Delete these five lines to leave them out.
            for (let i = 0; i < themes.count; i++) {
                const t = themes.get(i, "fileBaseName"), at = cmds.findIndex(c => c.group === "Session");
                cmds.splice(at < 0 ? cmds.length : at, 0,
                    { group: "Themes", name: "Theme: " + t, hint: Config.appearance.theme === t ? "In use" : "", icon: "palette", run: () => Config.appearance.theme = t, keep: true });
            }
            // Search the name, the hint and the group ("wallpaper", "tools"...)
            return cmds.filter(c => (c.name + " " + c.group + " " + c.hint).toLowerCase().includes(term));
        }
        return DesktopEntries.applications.values.filter(a => !a.noDisplay)
            .map(a => ({ s: term ? score(a.name, a.genericName + " " + a.keywords.join(" ")) : 1, a }))
            .filter(x => x.s > 0).sort((x, y) => y.s - x.s || x.a.name.localeCompare(y.a.name))
            .map(x => ({ name: x.a.name, hint: x.a.comment || x.a.genericName, image: x.a.icon, run: () => launch(x.a) }));
    }
    function focusWindow(address) {
        Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ window = "address:0x${address}" })` : `focuswindow address:0x${address}`);
    }
    function launch(app) {
        if (app.runInTerminal) Quickshell.execDetached({ command: [Config.apps.terminal, ...app.command], workingDirectory: app.workingDirectory });
        else app.execute();
    }
    function activate(i) {
        const r = results[i];
        if (!r) return;
        if (!r.keep) Panels.close();
        r.run();
    }

    readonly property var modeNames: ({ "": "Apps", "/": "Commands", ";": "Clipboard", "=": "Calculator", ":": "Emoji", "#": "Windows", "?": "Web" })

    // Search, at the top where the island was
    Item {
        id: box
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
        height: 52
        Shaped {
            id: chip
            anchors.verticalCenter: parent.verticalCenter
            width: chipText.implicitWidth + 22; height: 30; radius: 15
            color: Qt.alpha(Theme.accent, 0.16)
            Behavior on width { NumberAnimation { duration: Theme.dur(300); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
            Label { id: chipText; anchors.centerIn: parent; text: root.modeNames[root.mode]; color: Theme.accent; font.weight: Font.DemiBold; font.pixelSize: Theme.fs - 1 }
        }
        Label {
            anchors.fill: input
            visible: !input.text
            text: "Search apps, or / for every command"
            color: Theme.subtext
            font.pixelSize: Theme.fs + 5
        }
        TextInput {
            id: input
            anchors { left: chip.right; leftMargin: 14; right: parent.right; top: parent.top; bottom: parent.bottom }
            verticalAlignment: TextInput.AlignVCenter
            font { family: Config.appearance.font; pixelSize: Theme.fs + 5 }
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.onAccent
            clip: true
            focus: true
            text: Panels.query
            // Another mode's key while open (SUPER+V in apps) switches mode
            Connections { target: Panels; function onQueryChanged() { input.text = Panels.query; input.cursorPosition = input.text.length; } }
            Component.onCompleted: forceActiveFocus()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onTabPressed: list.incrementCurrentIndex()
            Keys.onEscapePressed: Panels.close()
            onAccepted: root.activate(list.currentIndex)
        }
    }
    Rectangle { id: line; anchors { left: parent.left; right: parent.right; top: box.bottom; margins: 16; topMargin: 4 } height: 1; color: Theme.stroke }

    ListView {
        id: list
        anchors { left: parent.left; right: parent.right; top: line.bottom; bottom: Config.launcher.hints ? footer.top : parent.bottom; margins: 10; topMargin: 8 }
        clip: true
        spacing: 2
        model: root.results
        boundsBehavior: Flickable.StopAtBounds
        // Commands come in groups: a heading above the first of each
        delegate: Item {
            id: entry
            required property var modelData
            required property int index
            readonly property bool current: ListView.isCurrentItem
            readonly property string group: modelData.group ?? ""
            readonly property bool heads: group !== "" && (index === 0 || root.results[index - 1]?.group !== group)
            width: ListView.view.width
            height: row.height + (heads ? heading.height : 0)
            Label {
                id: heading
                visible: entry.heads
                height: 30
                leftPadding: 20
                topPadding: entry.index === 0 ? 0 : 8
                verticalAlignment: Text.AlignBottom
                bottomPadding: 4
                text: entry.group
                color: Theme.accent
                font { pixelSize: Theme.fs - 2; weight: Font.DemiBold; letterSpacing: 1.2; capitalization: Font.AllUppercase }
            }
            Item {
            id: row
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 54
            Shaped {
                anchors.fill: parent
                radius: Theme.radius - 2
                color: Qt.alpha(Theme.accent, 0.14)
                opacity: entry.current ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.dur(140) } }
                Rectangle { x: 6; anchors.verticalCenter: parent.verticalCenter; width: 3; height: parent.height * 0.45; radius: 2; color: Theme.accent }
            }
            Item {
                id: art
                x: 20; width: 34; height: 34
                anchors.verticalCenter: parent.verticalCenter
                scale: entry.current ? 1.1 : 1
                Behavior on scale { NumberAnimation { duration: Theme.dur(300); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                IconImage { visible: entry.modelData.image !== undefined; anchors.fill: parent; source: entry.modelData.image ? Quickshell.iconPath(entry.modelData.image, "application-x-executable") : "" }
                Label { visible: entry.modelData.glyph !== undefined; anchors.fill: parent; horizontalAlignment: Text.AlignHCenter; text: entry.modelData.glyph ?? ""; font.family: "Noto Color Emoji"; font.pixelSize: 24 }
                Icon { visible: entry.modelData.icon !== undefined; anchors.fill: parent; text: entry.modelData.icon ?? ""; color: Theme.accent }
            }
            Column {
                anchors { left: art.right; leftMargin: 14; right: enter.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                Label { width: parent.width; text: entry.modelData.name; maximumLineCount: 1; font.pixelSize: Theme.fs + 1; font.weight: entry.current ? Font.DemiBold : Font.Normal }
                Label { width: parent.width; visible: text; text: entry.modelData.hint ?? ""; color: Theme.subtext; font.pixelSize: Theme.fs - 2; maximumLineCount: 1 }
            }
            Label {
                id: enter
                anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                text: "↵"
                font.family: Theme.mono
                color: Theme.accent
                opacity: entry.current ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.dur(150) } }
            }
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: list.currentIndex = entry.index; onClicked: root.activate(entry.index) }
            }
        }
        Label { anchors.centerIn: parent; visible: list.count === 0; text: root.mode === "=" ? "Type a calculation" : root.mode === ":" && !root.term ? "Type to search emoji" : root.mode === "?" ? "Type what to search for" : "Nothing found"; color: Theme.subtext }
    }

    // The symbols that switch what the launcher searches
    Row {
        id: footer
        visible: Config.launcher.hints
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 14 }
        spacing: 6
        Repeater {
            model: [["/", "commands"], [";", "clipboard"], ["=", "math"], [":", "emoji"], ["#", "windows"], ["?", "web"]]
            Shaped {
                required property var modelData
                readonly property bool on: root.mode === modelData[0]
                width: hint.implicitWidth + 18; height: 24; radius: 12
                color: on ? Theme.accent : Theme.tint
                Behavior on color { ColorAnimation { duration: Theme.dur(200) } }
                Label {
                    id: hint
                    anchors.centerIn: parent
                    text: parent.modelData[0] + " " + parent.modelData[1]
                    font { family: Theme.mono; pixelSize: Theme.fs - 3 }
                    color: parent.on ? Theme.onAccent : Theme.subtext
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { input.text = parent.modelData[0]; input.forceActiveFocus(); } }
            }
        }
    }
}
