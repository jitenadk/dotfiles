import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import qs.components
import qs.config
import qs.services

// Edits Config directly. Changes apply at once and are saved to settings.json.
Item {
    id: root
    property int page: 0
    FolderListModel { id: themes; folder: Qt.resolvedUrl("../themes"); nameFilters: ["*.json"]; showDirs: false }
    FolderListModel { id: widgets; folder: Qt.resolvedUrl("../widgets"); nameFilters: ["*.qml"]; showDirs: false }
    FolderListModel {
        id: papers
        folder: "file://" + Config.expand(Config.wallpaper.folder)
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        showDirs: false
    }

    component Title: Label { font.bold: true; font.pixelSize: Theme.fs + 2; color: Theme.accent; topPadding: 6 }
    component Choice: Row {
        id: choice
        property var options: []
        property string value
        signal picked(string v)
        spacing: 6
        Repeater {
            model: choice.options
            Button {
                required property string modelData
                base: Theme.surface; text: modelData; active: choice.value === modelData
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
        Label { text: range.label; Layout.preferredWidth: 170 }
        Slider {
            Layout.fillWidth: true
            implicitHeight: 22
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
        Label { text: field.label; Layout.preferredWidth: 170 }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 36
            radius: Math.min(height / 2, Theme.radius)
            color: Theme.surface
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
        Button { text: sw.on ? "On" : "Off"; active: sw.on; base: Theme.surface; implicitWidth: 60; onClicked: sw.toggled() }
    }

    Column {
        id: nav
        anchors { left: parent.left; top: parent.top; margins: 18 }
        width: 150
        spacing: 6
        Label { text: "Settings"; font.pixelSize: 22; font.bold: true; bottomPadding: 10 }
        Repeater {
            model: [["palette", "Look"], ["dock_to_left", "Bar"], ["widgets", "Widgets"], ["wallpaper", "Wallpaper"], ["tune", "Extras"]]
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
        anchors { left: nav.right; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 18; leftMargin: 24 }
        contentHeight: pages.item?.implicitHeight ?? 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Loader { id: pages; width: parent.width; sourceComponent: [look, barPage, widgetPage, paperPage, extras][root.page] }
    }

    Component {
        id: look
        Column {
            spacing: 12
            Title { text: "Theme" }
            Flow {
                width: parent.width; spacing: 6
                Button { base: Theme.surface; icon: "wallpaper"; text: "wallpaper"; active: Config.appearance.theme === "wallpaper"; onClicked: Config.appearance.theme = "wallpaper" }
                Repeater {
                    model: themes
                    Button {
                        required property string fileBaseName
                        base: Theme.surface; text: fileBaseName; active: Config.appearance.theme === fileBaseName
                        onClicked: Config.appearance.theme = fileBaseName
                    }
                }
            }
            Title { text: "Style" }
            Choice { options: ["Rubik", "Space Grotesk", "Readex Pro", "JetBrainsMono NF"]; value: Config.appearance.font; onPicked: v => Config.appearance.font = v }
            Range { label: "Font size"; from: 10; to: 18; value: Config.appearance.fontSize; onChanged: v => Config.appearance.fontSize = v }
            Range { label: "Corner rounding"; from: 0; to: 28; value: Config.appearance.rounding; onChanged: v => Config.appearance.rounding = v }
            Range { label: "Panel opacity"; from: 0.5; to: 1; step: 0.05; value: Config.appearance.opacity; onChanged: v => Config.appearance.opacity = v }
            Range { label: "Animation speed"; from: 0; to: 2; step: 0.1; value: Config.appearance.animationSpeed; onChanged: v => Config.appearance.animationSpeed = v }
            Title { text: "Screen frame" }
            Switch { label: "Show frame"; on: Config.frame.enabled; onToggled: Config.frame.enabled = !Config.frame.enabled }
            Range { label: "Thickness"; from: 2; to: 30; value: Config.frame.thickness; onChanged: v => Config.frame.thickness = v }
            Range { label: "Inner corners"; from: 0; to: 40; value: Config.frame.rounding; onChanged: v => Config.frame.rounding = v }
        }
    }
    Component {
        id: barPage
        Column {
            spacing: 12
            Title { text: "Position" }
            Choice { options: ["left", "right", "top", "bottom"]; value: Config.bar.position; onPicked: v => Config.bar.position = v }
            Title { text: "Size" }
            Range { label: "Thickness"; from: 36; to: 64; value: Config.bar.thickness; onChanged: v => Config.bar.thickness = v }
            Range { label: "Workspaces shown"; from: 3; to: 10; value: Config.bar.workspaces; onChanged: v => Config.bar.workspaces = v }
            Title { text: "Notifications" }
            Switch { label: "Do not disturb"; on: Config.notifications.doNotDisturb; onToggled: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb }
            Range { label: "Popup time (ms)"; from: 2000; to: 15000; step: 500; value: Config.notifications.timeout; onChanged: v => Config.notifications.timeout = v }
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
            Repeater {
                model: ["start", "center", "end"]
                Column {
                    id: sec
                    required property string modelData
                    width: wp.width
                    spacing: 6
                    Title { text: sec.modelData }
                    Flow {
                        width: parent.width; spacing: 6
                        Repeater {
                            model: Config.bar[sec.modelData]
                            Button {
                                required property string modelData
                                required property int index
                                base: Theme.surface; text: modelData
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
                Button { base: Theme.surface; icon: "arrow_back"; text: "Earlier"; onClicked: wp.move(-1) }
                Button { base: Theme.surface; icon: "arrow_forward"; text: "Later"; onClicked: wp.move(1) }
                Button { base: Theme.surface; icon: "delete"; text: "Remove"; tint: Theme.error; onClicked: { const i = wp.index; wp.index = -1; wp.edit(l => l.splice(i, 1)); } }
            }
            Title { text: "Add to " + wp.section }
            Flow {
                width: parent.width; spacing: 6
                Repeater {
                    model: widgets
                    Button { required property string fileBaseName; base: Theme.surface; icon: "add"; text: fileBaseName; onClicked: wp.edit(l => l.push(fileBaseName)) }
                }
            }
        }
    }
    Component {
        id: extras
        Column {
            spacing: 12
            Title { text: "Weather" }
            Field { label: "City"; hint: "Type a city and press Enter"; value: Config.weather.city; onEdited: v => Config.weather.city = v }
            Choice { options: ["celsius", "fahrenheit"]; value: Config.weather.units; onPicked: v => Config.weather.units = v }
            Label { width: parent.width; visible: Weather.error; text: Weather.error; color: Theme.error }
            Title { text: "Clock" }
            Switch { label: "24-hour clock"; on: Config.appearance.clock24; onToggled: Config.appearance.clock24 = !Config.appearance.clock24 }
            Title { text: "Night light" }
            Switch { label: "On"; on: Config.nightLight.enabled; onToggled: Config.nightLight.enabled = !Config.nightLight.enabled }
            Range { label: "Warmth (lower is warmer)"; from: 2500; to: 6000; step: 100; value: Config.nightLight.temperature; onChanged: v => Config.nightLight.temperature = v }
            Title { text: "Battery" }
            Switch { label: "Low battery warnings"; on: Config.battery.warnings; onToggled: Config.battery.warnings = !Config.battery.warnings }
        }
    }
    Component {
        id: paperPage
        Column {
            spacing: 12
            Switch { label: "Draw wallpaper"; on: Config.wallpaper.enabled; onToggled: Config.wallpaper.enabled = !Config.wallpaper.enabled }
            Switch { label: "Clock on the desktop"; on: Config.wallpaper.clock; onToggled: Config.wallpaper.clock = !Config.wallpaper.clock }
            Label { width: parent.width; text: "From " + Config.wallpaper.folder; color: Theme.subtext }
            Flow {
                width: parent.width; spacing: 10
                Repeater {
                    model: papers
                    Rectangle {
                        id: thumb
                        required property string filePath
                        width: 178; height: 108
                        radius: 8
                        color: Config.expand(Config.wallpaper.path) === filePath ? Theme.accent : Theme.surface
                        Image { anchors { fill: parent; margins: 4 } source: "file://" + thumb.filePath; sourceSize: Qt.size(356, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                        MouseArea { anchors.fill: parent; onClicked: Config.wallpaper.path = Config.shorten(thumb.filePath) }
                    }
                }
            }
        }
    }
}
