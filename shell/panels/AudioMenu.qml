import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.components
import qs.config
import qs.services

// Choose speakers and microphone, and set each app's volume
ColumnLayout {
    id: page
    signal back()
    spacing: 10
    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var outputs: nodes.filter(n => n.isSink && !n.isStream)
    readonly property var inputs: nodes.filter(n => !n.isSink && !n.isStream && !(n.name ?? "").endsWith(".monitor"))
    readonly property var apps: nodes.filter(n => n.isSink && n.isStream)
    PwObjectTracker { objects: page.nodes }

    component Heading: Label { font.bold: true; color: Theme.accent; topPadding: 4 }
    component Device: ListRow {
        required property var modelData
        property bool input
        readonly property bool chosen: modelData === (input ? Audio.source : Audio.sink)
        Layout.fillWidth: true
        implicitHeight: 46
        icon: input ? "mic" : modelData.properties["device.form-factor"] === "headphone" || modelData.properties["device.api"] === "bluez5" ? "headphones" : "speaker"
        title: modelData.description || modelData.nickname || modelData.name
        highlighted: chosen
        onClicked: if (input) Pipewire.preferredDefaultAudioSource = modelData; else Pipewire.preferredDefaultAudioSink = modelData
    }

    RowLayout {
        Button { icon: "arrow_back"; implicitWidth: 38; implicitHeight: 38; base: Theme.surface; onClicked: page.back() }
        Label { Layout.fillWidth: true; leftPadding: 6; text: "Sound"; font.pixelSize: Theme.fs + 5; font.bold: true }
    }
    Flickable {
        Layout.fillWidth: true
        Layout.fillHeight: true
        contentHeight: list.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ColumnLayout {
            id: list
            width: parent.width
            spacing: 6
            Heading { text: "Output" }
            Repeater { model: page.outputs; Device {} }
            Heading { text: "Input" }
            Repeater { model: page.inputs; Device { input: true } }
            Heading { text: "Apps"; visible: page.apps.length > 0 }
            Repeater {
                model: page.apps
                RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    Label { Layout.preferredWidth: 110; text: modelData.properties["application.name"] || modelData.description || modelData.name }
                    Slider {
                        Layout.fillWidth: true
                        implicitHeight: 28
                        icon: modelData.audio.muted ? "volume_off" : "volume_up"
                        value: modelData.audio.muted ? 0 : modelData.audio.volume
                        onMoved: v => { modelData.audio.muted = false; modelData.audio.volume = v; }
                    }
                }
            }
        }
    }
}
