import QtQuick
import QtQuick.Effects
import Quickshell
import qs.components
import qs.config
import qs.services

// What one monitor shows while locked: wallpaper, time and date, password box
Item {
    id: root
    required property var lock
    SystemClock { id: clock; precision: SystemClock.Seconds }

    // Wallpaper, softly blurred and darkened toward the bottom
    Image {
        id: paper
        anchors.fill: parent
        source: Config.wallpaper.path ? "file://" + Config.expand(Config.wallpaper.path) : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(parent.width, 0)
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: paper
        blurEnabled: true
        blur: 0.7
        blurMax: 48
        brightness: -0.12
        saturation: 0.1
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.35; color: "transparent" }
            GradientStop { position: 1.0; color: Qt.alpha(Theme.bg, 0.85) }
        }
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0
        scale: 0.97
        Component.onCompleted: { opacity = 1; scale = 1; }
        Behavior on opacity { NumberAnimation { duration: Theme.dur(500); easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.dur(500); easing.type: Easing.OutCubic } }

        // Time and date
        Column {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: parent.height * 0.18 }
            spacing: 0
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(clock.date, Config.appearance.clock24 ? "HH:mm" : "h:mm")
                font.pixelSize: Math.min(180, root.height * 0.17)
                font.weight: Font.Light
                color: Theme.text
                layer.enabled: true
                layer.effect: MultiEffect { shadowEnabled: true; shadowBlur: 0.8; shadowOpacity: 0.5 }
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: date.implicitWidth + 36; height: 38; radius: 19
                color: Qt.alpha(Theme.bg, 0.55)
                Label { id: date; anchors.centerIn: parent; text: Qt.formatDate(clock.date, "dddd, d MMMM"); font.pixelSize: Theme.fs + 3; color: Theme.accent }
            }
        }

        // Password box
        Column {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * 0.14 }
            spacing: 12
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Hi, " + Quickshell.env("USER")
                color: Theme.subtext
            }
            Rectangle {
                id: box
                width: 340; height: 56
                radius: 28
                color: Qt.alpha(Theme.bg, 0.75)
                border { width: 2; color: root.lock.message ? Theme.error : input.text ? Theme.accent : Qt.alpha(Theme.text, 0.15) }
                Behavior on border.color { ColorAnimation { duration: Theme.dur(200) } }

                // Shake on a wrong password
                property int fails: root.lock.fails
                onFailsChanged: if (fails > 0) shake.restart()
                transform: Translate { id: nudge }
                SequentialAnimation {
                    id: shake
                    NumberAnimation { target: nudge; property: "x"; to: -14; duration: 50 }
                    NumberAnimation { target: nudge; property: "x"; to: 12; duration: 70 }
                    NumberAnimation { target: nudge; property: "x"; to: -8; duration: 70 }
                    NumberAnimation { target: nudge; property: "x"; to: 0; duration: 60 }
                }

                Icon { id: key; x: 18; anchors.verticalCenter: parent.verticalCenter; text: "lock"; color: Theme.accent; filled: true }
                TextInput {
                    id: input
                    anchors { left: key.right; right: go.left; margins: 12; top: parent.top; bottom: parent.bottom }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    font { family: Config.appearance.font; pixelSize: Theme.fs + 3; letterSpacing: 2 }
                    color: Theme.text
                    clip: true
                    enabled: !root.lock.checking
                    focus: true
                    text: root.lock.password
                    onTextEdited: { root.lock.password = text; root.lock.message = ""; }
                    onAccepted: root.lock.submit()
                    Keys.onEscapePressed: root.lock.password = ""
                    Component.onCompleted: forceActiveFocus()
                    Label {
                        anchors.fill: parent
                        visible: !parent.text
                        text: root.lock.checking ? "Checking…" : "Password"
                        color: Theme.subtext
                        font.letterSpacing: 0
                    }
                }
                Button {
                    id: go
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    implicitWidth: 40; implicitHeight: 40
                    icon: root.lock.checking ? "hourglass_top" : "arrow_forward"
                    active: input.text.length > 0
                    onClicked: root.lock.submit()
                }
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                height: 20
                text: root.lock.message
                color: Theme.error
            }
        }

        // Battery, bottom right
        Row {
            visible: Battery.present
            anchors { right: parent.right; bottom: parent.bottom; margins: 28 }
            spacing: 6
            Icon { text: Battery.charging ? "battery_charging_full" : "battery_full"; color: Theme.subtext; filled: true }
            Label { text: Battery.percent + "%"; color: Theme.subtext }
        }
    }
}
