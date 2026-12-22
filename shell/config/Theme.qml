pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Colours from themes/<name>.json, or generated from the wallpaper by matugen.
// They blend over when they change, and also go to new foot terminals and Hyprland's window borders.
Singleton {
    id: root
    readonly property string generated: Quickshell.statePath("wallpaper-theme.json")
    property var c: ({ bg: "#1e1e2e", surface: "#313244", surfaceHigh: "#45475a", text: "#cdd6f4",
        subtext: "#a6adc8", accent: "#b4befe", onAccent: "#1e1e2e", secondary: "#94e2d5", error: "#f38ba8" })

    // A new theme or wallpaper blends over from the old colours (was) to the new (c).
    // One animation for all of them: Behaviors on many colours of a singleton crash Qt.
    property var was: c
    property real blend: 1
    NumberAnimation { id: blending; target: root; property: "blend"; from: 0; to: 1; duration: 800; easing.type: Easing.InOutQuad }
    function setColors(next) {
        root.was = { bg, surface, surfaceHigh, text, subtext, accent, onAccent, secondary, error };
        root.c = next;
        blending.restart();
    }
    function mix(n: string): color {
        const a = Qt.lighter(was[n] ?? c[n], 1), b = Qt.lighter(c[n], 1), t = blend;
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t);
    }
    readonly property color bg: mix("bg")
    readonly property color surface: mix("surface")
    readonly property color surfaceHigh: mix("surfaceHigh")
    readonly property color text: mix("text")
    readonly property color subtext: mix("subtext")
    readonly property color accent: mix("accent")
    readonly property color onAccent: mix("onAccent")
    readonly property color secondary: mix("secondary")
    readonly property color error: mix("error")
    // Islands and panels: see-through, so Hyprland's blur shows (rules.lua blurs above 40% alpha)
    readonly property color glass: Qt.alpha(bg, Math.max(0.45, 0.76 * Config.appearance.opacity))
    readonly property color panel: glass
    readonly property color stroke: Qt.alpha(text, 0.09)     // the thin edge on glass
    readonly property color tint: Qt.alpha(text, 0.06)       // hover and quiet backgrounds
    readonly property color card: Qt.alpha(surface, 0.62)    // boxes inside panels
    readonly property string mono: "JetBrainsMono NF"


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
        return s <= 0 || Config.gaming ? 0 : ms / s;     // game mode: no animations
    }

    FileView {
        id: file
        path: Config.appearance.theme === "wallpaper" ? root.generated
            : Quickshell.shellPath("themes/" + Config.appearance.theme + ".json")
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { root.setColors(Object.assign({}, root.c, JSON.parse(text()))); }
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
    Timer { id: footTimer; interval: 500; onTriggered: { mkdir.running = true; root.paintBorders(); } }

    // Window borders: Hyprland gets the accent too (Settings > Look), again after every reload
    function paintBorders() {
        if (!Config.appearance.borders || !Hyprland.usingLua) return;
        const h = col => "rgb(" + String(col).replace("#", "").slice(-6) + ")";
        const on = h(c.accent), off = h(c.surfaceHigh);
        Quickshell.execDetached(["hyprctl", "eval", `hl.config({ general = { col = { active_border = "${on}", inactive_border = "${off}" } }, `
            + `group = { col = { border_active = "${on}", border_inactive = "${off}" } } })`]);
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) { if (event.name === "configreloaded") footTimer.restart(); }
    }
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
