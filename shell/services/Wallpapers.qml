pragma Singleton
import QtQuick
import Quickshell
import Qt.labs.folderlistmodel
import qs.config

// The pictures in the wallpaper folder, and stepping through them
Singleton {
    id: root
    readonly property int count: list.count
    property var files: []          // every picture's full path, by name
    function refresh() {
        const f = [];
        for (let i = 0; i < list.count; i++) f.push(list.get(i, "filePath"));
        files = f;
        if (later && f.length) { const run = later; later = null; run(); }
    }
    // Asked before the folder was read (the first key press after start): do it once it is
    property var later: null
    function name(file: string): string { return file.slice(file.lastIndexOf("/") + 1).replace(/\.[^.]*$/, ""); }
    function path(i: int): string { return list.get(i, "filePath"); }
    readonly property int index: {
        const now = Config.expand(Config.wallpaper.path);
        for (let i = 0; i < list.count; i++) if (list.get(i, "filePath") === now) return i;
        return -1;
    }
    function set(file: string) { Config.wallpaper.path = Config.shorten(file); }
    function step(by: int) {
        if (!count) { later = () => step(by); return; }
        set(path(((index < 0 ? 0 : index + by) % count + count) % count));
    }
    function next() { step(1); }
    function previous() { step(-1); }
    function random() {
        if (!count) { later = random; return; }
        if (count < 2) return next();
        let i = index;
        while (i === index) i = Math.floor(Math.random() * count);
        set(path(i));
    }
    FolderListModel {
        id: list
        folder: "file://" + Config.expand(Config.wallpaper.folder)
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        showDirs: false
        onCountChanged: root.refresh()
        onStatusChanged: root.refresh()
    }
}
