import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services

// The control center (SUPER+A, or click the status icons): toggles, sliders, quick actions,
// music and notifications. It also shows the Wi-Fi, Bluetooth and sound pages (Panels.query picks one).
Item {
    id: root
    property string page: Panels.query || "main"
    Connections { target: Panels; function onQueryChanged() { root.page = Panels.query || "main"; } }

    component Toggle: Button {
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: 54
        base: Theme.card
    }
    // A toggle with an arrow that opens its list
    component MenuToggle: Toggle {
        id: mt
        property string menu
        Button {
            anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
            implicitWidth: 30
            implicitHeight: 46
            icon: "chevron_right"
            tint: mt.fg
            onClicked: root.page = mt.menu
        }
    }

    Loader {
        anchors { fill: parent; margins: 18 }
        sourceComponent: root.page === "wifi" ? wifi : root.page === "bluetooth" ? bluetooth : root.page === "sound" ? sound : main
    }
    Component { id: wifi; WifiMenu { onBack: root.page = "main" } }
    Component { id: bluetooth; BluetoothMenu { onBack: root.page = "main" } }
    Component { id: sound; AudioMenu { onBack: root.page = "main" } }

    Component {
        id: main
        ColumnLayout {
            spacing: 12
            SystemClock { id: clock; precision: SystemClock.Minutes }
            RowLayout {
                Column {
                    Layout.fillWidth: true
                    Label { text: Qt.formatDateTime(clock.date, "HH:mm"); font.pixelSize: 34; font.bold: true; color: Theme.accent }
                    Label { text: Qt.formatDateTime(clock.date, "dddd, d MMMM"); color: Theme.subtext }
                }
                Button { icon: "settings"; base: Theme.card; implicitWidth: 42; implicitHeight: 42; onClicked: Panels.toggle("settings") }
                Button { icon: "power_settings_new"; tint: Theme.error; base: Theme.card; implicitWidth: 42; implicitHeight: 42; onClicked: Panels.toggle("session") }
            }
            GridLayout {
                columns: 2; columnSpacing: 8; rowSpacing: 8
                MenuToggle { menu: "wifi"; icon: Net.icon; text: Net.name.slice(0, 12); active: Net.wired || Net.active !== null; onClicked: Net.toggleWifi() }
                MenuToggle { menu: "bluetooth"; icon: Net.btIcon; text: (Net.btDevice?.name ?? "Bluetooth").slice(0, 12); active: Net.bluetooth; onClicked: Net.toggleBluetooth() }
                Toggle { icon: Audio.micMuted ? "mic_off" : "mic"; text: "Microphone"; active: !Audio.micMuted; onClicked: Audio.toggleMic() }
                Toggle {
                    icon: "do_not_disturb_on"; text: "Quiet"
                    active: Config.notifications.doNotDisturb
                    onClicked: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb
                }
                Toggle {
                    icon: "nightlight"; text: "Night light"
                    active: Config.nightLight.enabled
                    onClicked: Config.nightLight.enabled = !Config.nightLight.enabled
                }
                Toggle { icon: "coffee"; text: "Keep awake"; active: Toggles.keepAwake; onClicked: Toggles.keepAwake = !Toggles.keepAwake }
                Toggle { icon: "sports_esports"; text: "Game mode"; active: Toggles.gameMode; onClicked: Toggles.gameMode = !Toggles.gameMode }
                Toggle { icon: "hide_source"; text: "Hide the bar"; active: Panels.barHidden; onClicked: Panels.barHidden = !Panels.barHidden }
            }
            // Power profile. Auto follows the charger, the battery, game mode and how busy the CPU is.
            // Hidden when the computer has no power profiles service.
            ColumnLayout {
                visible: Power.available
                spacing: 6
                RowLayout {
                    spacing: 6
                    Repeater {
                        // Only the profiles this computer has (Power.choices)
                        model: [{ p: -1, icon: "auto_mode", name: "Auto" }].concat(Power.choices.map(p => ({ p: p, icon: Power.icons[p], name: Power.names[p] })))
                        Button {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            implicitHeight: 40
                            base: Theme.card
                            icon: modelData.icon
                            tip: modelData.name
                            text: modelData.p === -1 ? "Auto" : ""
                            active: modelData.p === -1 ? Power.auto : Power.profile === modelData.p
                            onClicked: modelData.p === -1 ? Power.setAuto() : Power.pick(modelData.p)
                        }
                    }
                }
                Label {
                    Layout.fillWidth: true
                    text: Power.name + (Power.auto ? "  ·  auto, " + Power.reason : "  ·  picked by hand")
                        + (Power.firmware ? "  ·  firmware: " + Power.firmware : "") + (Power.degraded ? "  ·  held back: " + Power.degraded : "")
                    color: Theme.subtext
                    font.pixelSize: Theme.fs - 2
                    horizontalAlignment: Text.AlignHCenter
                }
            }
            RowLayout {
                spacing: 6
                Slider { Layout.fillWidth: true; icon: Audio.icon; value: Audio.muted ? 0 : Audio.volume; onMoved: v => Audio.setVolume(v) }
                Button { icon: "tune"; implicitWidth: 34; base: Theme.card; onClicked: root.page = "sound" }
            }
            Slider { Layout.fillWidth: true; visible: Brightness.available; icon: "brightness_medium"; value: Brightness.value; onMoved: v => Brightness.set(v) }
            // Microphone level, while the microphone is on (like the warmth below)
            Slider { Layout.fillWidth: true; visible: Audio.source !== null && !Audio.micMuted; icon: "mic"; value: Audio.micVolume; onMoved: v => Audio.setMicVolume(v) }
            // Warmth, while the night light is on (left is warmer)
            Slider {
                Layout.fillWidth: true
                visible: Config.nightLight.enabled
                icon: "nightlight"
                value: (6000 - Config.nightLight.temperature) / 3500
                onMoved: v => Config.nightLight.temperature = Math.round((6000 - v * 3500) / 100) * 100
            }
            // Quick actions. The panel closes first, so it isn't in the picture.
            RowLayout {
                spacing: 6
                readonly property string scripts: Quickshell.shellPath("../hypr/scripts/")
                component Action: Button {
                    property var run
                    property bool keep: false
                    Layout.fillWidth: true
                    implicitHeight: 40
                    base: Theme.card
                    onClicked: { if (!keep) Panels.close(); run(); }
                }
                Action { icon: "screenshot_region"; run: () => Quickshell.execDetached(["sh", "-c", "sleep 0.4; exec \"$0\" area", parent.scripts + "screenshot.sh"]) }
                Action { icon: Toggles.recording ? "stop_circle" : "screen_record"; tint: Toggles.recording ? Theme.error : Theme.text; run: () => Toggles.toggleRecording() }
                Action { icon: "colorize"; run: () => Quickshell.execDetached(["sh", "-c", "sleep 0.4; hyprpicker -a"]) }
                Action { icon: "wallpaper"; keep: true; run: () => Panels.open("wallpapers") }
                Action { icon: Config.sidebar.side === "left" ? "left_panel_open" : "right_panel_open"; keep: true; run: () => Panels.open("sidebar") }
                Action { icon: "keyboard"; keep: true; run: () => Panels.open("keys") }
                Action { icon: "lock"; run: () => LockState.locked = true }
            }
            Shaped {
                Layout.fillWidth: true
                visible: Player.active !== null
                implicitHeight: 84
                radius: Theme.radius
                color: Theme.card
                clip: true
                Image { id: art; x: 12; y: 12; width: 60; height: 60; source: Player.active?.trackArtUrl ?? ""; sourceSize: Qt.size(120, 120); fillMode: Image.PreserveAspectCrop }
                Icon { anchors.centerIn: art; visible: art.status !== Image.Ready; text: "music_note"; size: 30; color: Theme.accent }
                Column {
                    anchors { left: art.right; right: controls.left; margins: 10; verticalCenter: parent.verticalCenter }
                    Label { width: parent.width; text: Player.title; font.bold: true }
                    Label { width: parent.width; text: Player.artist; color: Theme.subtext }
                }
                Row {
                    id: controls
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    Button { implicitWidth: 34; icon: "skip_previous"; onClicked: Player.active.previous() }
                    Button { implicitWidth: 34; icon: Player.active?.isPlaying ? "pause" : "play_arrow"; active: true; onClicked: Player.active.togglePlaying() }
                    Button { implicitWidth: 34; icon: "skip_next"; onClicked: Player.active.next() }
                }
            }
            RowLayout {
                Label { Layout.fillWidth: true; text: "Notifications"; font.bold: true }
                Button { visible: Notifs.all.length > 0; text: "Clear"; implicitHeight: 28; onClicked: Notifs.clear() }
            }
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 8
                model: Notifs.all
                delegate: NotificationCard { required property var modelData; notif: modelData; width: ListView.view.width }
                Label { anchors.centerIn: parent; visible: parent.count === 0; text: "All caught up"; color: Theme.subtext }
            }
        }
    }
}
