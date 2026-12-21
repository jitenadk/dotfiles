import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Widgets
import Qt.labs.folderlistmodel
import qs.components
import qs.config
import qs.services

// Type to find apps.  ">" commands and themes   ";" clipboard   "=" calculator   ":" emoji   "#" open windows   "?" web search
Item {
    id: root
    property var clips: []
    property string answer: ""
    readonly property string query: input.text
    readonly property string mode: [">", ";", "=", ":", "#", "?"].includes(query[0]) ? query[0] : ""
    readonly property string term: (mode ? query.slice(1) : query).trim().toLowerCase()

    FolderListModel {
        id: papers
        folder: "file://" + Config.expand(Config.wallpaper.folder)
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        showDirs: false
    }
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
        if (mode === ">") {
            const cmds = [
                { name: "Settings", hint: "Customize the shell", icon: "settings", run: () => Panels.toggle("settings"), keep: true },
                { name: "Power menu", hint: "Lock, log out, shut down", icon: "power_settings_new", run: () => Panels.toggle("session"), keep: true },
                { name: "Theme: wallpaper", hint: "Colours from your wallpaper", icon: "wallpaper", run: () => Config.appearance.theme = "wallpaper" },
                { name: "Wallpaper: random", hint: "From " + Config.wallpaper.folder, icon: "shuffle", run: () => {
                    if (papers.count) Config.wallpaper.path = Config.shorten(papers.get(Math.floor(Math.random() * papers.count), "filePath"));
                } },
                { name: "Dashboard", hint: "Time, weather, calendar, music", icon: "dashboard", run: () => Panels.toggle("dashboard"), keep: true },
                { name: "Record screen", hint: Toggles.recording ? "Stop recording" : "Start recording", icon: "screen_record", run: () => Toggles.toggleRecording() }
            ];
            for (let i = 0; i < themes.count; i++) {
                const t = themes.get(i, "fileBaseName");
                cmds.push({ name: "Theme: " + t, hint: "", icon: "palette", run: () => Config.appearance.theme = t });
            }
            return cmds.filter(c => c.name.toLowerCase().includes(term));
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

    ListView {
        id: list
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: box.top; margins: 14 }
        clip: true
        spacing: 4
        model: root.results
        highlightMoveDuration: Theme.dur(120)
        highlight: Rectangle { radius: Theme.radius; color: Theme.surface }
        delegate: Item {
            id: entry
            required property var modelData
            required property int index
            width: ListView.view.width
            height: 52
            IconImage { visible: entry.modelData.image !== undefined; x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 32; source: entry.modelData.image ? Quickshell.iconPath(entry.modelData.image, "application-x-executable") : "" }
            Label { visible: entry.modelData.glyph !== undefined; x: 12; width: 32; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignHCenter; text: entry.modelData.glyph ?? ""; font.family: "Noto Color Emoji"; font.pixelSize: 24 }
            Icon { visible: entry.modelData.icon !== undefined; x: 12; width: 32; anchors.verticalCenter: parent.verticalCenter; text: entry.modelData.icon ?? ""; color: Theme.accent }
            Column {
                anchors { left: parent.left; leftMargin: 58; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                Label { width: parent.width; text: entry.modelData.name; maximumLineCount: 1 }
                Label { width: parent.width; visible: text; text: entry.modelData.hint ?? ""; color: Theme.subtext; font.pixelSize: Theme.fs - 2; maximumLineCount: 1 }
            }
            MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: list.currentIndex = entry.index; onClicked: root.activate(entry.index) }
        }
        Label { anchors.centerIn: parent; visible: list.count === 0; text: root.mode === "=" ? "Type a calculation" : root.mode === ":" && !root.term ? "Type to search emoji" : root.mode === "?" ? "Type what to search for" : "No results"; color: Theme.subtext }
    }
    Rectangle {
        id: box
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 14 }
        height: 46
        radius: Math.min(height / 2, Theme.radius)
        color: Theme.surface
        Icon { id: glass; x: 14; anchors.verticalCenter: parent.verticalCenter; text: "search"; color: Theme.subtext }
        Label { anchors.fill: input; visible: !input.text; text: "Apps   > commands   ; clipboard   = calculate   : emoji   # windows   ? web"; color: Theme.subtext }
        TextInput {
            id: input
            anchors { left: glass.right; right: parent.right; margins: 12; top: parent.top; bottom: parent.bottom }
            verticalAlignment: TextInput.AlignVCenter
            font { family: Config.appearance.font; pixelSize: Theme.fs + 1 }
            color: Theme.text
            selectionColor: Theme.accent
            clip: true
            focus: true
            text: Panels.query
            Component.onCompleted: forceActiveFocus()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onTabPressed: list.incrementCurrentIndex()
            Keys.onEscapePressed: Panels.close()
            onAccepted: root.activate(list.currentIndex)
        }
    }
}
