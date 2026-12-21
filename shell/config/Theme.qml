pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colours from themes/<name>.json, or generated from the wallpaper by matugen.
Singleton {
    id: root
    readonly property string generated: Quickshell.statePath("wallpaper-theme.json")
    property var c: ({ bg: "#1e1e2e", surface: "#313244", surfaceHigh: "#45475a", text: "#cdd6f4",
        subtext: "#a6adc8", accent: "#b4befe", onAccent: "#1e1e2e", secondary: "#94e2d5", error: "#f38ba8" })

    property color bg: c.bg
    property color surface: c.surface
    property color surfaceHigh: c.surfaceHigh
    property color text: c.text
    property color subtext: c.subtext
    property color accent: c.accent
    property color onAccent: c.onAccent
    property color secondary: c.secondary
    property color error: c.error
    // Islands and panels: see-through, so Hyprland's blur shows (rules.lua blurs above 40% alpha)
    readonly property color glass: Qt.alpha(bg, Math.max(0.45, 0.76 * Config.appearance.opacity))
    readonly property color panel: glass
    readonly property color stroke: Qt.alpha(text, 0.09)     // the thin edge on glass
    readonly property color tint: Qt.alpha(text, 0.06)       // hover and quiet backgrounds
    readonly property color card: Qt.alpha(surface, 0.62)    // boxes inside panels
    readonly property string mono: "JetBrainsMono NF"

    Behavior on bg { ColorAnimation { duration: 300 } }
    Behavior on surface { ColorAnimation { duration: 300 } }
    Behavior on text { ColorAnimation { duration: 300 } }
    Behavior on accent { ColorAnimation { duration: 300 } }

    readonly property int fs: Config.appearance.fontSize
    readonly property int radius: Config.appearance.rounding
    // The shape of every surface. leaf: top-left and bottom-right round, the other two tight.
    // corner(r, i): the radius of corner i (0 top-left, 1 top-right, 2 bottom-right, 3 bottom-left)
    readonly property string shape: Config.appearance.shape
    function corner(r: real, i: int): real {
        if (shape === "round") return r;
        if (shape === "square") return Math.min(r, 3);
        return i % 2 === 0 ? r : Math.min(r, Math.max(3, r * 0.28));
    }
    // Motion. spring: opens with a small overshoot. exit: leaves quickly. smooth: everything else
    readonly property var curve: [0.05, 0.7, 0.1, 1, 1, 1]
    readonly property bool calm: Config.appearance.motion === "calm"
    readonly property var spring: calm ? [0.22, 0.9, 0.3, 1, 1, 1] : [0.2, 1.22, 0.32, 1, 1, 1]
    readonly property var exit: [0.4, 0, 0.85, 0.25, 1, 1]
    readonly property var smooth: [0.25, 0.1, 0.1, 1, 1, 1]
    function dur(ms: int): int {
        const s = Config.appearance.animationSpeed;
        return s <= 0 ? 0 : ms / s;
    }

    FileView {
        id: file
        path: Config.appearance.theme === "wallpaper" ? root.generated
            : Quickshell.shellPath("themes/" + Config.appearance.theme + ".json")
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { root.c = Object.assign({}, root.c, JSON.parse(text())); }
            catch (e) { console.warn("Theme is not valid JSON:", path, e); }
        }
    }

    readonly property string source: Config.appearance.theme === "wallpaper" ? Config.expand(Config.wallpaper.path) : ""
    onSourceChanged: generate()
    Component.onCompleted: generate()
    function generate() {
        if (!source) return;
        matugen.running = false;
        matugen.command = ["matugen", "image", source, "--json", "hex", "--dry-run", "-m", "dark", "--source-color-index", "0"];
        matugen.running = true;
    }
    FileView { id: output; path: root.generated; printErrors: false }

    // Terminal colours: foot.ini includes this file, so new terminals match the theme
    readonly property string footColors: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/myshell/foot-colors.ini"
    onCChanged: footTimer.restart()
    Timer { id: footTimer; interval: 500; onTriggered: { mkdir.running = true; } }
    Process { id: mkdir; command: ["mkdir", "-p", root.footColors.replace(/\/[^/]*$/, "")]; onExited: foot.setText(root.footText()) }
    FileView { id: foot; path: root.footColors; printErrors: false }
    function footText(): string {
        const h = col => String(col).replace("#", "").slice(-6);
        return "# Written by the shell from the current theme. Edits are overwritten.\n[colors-dark]\n"
            + `background=${h(c.bg)}\nforeground=${h(c.text)}\ncursor=${h(c.bg)} ${h(c.accent)}\n`
            + `selection-background=${h(c.accent)}\nselection-foreground=${h(c.onAccent)}\n`
            + `regular4=${h(c.accent)}\nbright4=${h(c.accent)}\nregular6=${h(c.secondary)}\nbright6=${h(c.secondary)}\n`
            + `regular1=${h(c.error)}\nbright1=${h(c.error)}\nbright0=${h(c.surfaceHigh)}\n`;
    }
    Process {
        id: matugen
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim()) return;
                try {
                    const all = JSON.parse(text).colors;
                    const pick = n => { const v = (all[n].dark ?? all[n].default); return v.color ?? v; };
                    output.setText(JSON.stringify({
                        bg: pick("surface"), surface: pick("surface_container_high"),
                        surfaceHigh: pick("surface_container_highest"), text: pick("on_surface"),
                        subtext: pick("on_surface_variant"), accent: pick("primary"), onAccent: pick("on_primary"),
                        secondary: pick("tertiary"), error: pick("error")
                    }, null, 4));
                    file.reload();
                } catch (e) { console.warn("Could not read matugen colours:", e); }
            }
        }
    }
}
