pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The side panel's to-do list, kept on this computer in ~/.local/state/myshell/todo.json
// (with $XDG_STATE_HOME, there instead). Nothing leaves the computer.
// Open tasks come first, newest on top; a ticked task moves down among the done ones.
// The file also keeps where the Notes tab is split between the list and the notes.
Singleton {
    id: root
    readonly property string path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/myshell/todo.json"

    // Each task: { key, text, done, added, finished } (times in ms)
    readonly property ListModel tasks: ListModel {}
    property int left: 0               // tasks not done
    property int finished: 0           // tasks done
    property real split: 0.45          // share of the Notes tab the list takes
    property bool loaded: false

    function count() {
        let n = 0;
        for (let i = 0; i < tasks.count; i++) if (!tasks.get(i).done) n++;
        left = n; finished = tasks.count - n;
    }

    function add(text: string) {
        text = text.trim();
        if (!text) return;
        tasks.insert(0, { key: Date.now() + "-" + Math.floor(Math.random() * 1e6), text: text, done: false, added: Date.now(), finished: 0 });
        changed();
    }
    function toggle(i: int) {
        if (i < 0 || i >= tasks.count) return;
        const done = !tasks.get(i).done;
        tasks.setProperty(i, "done", done);
        tasks.setProperty(i, "finished", done ? Date.now() : 0);
        // Done: below the open ones. Open again: back to the top.
        tasks.move(i, done ? openCount() : 0, 1);
        changed();
    }
    function edit(i: int, text: string) {
        text = text.trim();
        if (i < 0 || i >= tasks.count) return;
        if (!text) return remove(i);
        if (text === tasks.get(i).text) return;
        tasks.setProperty(i, "text", text);
        changed();
    }
    function remove(i: int) { if (i >= 0 && i < tasks.count) { tasks.remove(i); changed(); } }
    function clearDone() {
        for (let i = tasks.count - 1; i >= 0; i--) if (tasks.get(i).done) tasks.remove(i);
        changed();
    }
    function setSplit(s: real) { split = Math.max(0.2, Math.min(0.8, s)); later.restart(); }
    function openCount() {
        let n = 0;
        for (let i = 0; i < tasks.count; i++) if (!tasks.get(i).done) n++;
        return n;
    }
    function list(): string {
        let out = [];
        for (let i = 0; i < tasks.count; i++) out.push((tasks.get(i).done ? "[x] " : "[ ] ") + tasks.get(i).text);
        return out.join("\n");
    }

    // Saved at once after each change (the file is tiny). Dragging the split saves when you stop.
    function changed() { count(); save(); }
    Timer { id: later; interval: 400; onTriggered: root.save() }
    function save() {
        later.stop();
        if (!loaded) return;
        let all = [];
        for (let i = 0; i < tasks.count; i++) {
            const t = tasks.get(i);
            all.push({ text: t.text, done: t.done, added: t.added, finished: t.finished });
        }
        file.setText(JSON.stringify({ split: split, tasks: all }, null, 2) + "\n");
    }
    // The folder, made once at start
    Process { running: true; command: ["mkdir", "-p", root.path.replace(/\/[^/]*$/, "")] }
    FileView {
        id: file
        path: root.path
        blockWrites: true       // each save is finished before the next step
        printErrors: false
        onLoaded: {
            try {
                const d = JSON.parse(text());
                root.tasks.clear();
                for (const t of d.tasks ?? [])
                    if (t.text) root.tasks.append({ key: (t.added ?? 0) + "-" + root.tasks.count, text: String(t.text), done: !!t.done, added: t.added ?? 0, finished: t.finished ?? 0 });
                root.split = d.split ?? 0.45;
            } catch (e) {
                // Keep the unreadable file as todo.json.bad rather than writing over it
                console.warn("todo.json could not be read; kept it as todo.json.bad and started empty:", e);
                Quickshell.execDetached(["cp", root.path, root.path + ".bad"]);
            }
            root.count(); root.loaded = true;
        }
        onLoadFailed: { root.loaded = true; }   // no file yet: the first task makes it
    }
}
