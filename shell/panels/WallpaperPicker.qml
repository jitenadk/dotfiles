import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services

// The wallpaper picker (SUPER+SHIFT+W): a strip of pictures from Config.wallpaper.folder.
// ← → (or scroll) to look, Enter or a click to set it, type to search by file name.
// The strip goes round: past the last picture comes the first again.
// The panel stays open, so you can try a few. How the new one comes in: Config.wallpaper.transition.
Item {
    id: root
    readonly property string now: Config.expand(Config.wallpaper.path)
    readonly property string term: search.text.trim().toLowerCase()
    readonly property var shown: Wallpapers.files.filter(f => !term || Wallpapers.name(f).toLowerCase().includes(term))
    function apply() { if (strip.currentIndex >= 0 && shown.length) Wallpapers.set(shown[strip.currentIndex]); }
    function move(by: int) { if (shown.length > 1) by > 0 ? strip.incrementCurrentIndex() : strip.decrementCurrentIndex(); }
    // Start on the wallpaper you have now
    Component.onCompleted: Qt.callLater(() => { const i = Math.max(0, shown.indexOf(now)); strip.positionViewAtIndex(i, PathView.Center); strip.currentIndex = i; })
    onTermChanged: strip.currentIndex = 0

    ColumnLayout {
        anchors { fill: parent; margins: 18 }
        spacing: 12
        RowLayout {
            spacing: 12
            Icon { text: "wallpaper"; size: 26; color: Theme.accent }
            Label { text: "Wallpapers"; font.pixelSize: Theme.fs + 6; font.weight: Font.DemiBold }
            Label { text: root.shown.length + (root.term ? " of " + Wallpapers.count : ""); color: Theme.subtext }
            Shaped {
                Layout.fillWidth: true
                implicitHeight: 38
                radius: Theme.radius
                color: Theme.card
                TextInput {
                    id: search
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    font { family: Config.appearance.font; pixelSize: Theme.fs + 1 }
                    focus: true
                    Component.onCompleted: forceActiveFocus()
                    Keys.onEscapePressed: Panels.close()
                    Keys.onLeftPressed: root.move(-1)
                    Keys.onRightPressed: root.move(1)
                    Keys.onUpPressed: root.move(-1)
                    Keys.onDownPressed: root.move(1)
                    Keys.onReturnPressed: root.apply()
                    Keys.onEnterPressed: root.apply()
                    Keys.onTabPressed: root.move(1)
                    Keys.onBacktabPressed: root.move(-1)
                    Label { anchors.fill: parent; visible: !parent.text; text: "Search by name, or ← → and Enter"; color: Theme.subtext; font.pixelSize: Theme.fs + 1 }
                }
            }
            Button { base: Theme.card; icon: "shuffle"; tip: "A random one"; onClicked: { Wallpapers.random(); strip.currentIndex = root.shown.indexOf(Wallpapers.path(Wallpapers.index)); } }
            Button {
                base: Theme.card
                icon: ["blur_circular", "gradient", "swipe_left"][["grow", "fade", "slide"].indexOf(Config.wallpaper.transition)] ?? "blur_circular"
                text: Config.wallpaper.transition
                onClicked: { const t = ["grow", "fade", "slide"]; Config.wallpaper.transition = t[(t.indexOf(Config.wallpaper.transition) + 1) % t.length]; }
            }
        }

        // The strip, a loop. The chosen picture sits in the middle, bigger; the rest lean back.
        PathView {
            id: strip
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: root.shown
            clip: true
            readonly property real cardW: Math.min(320, height * 1.7)
            readonly property real step: cardW + 14
            // As many as fit, plus one cut off at each side, so cards slide in and out of view
            pathItemCount: Math.min(root.shown.length, Math.ceil(width / step) + 2)
            readonly property real length: Math.max(1, pathItemCount) * step
            path: Path {
                startX: strip.width / 2 - strip.length / 2; startY: strip.height / 2
                PathLine { x: strip.width / 2 + strip.length / 2; y: strip.height / 2 }
            }
            preferredHighlightBegin: 0.5
            preferredHighlightEnd: 0.5
            highlightRangeMode: PathView.StrictlyEnforceRange
            highlightMoveDuration: Theme.dur(380)
            snapMode: PathView.SnapToItem
            interactive: root.shown.length > 1
            cacheItemCount: 4
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: e => root.move((e.angleDelta.y || -e.angleDelta.x) > 0 ? -1 : 1)
            }
            delegate: Item {
                id: card
                required property string modelData
                required property int index
                readonly property bool chosen: PathView.isCurrentItem
                readonly property bool isNow: modelData === root.now
                width: strip.cardW
                height: strip.height
                z: chosen ? 1 : 0
                scale: chosen ? 1 : 0.84
                opacity: chosen ? 1 : hover.hovered ? 0.9 : 0.6
                Behavior on scale { NumberAnimation { duration: Theme.dur(420); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                Behavior on opacity { NumberAnimation { duration: Theme.dur(250) } }

                Shaped {
                    id: frame
                    anchors { fill: parent; bottomMargin: 26 }
                    radius: Theme.radius + 4
                    color: card.chosen ? Theme.accent : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.dur(200) } }
                    Item {
                        id: pic
                        anchors { fill: parent; margins: card.chosen ? 3 : 0 }
                        Behavior on anchors.margins { NumberAnimation { duration: Theme.dur(200) } }
                        Image {
                            id: img
                            anchors.fill: parent
                            source: "file://" + card.modelData
                            sourceSize: Qt.size(strip.cardW * 1.5, 0)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            opacity: status === Image.Ready ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: Theme.dur(300) } }
                            layer.enabled: true
                            layer.effect: MultiEffect { maskEnabled: true; maskSource: mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
                        }
                        Shaped { id: mask; anchors.fill: parent; radius: frame.radius - 2; visible: false; layer.enabled: true; color: "white" }
                        Shaped { anchors.fill: parent; radius: frame.radius - 2; color: Theme.card; visible: img.status !== Image.Ready
                            Icon { anchors.centerIn: parent; text: "image"; color: Theme.subtext } }
                    }
                    // The one you have now
                    Shaped {
                        visible: card.isNow
                        anchors { right: parent.right; top: parent.top; margins: 10 }
                        width: 30; height: 30; radius: 15
                        color: Theme.accent
                        Icon { anchors.centerIn: parent; text: "check"; color: Theme.onAccent; size: Theme.fs + 4 }
                    }
                }
                Label {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Wallpapers.name(card.modelData)
                    color: card.chosen ? Theme.text : Theme.subtext
                    font.pixelSize: Theme.fs - 1
                }
                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: { strip.currentIndex = card.index; root.apply(); } }
            }
            Label {
                anchors.centerIn: parent
                visible: root.shown.length === 0
                text: Wallpapers.count ? "No picture is called that" : "No pictures in " + Config.wallpaper.folder + " (Settings > Desktop)"
                color: Theme.subtext
            }
        }
    }
}
