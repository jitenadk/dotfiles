pragma Singleton
import QtQuick
import Quickshell
import qs.config

// The hover card: which bar widget the mouse is on, and what card it shows.
// Widgets ask for one with components/HoverTip.qml; panels/HoverCard.qml draws it.
Singleton {
    id: root
    property Item target: null          // the widget the card points at
    property Component card: null
    property string text: ""            // a plain tip, when there is no card
    property var window: null           // the window the widget is in
    property bool overCard: false       // the mouse moved onto the card itself
    property var wanted: null

    function enter(item, win, comp, tip) {
        wanted = { item, win, comp, tip };
        leaveTimer.stop();
        // Already showing one: move straight over. Otherwise wait a moment first.
        if (target) take(); else enterTimer.restart();
    }
    function leave(item) {
        if (wanted?.item === item) { wanted = null; enterTimer.stop(); }
        leaveTimer.restart();
    }
    function take() {
        if (!wanted || !Config.hover.enabled) return;
        card = wanted.comp; text = wanted.tip; window = wanted.win; target = wanted.item;
    }
    function hide() { target = null; wanted = null; enterTimer.stop(); }
    onOverCardChanged: if (!overCard) leaveTimer.restart()

    Timer { id: enterTimer; interval: Config.hover.delay; onTriggered: root.take() }
    Timer { id: leaveTimer; interval: 220; onTriggered: if (!root.overCard && !root.wanted) root.hide() }
    Connections { target: Panels; function onCurrentChanged() { root.hide(); } }
}
