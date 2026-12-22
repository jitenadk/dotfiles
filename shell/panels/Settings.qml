import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import qs.components
import qs.config
import qs.services

// Edits Config directly. Changes apply at once and are saved to settings.json.
Item {
    id: root
    // Opens on a page by name: Panels.open("settings", "keys")
    readonly property var pageNames: ["look", "bar", "widgets", "desktop", "panels", "system", "keys"]
    property int page: Math.max(0, pageNames.indexOf(Panels.query))
    FolderListModel { id: themes; folder: Qt.resolvedUrl("../themes"); nameFilters: ["*.json"]; showDirs: false }
    FolderListModel { id: widgets; folder: Qt.resolvedUrl("../widgets"); nameFilters: ["*.qml"]; showDirs: false }

    component Title: Label { font.bold: true; font.pixelSize: Theme.fs + 2; color: Theme.accent; topPadding: 6 }
    component Note: Label { width: parent?.width ?? 0; wrapMode: Text.Wrap; color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
    component Choice: Row {
        id: choice
        property var options: []
        property var labels: ({})          // nicer names to show, by value
        property string value
        signal picked(string v)
        spacing: 6
        Repeater {
            model: choice.options
            Button {
                required property string modelData
                base: Theme.card; text: choice.labels[modelData] ?? modelData; active: choice.value === modelData
                onClicked: choice.picked(modelData)
            }
        }
    }
    component Range: RowLayout {
        id: range
        property string label
        property real from: 0
        property real to: 100
        property real value
        property real step: 1
        signal changed(real v)
        width: parent?.width ?? 0
        Label { text: range.label; Layout.preferredWidth: 220 }
        Slider {
            Layout.fillWidth: true
            implicitHeight: 14
            value: (range.value - range.from) / (range.to - range.from)
            onMoved: v => range.changed(Math.round((range.from + v * (range.to - range.from)) / range.step) * range.step)
        }
        Label { text: Number(range.value.toFixed(2)); Layout.preferredWidth: 44; horizontalAlignment: Text.AlignRight; color: Theme.subtext }
    }
    component Field: RowLayout {
        id: field
        property string label
        property string value
        property string hint
        signal edited(string v)
        width: parent?.width ?? 0
        Label { text: field.label; Layout.preferredWidth: 220 }
        Shaped {
            Layout.fillWidth: true
            implicitHeight: 36
            radius: Math.min(height / 2, Theme.radius)
            color: Theme.card
            TextInput {
                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                verticalAlignment: TextInput.AlignVCenter
                text: field.value
                color: Theme.text
                font { family: Config.appearance.font; pixelSize: Theme.fs }
                clip: true
                onEditingFinished: if (text.trim() !== field.value) field.edited(text.trim())
                Label { anchors.fill: parent; visible: !parent.text; text: field.hint; color: Theme.subtext }
            }
        }
    }
    component Switch: RowLayout {
        id: sw
        property string label
        property bool on
        signal toggled()
        width: parent?.width ?? 0
        Label { text: sw.label; Layout.fillWidth: true }
        Button { text: sw.on ? "On" : "Off"; active: sw.on; base: Theme.card; implicitWidth: 60; onClicked: sw.toggled() }
    }

    Column {
        id: nav
        anchors { left: parent.left; top: parent.top; margins: 18 }
        width: 150
        spacing: 6
        Label { text: "Settings"; font.pixelSize: 22; font.bold: true; bottomPadding: 10 }
        Repeater {
            model: [["palette", "Look"], ["dock_to_left", "Bar"], ["widgets", "Widgets"], ["wallpaper", "Desktop"],
                ["web_asset", "Panels"], ["tune", "System"], ["keyboard", "Keys"]]
            Button {
                required property var modelData
                required property int index
                width: nav.width; implicitHeight: 40
                icon: modelData[0]; text: modelData[1]
                active: root.page === index
                onClicked: root.page = index
            }
        }
    }
    Flickable {
        id: flick
        anchors { left: nav.right; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 18; leftMargin: 24 }
        contentHeight: pages.item?.implicitHeight ?? 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Loader {
            id: pages
            width: parent.width
            sourceComponent: [look, barPage, widgetPage, desktopPage, panelsPage, systemPage, keysPage][root.page]
            onLoaded: { flick.contentY = 0; fade.restart(); }
            NumberAnimation { id: fade; target: pages; property: "opacity"; from: 0; to: 1; duration: Theme.dur(200) }
        }
    }

    Component {
        id: look
        Column {
            spacing: 12
            Title { text: "Theme" }
            Flow {
                width: parent.width; spacing: 6
                Button { base: Theme.card; icon: "wallpaper"; text: "wallpaper"; active: Config.appearance.theme === "wallpaper"; onClicked: Config.appearance.theme = "wallpaper" }
                Repeater {
                    model: themes
                    Button {
                        required property string fileBaseName
                        base: Theme.card; text: fileBaseName; active: Config.appearance.theme === fileBaseName
                        onClicked: Config.appearance.theme = fileBaseName
                    }
                }
            }
            Title { text: "Shape" }
            Row {
                spacing: 10
                Repeater {
                    model: [["leaf", "Leaf"], ["round", "Round"], ["square", "Square"]]
                    Shaped {
                        id: tile
                        required property var modelData
                        readonly property bool on: Config.appearance.shape === modelData[0]
                        width: 128; height: 86
                        radius: Theme.radius
                        color: on ? Qt.alpha(Theme.accent, 0.18) : Theme.card
                        border { width: on ? 2 : 0; color: Theme.accent }
                        // A small island drawn in this shape
                        Rectangle {
                            readonly property real r: 14
                            x: 18; y: 16; width: parent.width - 36; height: 28
                            color: Qt.alpha(Theme.accent, tile.on ? 0.75 : 0.35)
                            topLeftRadius: tile.modelData[0] === "square" ? 3 : r
                            bottomRightRadius: tile.modelData[0] === "square" ? 3 : r
                            topRightRadius: tile.modelData[0] === "leaf" ? 4 : tile.modelData[0] === "square" ? 3 : r
                            bottomLeftRadius: tile.modelData[0] === "leaf" ? 4 : tile.modelData[0] === "square" ? 3 : r
                        }
                        Label { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 10 } text: tile.modelData[1]; font.weight: Font.DemiBold; color: tile.on ? Theme.accent : Theme.text }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.appearance.shape = tile.modelData[0] }
                    }
                }
            }
            Range { label: "Corner size"; from: 0; to: 28; value: Config.appearance.rounding; onChanged: v => Config.appearance.rounding = v }
            Title { text: "Text" }
            Choice { options: ["Google Sans Flex", "Rubik", "JetBrainsMono NF"]; value: Config.appearance.font; onPicked: v => Config.appearance.font = v }
            Range { label: "Font size"; from: 10; to: 18; value: Config.appearance.fontSize; onChanged: v => Config.appearance.fontSize = v }
            Title { text: "Glass" }
            Range { label: "Glass thickness"; from: 0.5; to: 1.3; step: 0.05; value: Config.appearance.opacity; onChanged: v => Config.appearance.opacity = v }
            Switch { label: "Window borders take the theme's colour"; on: Config.appearance.borders; onToggled: Config.appearance.borders = !Config.appearance.borders }
            Switch { label: "Shadows under islands and panels"; on: Config.appearance.shadows; onToggled: Config.appearance.shadows = !Config.appearance.shadows }
            Range { label: "Dim behind big panels"; from: 0; to: 0.6; step: 0.05; value: Config.appearance.dim; onChanged: v => Config.appearance.dim = v }
            Title { text: "Motion" }
            Choice { options: ["bouncy", "calm"]; labels: ({ bouncy: "Bouncy: springs past and settles", calm: "Calm: no overshoot" }); value: Config.appearance.motion; onPicked: v => Config.appearance.motion = v }
            Range { label: "Animation speed"; from: 0; to: 2; step: 0.1; value: Config.appearance.animationSpeed; onChanged: v => Config.appearance.animationSpeed = v }
            Note { text: "Speed 0 turns animations off." }
        }
    }
    Component {
        id: barPage
        Column {
            spacing: 12
            Title { text: "Position" }
            Choice { options: ["top", "bottom", "left", "right"]; labels: ({ top: "Top", bottom: "Bottom", left: "Left", right: "Right" }); value: Config.bar.position; onPicked: v => Config.bar.position = v }
            Title { text: "Size" }
            Range { label: "Island size"; from: 32; to: 56; value: Config.bar.thickness; onChanged: v => Config.bar.thickness = v }
            Range { label: "Space from the edge"; from: 0; to: 24; value: Config.bar.gap; onChanged: v => Config.bar.gap = v }
            Title { text: "Workspaces" }
            Range { label: "Workspaces shown"; from: 3; to: 10; value: Config.bar.workspaces; onChanged: v => Config.bar.workspaces = v }
            Choice { options: ["dots", "numbers"]; labels: ({ dots: "Dots", numbers: "Numbers" }); value: Config.bar.workspaceStyle; onPicked: v => Config.bar.workspaceStyle = v }
            Title { text: "Clock" }
            Switch { label: "24-hour clock"; on: Config.appearance.clock24; onToggled: Config.appearance.clock24 = !Config.appearance.clock24 }
            Switch { label: "Show the date"; on: Config.bar.showDate; onToggled: Config.bar.showDate = !Config.bar.showDate }
            Switch { label: "Show seconds"; on: Config.bar.seconds; onToggled: Config.bar.seconds = !Config.bar.seconds }
            Title { text: "Hiding" }
            Button { base: Theme.card; icon: "vertical_align_top"; text: "Hide the bar now"; onClicked: { Panels.close(); Panels.barHidden = true; } }
            Note { text: "Super + Shift + B hides it and brings it back. Panels still open with their keys while it's hidden." }
        }
    }
    Component {
        id: widgetPage
        Column {
            id: wp
            spacing: 12
            property string section: "start"
            property int index: -1
            function edit(fn) {
                const l = [...Config.bar[section]];
                fn(l);
                Config.bar[section] = l;
            }
            function move(by) {
                const to = index + by;
                if (index < 0 || to < 0 || to >= Config.bar[section].length) return;
                edit(l => l.splice(to, 0, l.splice(index, 1)[0]));
                index = to;
            }
            Note { text: "Click a widget to move or remove it. Pick “Add here” on an island, then a widget below." }
            Repeater {
                model: ["start", "center", "end"]
                Column {
                    id: sec
                    required property string modelData
                    width: wp.width
                    spacing: 6
                    Title { text: ({ start: "First island", center: "Middle island", end: "Last island" })[sec.modelData] }
                    Flow {
                        width: parent.width; spacing: 6
                        Repeater {
                            model: Config.bar[sec.modelData]
                            Button {
                                required property string modelData
                                required property int index
                                base: Theme.card; text: modelData
                                active: wp.section === sec.modelData && wp.index === index
                                onClicked: { wp.section = sec.modelData; wp.index = index; }
                            }
                        }
                        Button { icon: "my_location"; text: "Add here"; tint: Theme.subtext; active: wp.section === sec.modelData && wp.index < 0; onClicked: { wp.section = sec.modelData; wp.index = -1; } }
                    }
                }
            }
            Row {
                spacing: 6
                visible: wp.index >= 0
                Button { base: Theme.card; icon: "arrow_back"; text: "Earlier"; onClicked: wp.move(-1) }
                Button { base: Theme.card; icon: "arrow_forward"; text: "Later"; onClicked: wp.move(1) }
                Button { base: Theme.card; icon: "delete"; text: "Remove"; tint: Theme.error; onClicked: { const i = wp.index; wp.index = -1; wp.edit(l => l.splice(i, 1)); } }
            }
            Title { text: "Add to " + ({ start: "the first island", center: "the middle island", end: "the last island" })[wp.section] }
            Flow {
                width: parent.width; spacing: 6
                Repeater {
                    model: widgets
                    Button { required property string fileBaseName; base: Theme.card; icon: "add"; text: fileBaseName; onClicked: wp.edit(l => l.push(fileBaseName)) }
                }
            }
        }
    }
    Component {
        id: desktopPage
        Column {
            spacing: 12
            Title { text: "Home clock" }
            Switch { label: "Show the clock on the desktop"; on: Config.wallpaper.clock; onToggled: Config.wallpaper.clock = !Config.wallpaper.clock }
            Choice {
                options: ["bottom-left", "bottom-right", "top-left", "center"]
                labels: ({ "bottom-left": "Bottom left", "bottom-right": "Bottom right", "top-left": "Top left", center: "Middle" })
                value: Config.desktop.clockPosition; onPicked: v => Config.desktop.clockPosition = v
            }
            Range { label: "Clock size"; from: 80; to: 240; step: 10; value: Config.desktop.clockSize; onChanged: v => Config.desktop.clockSize = v }
            Switch { label: "Weather and music under it"; on: Config.desktop.details; onToggled: Config.desktop.details = !Config.desktop.details }
            Title { text: "Wallpaper" }
            Switch { label: "Draw the wallpaper"; on: Config.wallpaper.enabled; onToggled: Config.wallpaper.enabled = !Config.wallpaper.enabled }
            Range { label: "Darken it"; from: 0; to: 0.7; step: 0.05; value: Config.desktop.dim; onChanged: v => Config.desktop.dim = v }
            Field { label: "Folder"; hint: "~/Pictures/Wallpapers"; value: Config.wallpaper.folder; onEdited: v => Config.wallpaper.folder = v }
            Note { text: Wallpapers.count + " pictures. SUPER+SHIFT+W opens the picker, SUPER+ALT+W is the next one." }
            Label { text: "How a new one comes in"; color: Theme.subtext }
            Choice { options: ["grow", "fade", "slide"]; labels: ({ grow: "Grow from the middle", fade: "Fade", slide: "Slide in" }); value: Config.wallpaper.transition; onPicked: v => Config.wallpaper.transition = v }
            Flow {
                width: parent.width; spacing: 10
                Repeater {
                    model: Wallpapers.count
                    Shaped {
                        id: thumb
                        required property int index
                        readonly property string file: Wallpapers.path(index)
                        width: 178; height: 108
                        radius: 10
                        color: Config.expand(Config.wallpaper.path) === file ? Theme.accent : Theme.card
                        Image { anchors { fill: parent; margins: 4 } source: "file://" + thumb.file; sourceSize: Qt.size(356, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Wallpapers.set(thumb.file) }
                    }
                }
            }
        }
    }
    Component {
        id: panelsPage
        Column {
            spacing: 12
            Title { text: "Launcher" }
            Range { label: "Width"; from: 480; to: 960; step: 10; value: Config.launcher.width; onChanged: v => Config.launcher.width = v }
            Range { label: "Height"; from: 360; to: 760; step: 10; value: Config.launcher.height; onChanged: v => Config.launcher.height = v }
            Switch { label: "Symbol hints at the bottom"; on: Config.launcher.hints; onToggled: Config.launcher.hints = !Config.launcher.hints }
            Title { text: "Side panel" }
            Choice { options: ["left", "right"]; labels: ({ left: "Left side", right: "Right side" }); value: Config.sidebar.side; onPicked: v => Config.sidebar.side = v }
            Range { label: "Width"; from: 340; to: 600; step: 10; value: Config.sidebar.width; onChanged: v => Config.sidebar.width = v }
            Title { text: "Hover cards" }
            Switch { label: "Details when you point at the bar"; on: Config.hover.enabled; onToggled: Config.hover.enabled = !Config.hover.enabled }
            Range { label: "Wait before showing (ms)"; from: 0; to: 1200; step: 50; value: Config.hover.delay; onChanged: v => Config.hover.delay = v }
            Title { text: "Notifications" }
            Switch { label: "Do not disturb"; on: Config.notifications.doNotDisturb; onToggled: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb }
            Choice {
                options: ["top-right", "top-left", "bottom-right", "bottom-left"]
                labels: ({ "top-right": "Top right", "top-left": "Top left", "bottom-right": "Bottom right", "bottom-left": "Bottom left" })
                value: Config.notifications.position; onPicked: v => Config.notifications.position = v
            }
            Range { label: "Popup time (ms)"; from: 2000; to: 15000; step: 500; value: Config.notifications.timeout; onChanged: v => Config.notifications.timeout = v }
            Range { label: "Popups at once"; from: 1; to: 6; value: Config.notifications.max; onChanged: v => Config.notifications.max = v }
            Button { base: Theme.card; icon: "send"; text: "Send a test notification"; onClicked: Quickshell.execDetached(["notify-send", "-a", "Settings", "Hello", "This is how notifications look."]) }
        }
    }
    Component {
        id: systemPage
        Column {
            spacing: 12
            Title { text: "Volume and brightness" }
            RowLayout {
                width: parent.width
                Label { text: "Volume"; Layout.preferredWidth: 220 }
                Slider { Layout.fillWidth: true; implicitHeight: 14; value: Audio.muted ? 0 : Audio.volume; onMoved: v => Audio.setVolume(v) }
                Label { text: Math.round(Audio.volume * 100); Layout.preferredWidth: 44; horizontalAlignment: Text.AlignRight; color: Theme.subtext }
            }
            RowLayout {
                width: parent.width
                visible: Brightness.available
                Label { text: "Brightness"; Layout.preferredWidth: 220 }
                Slider { Layout.fillWidth: true; implicitHeight: 14; value: Brightness.value; onMoved: v => Brightness.set(v) }
                Label { text: Math.round(Brightness.value * 100); Layout.preferredWidth: 44; horizontalAlignment: Text.AlignRight; color: Theme.subtext }
            }
            Range { label: "Volume step (%)"; from: 1; to: 20; value: Config.controls.volumeStep; onChanged: v => Config.controls.volumeStep = v }
            Range { label: "Brightness step (%)"; from: 1; to: 20; value: Config.controls.brightnessStep; onChanged: v => Config.controls.brightnessStep = v }
            Switch { label: "Show the level in the bar when it changes"; on: Config.controls.osd; onToggled: Config.controls.osd = !Config.controls.osd }
            Note { text: "One step is one key press or one scroll. Keys: volume SUPER+] and SUPER+[ (or the volume keys), mute SUPER+SHIFT+M; brightness SUPER+SHIFT+] and SUPER+SHIFT+[. Scroll on the speaker in the bar, the Volume or Brightness widget, or the level strip itself." }
            Title { text: "When you step away" }
            Range { label: "Lock after (minutes)"; from: 0; to: 60; value: Config.idle.lockAfter; onChanged: v => Config.idle.lockAfter = v }
            Range { label: "Screen off after (minutes)"; from: 0; to: 60; value: Config.idle.screenOffAfter; onChanged: v => Config.idle.screenOffAfter = v }
            Note { text: "0 means never. Keep awake (in the control center) and playing video hold both off. If another program also does this (like hypridle), turn one of them off." }
            Title { text: "Night light" }
            Switch { label: "On"; on: Config.nightLight.enabled; onToggled: Config.nightLight.enabled = !Config.nightLight.enabled }
            Range { label: "Warmth (lower is warmer)"; from: 2500; to: 6000; step: 100; value: Config.nightLight.temperature; onChanged: v => Config.nightLight.temperature = v }
            Range { label: "Ease time (ms)"; from: 0; to: 3000; step: 100; value: Config.nightLight.fade; onChanged: v => Config.nightLight.fade = v }
            Note { text: "Uses hyprsunset. Turning it on, off or changing the warmth eases the colour over the ease time." }
            Title { text: "Power" }
            Switch { label: "Pick the power profile by itself"; on: Config.power.auto; onToggled: Config.power.auto ? Power.pick(Power.profile) : Power.setAuto() }
            Range { label: "Always saver at or below (% battery)"; from: 5; to: 50; step: 5; value: Config.power.lowAt; onChanged: v => Config.power.lowAt = v }
            Range { label: "Busy above (% CPU)"; from: 40; to: 95; step: 5; value: Config.power.busyAt; onChanged: v => Config.power.busyAt = v }
            Range { label: "Busy for (seconds)"; from: 5; to: 120; step: 5; value: Config.power.busyFor; onChanged: v => Config.power.busyFor = v }
            Note { text: "Now: " + Power.name + (Power.auto ? ", because " + Power.reason : ", picked by hand") + ". Auto: on battery, saver; plugged in, balanced; game mode or busy while plugged in, performance. Picking one in the control center turns auto off." }
            Title { text: "Game mode" }
            Switch { label: "Do not disturb while it's on"; on: Config.gameMode.quiet; onToggled: Config.gameMode.quiet = !Config.gameMode.quiet }
            Switch { label: "Performance profile while it's on"; on: Config.gameMode.performance; onToggled: Config.gameMode.performance = !Config.gameMode.performance }
            Switch { label: "Turn on by itself while a game uses gamemode"; on: Config.gameMode.auto; onToggled: Config.gameMode.auto = !Config.gameMode.auto }
            Field { label: "Pause these programs"; hint: "Names, with commas"; value: [...Config.gameMode.pause].join(", "); onEdited: v => Config.gameMode.pause = v.split(",").map(x => x.trim()).filter(x => x) }
            Note { text: "Game mode turns off animations, blur, shadows, rounding and gaps, lets full-screen games skip the compositor, stops the shell's system polling and keeps the screen awake, and asks gamemode (if installed) to tune the CPU and GPU. Paused programs carry on when it's off. Names are as in btop or 'ps -e', like codium or Discord." }
            Title { text: "Focus timer" }
            Range { label: "Length (minutes)"; from: 5; to: 120; step: 5; value: Config.timer.minutes; onChanged: v => Config.timer.minutes = v }
            Title { text: "Weather" }
            Field { label: "City"; hint: "Type a city and press Enter"; value: Config.weather.city; onEdited: v => Config.weather.city = v }
            Choice { options: ["celsius", "fahrenheit"]; labels: ({ celsius: "Celsius", fahrenheit: "Fahrenheit" }); value: Config.weather.units; onPicked: v => Config.weather.units = v }
            Label { width: parent.width; visible: Weather.error; text: Weather.error; color: Theme.error }
            Title { text: "Battery" }
            Switch { label: "Low battery warnings"; on: Config.battery.warnings; onToggled: Config.battery.warnings = !Config.battery.warnings }
            Title { text: "Programs" }
            Field { label: "Terminal"; hint: "foot"; value: Config.apps.terminal; onEdited: v => Config.apps.terminal = v }
            Field { label: "Log out"; value: Config.session.logout; onEdited: v => Config.session.logout = v }
            Field { label: "Sleep"; value: Config.session.suspend; onEdited: v => Config.session.suspend = v }
            Field { label: "Restart"; value: Config.session.reboot; onEdited: v => Config.session.reboot = v }
            Field { label: "Shut down"; value: Config.session.shutdown; onEdited: v => Config.session.shutdown = v }
        }
    }
    Component {
        id: keysPage
        Column {
            spacing: 12
            Title { text: "Keys" }
            Note { text: "Keys are set in hypr/keybinds.lua (apps, windows, workspaces) and hypr/shellbinds.lua (everything that uses the shell). The text after each key is what the key list shows; a * in front also puts it under Most used. docs/KEYS.md lists them all." }
            Switch {
                label: "Load every key from these dotfiles, not only the shell's"
                on: Config.keys.all
                onToggled: Config.keys.all = !Config.keys.all
            }
            Note { text: "While Hyprland runs another setup's config (like Caelestia's), its window and workspace keys have no text in the key list. On, the shell loads ours over them after every reload, so every key has its text. Turning it off takes effect after the next Hyprland reload (hyprctl reload)." }
            Row {
                spacing: 8
                Button { base: Theme.card; icon: "keyboard"; text: "Show every key"; onClicked: Panels.open("keys") }
                Button {
                    base: Theme.card; icon: "refresh"; text: "Load the keys again"
                    onClicked: Quickshell.execDetached(["hyprctl", "eval", `dofile("${Quickshell.shellPath(Config.keys.all ? "../hypr/keybinds.lua" : "../hypr/shellbinds.lua")}")`])
                }
            }
            Title { text: "The ones you'll use most" }
            Repeater {
                model: [["Launcher", "Super", "Space"], ["Command palette", "Super Shift", "Space"], ["Clipboard", "Super", "V"], ["Find a window", "Super", "Tab"], ["Side panel", "Super", "B"],
                    ["Control center", "Super", "A"], ["Notifications", "Super", "N"], ["Dashboard", "Super Shift", "A"], ["Settings", "Super", "K"], ["Every key", "Super", "/"],
                    ["Louder / quieter", "Super", "] ["], ["Brighter / dimmer", "Super Shift", "] ["], ["Mute", "Super Shift", "M"], ["Wallpapers", "Super Shift", "W"],
                    ["Hide the bar", "Super Shift", "B"], ["Power menu", "Super", "Esc"]]
                RowLayout {
                    required property var modelData
                    width: parent.width
                    Label { Layout.fillWidth: true; text: modelData[0] }
                    Repeater { model: modelData[1].split(" ").concat([modelData[2]]); Keycap { required property string modelData; text: modelData } }
                }
            }
        }
    }
}
