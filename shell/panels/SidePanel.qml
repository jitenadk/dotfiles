import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

// Slides in from the side of the screen: notifications, to-do and notes, the focus timer
// and the computer. Tabs: inbox, notes, focus, system (Panels.open("sidebar", tab)).
Item {
    id: root
    property bool open: false
    readonly property bool onLeft: Config.sidebar.side === "left"
    readonly property var tabs: [["inbox", "inbox", "Inbox"], ["notes", "checklist", "Notes"], ["focus", "timer", "Focus"], ["system", "monitoring", "System"]]
    property string tab: "inbox"
    readonly property int index: Math.max(0, tabs.findIndex(t => t[0] === tab))
    onOpenChanged: { if (open && Panels.query) tab = Panels.query; if (!open) Notes.save(); }
    Connections { target: Panels; function onQueryChanged() { if (root.open && Panels.query) root.tab = Panels.query; } }

    readonly property real gap: 10
    width: Math.min(Config.sidebar.width, (parent?.width ?? 800) - 40)
    y: Config.inset("top") + gap
    height: (parent?.height ?? 0) - y - Config.inset("bottom") - gap
    // 0 = off screen, 1 = in. Opens with a spring, leaves quickly.
    property real shown: open ? 1 : 0
    Behavior on shown { NumberAnimation { duration: Theme.dur(root.open ? 600 : 280); easing.type: Easing.BezierSpline; easing.bezierCurve: root.open ? Theme.spring : Theme.exit } }
    readonly property real restX: onLeft ? Config.inset("left") + gap : (parent?.width ?? 0) - width - Config.inset("right") - gap
    readonly property real offX: onLeft ? -width - 40 : (parent?.width ?? 0) + 40
    x: offX + (restX - offX) * shown
    visible: shown > 0.002

    Glass { anchors.fill: parent; radius: Theme.radius + 10; flip: !root.onLeft }
    MouseArea { anchors.fill: parent }   // clicks inside don't close it

    ColumnLayout {
        anchors { fill: parent; margins: 16 }
        spacing: 14

        // Tabs, with a blob that slides to the chosen one
        Item {
            Layout.fillWidth: true
            implicitHeight: 46
            Shaped { anchors.fill: parent; radius: Theme.radius; color: Theme.tint }
            Shaped {
                width: parent.width / root.tabs.length - 6
                height: parent.height - 6
                y: 3
                x: 3 + root.index * parent.width / root.tabs.length
                radius: Theme.radius - 2
                color: Theme.accent
                Behavior on x { NumberAnimation { duration: Theme.dur(420); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
            }
            Row {
                anchors.fill: parent
                Repeater {
                    model: root.tabs
                    Item {
                        required property var modelData
                        required property int index
                        readonly property bool on: root.index === index
                        width: parent.width / root.tabs.length
                        height: parent.height
                        Row {
                            anchors.centerIn: parent
                            spacing: 6
                            Icon { text: modelData[1]; size: Theme.fs + 5; color: parent.parent.on ? Theme.onAccent : Theme.subtext; filled: parent.parent.on }
                            Label { text: modelData[2]; color: parent.parent.on ? Theme.onAccent : Theme.subtext; font.weight: Font.DemiBold; font.pixelSize: Theme.fs - 1; anchors.verticalCenter: parent.verticalCenter }
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.tab = modelData[0] }
                    }
                }
            }
        }

        Loader {
            id: page
            Layout.fillWidth: true
            Layout.fillHeight: true
            active: root.visible
            sourceComponent: [inboxPage, notesPage, focusPage, systemPage][root.index]
            // A new tab rises in
            onLoaded: { rise.restart(); }
            transform: Translate { id: lift }
            ParallelAnimation {
                id: rise
                NumberAnimation { target: page; property: "opacity"; from: 0; to: 1; duration: Theme.dur(220) }
                NumberAnimation { target: lift; property: "y"; from: 14; to: 0; duration: Theme.dur(460); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring }
            }
        }
    }

    component Heading: Label { font.pixelSize: Theme.fs + 4; font.weight: Font.DemiBold }

    // ---- Inbox: notifications, by app
    Component {
        id: inboxPage
        ColumnLayout {
            id: inboxColumn
            spacing: 10
            readonly property var groups: {
                const m = new Map();
                for (const n of Notifs.all) {
                    const k = n.appName || "Other";
                    if (!m.has(k)) m.set(k, { app: k, icon: n.appIcon, items: [] });
                    m.get(k).items.push(n);
                }
                return [...m.values()];
            }
            RowLayout {
                Heading { Layout.fillWidth: true; text: "Notifications" }
                Button {
                    icon: Config.notifications.doNotDisturb ? "notifications_off" : "notifications_active"
                    active: Config.notifications.doNotDisturb
                    implicitWidth: 36
                    onClicked: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb
                }
                Button { visible: Notifs.all.length > 0; text: "Clear all"; base: Theme.card; implicitHeight: 32; onClicked: Notifs.clear() }
            }
            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: list.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                Column {
                    id: list
                    width: parent.width
                    spacing: 16
                    Repeater {
                        model: inboxColumn.groups
                        Column {
                            id: group
                            required property var modelData
                            width: list.width
                            spacing: 6
                            RowLayout {
                                width: parent.width
                                IconImage { implicitSize: 18; source: group.modelData.icon ? Quickshell.iconPath(group.modelData.icon, true) : ""; visible: source != "" }
                                Label { text: group.modelData.app; font.weight: Font.DemiBold; color: Theme.subtext }
                                Label { text: group.modelData.items.length; color: Theme.accent; font.family: Theme.mono }
                                Item { Layout.fillWidth: true }
                                Button { icon: "close"; implicitWidth: 28; implicitHeight: 28; onClicked: { for (const n of group.modelData.items) n.dismiss(); } }
                            }
                            Repeater {
                                model: group.modelData.items
                                NotificationCard { required property var modelData; notif: modelData; width: group.width }
                            }
                        }
                    }
                }
                Column {
                    anchors.centerIn: parent
                    visible: Notifs.all.length === 0
                    spacing: 8
                    Icon { anchors.horizontalCenter: parent.horizontalCenter; text: Config.notifications.doNotDisturb ? "notifications_paused" : "done_all"; size: 52; color: Theme.subtext }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: "All caught up"; color: Theme.subtext }
                }
            }
        }
    }

    // ---- Notes: the to-do list on top, the notes below, and a handle between them to drag.
    // Both are saved on this computer as you go (services/Todo.qml, services/Notes.qml).
    Component {
        id: notesPage
        ColumnLayout {
            id: notesColumn
            spacing: 0
            property bool armed: false
            // Height the two boxes share (the handle sits between them)
            readonly property real room: height - handle.height
            readonly property real total: Todo.left + Todo.finished

            // ---- To do
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: false
                Layout.preferredHeight: notesColumn.room * Todo.split
                Layout.maximumHeight: notesColumn.room * Todo.split
                spacing: 8
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Icon { text: "checklist"; color: Theme.accent; size: Theme.fs + 8 }
                    Heading { text: "To do" }
                    Item { Layout.fillWidth: true }
                    // n left, or a tick when everything is done
                    Shaped {
                        visible: notesColumn.total > 0
                        implicitHeight: 24; implicitWidth: leftText.implicitWidth + 18
                        radius: 12
                        color: Todo.left ? Theme.tint : Qt.alpha(Theme.accent, 0.2)
                        Label {
                            id: leftText
                            anchors.centerIn: parent
                            text: Todo.left ? Todo.left + " left" : "All done"
                            color: Todo.left ? Theme.subtext : Theme.accent
                            font { pixelSize: Theme.fs - 2; weight: Font.DemiBold }
                        }
                    }
                    Button {
                        visible: Todo.finished > 0
                        icon: "done_all"; implicitWidth: 34; implicitHeight: 30
                        tip: "Clear the " + Todo.finished + " done"
                        onClicked: Todo.clearDone()
                    }
                }
                // How much is done
                Rectangle {
                    Layout.fillWidth: true
                    visible: notesColumn.total > 0
                    implicitHeight: 4; radius: 2
                    color: Theme.tint
                    Rectangle {
                        height: parent.height; radius: 2
                        width: parent.width * (notesColumn.total ? Todo.finished / notesColumn.total : 0)
                        color: Theme.accent
                        Behavior on width { NumberAnimation { duration: Theme.dur(500); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                    }
                }
                // One card: the new task field, then the tasks
                Shaped {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radius
                    color: Theme.card
                    ColumnLayout {
                        anchors { fill: parent; margins: 4 }
                        spacing: 0
                        // New task
                        Shaped {
                            Layout.fillWidth: true
                            implicitHeight: 40
                            radius: Theme.radius - 2
                            color: newTask.activeFocus ? Theme.tint : "transparent"
                            Behavior on color { ColorAnimation { duration: Theme.dur(150) } }
                            Icon { id: plus; x: 10; anchors.verticalCenter: parent.verticalCenter; text: "add"; size: Theme.fs + 6; color: newTask.text ? Theme.accent : Theme.subtext }
                            TextInput {
                                id: newTask
                                anchors { left: plus.right; leftMargin: 8; right: enterHint.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                                color: Theme.text
                                selectionColor: Theme.accent; selectedTextColor: Theme.onAccent
                                font { family: Config.appearance.font; pixelSize: Theme.fs + 1 }
                                clip: true
                                Component.onCompleted: forceActiveFocus()
                                function save() { Todo.add(text); text = ""; list.positionViewAtBeginning(); }
                                Keys.onReturnPressed: save()
                                Keys.onEnterPressed: save()
                                Keys.onDownPressed: if (Todo.tasks.count) { list.currentIndex = 0; list.forceActiveFocus(); }
                                Label { anchors.fill: parent; visible: !parent.text; text: "Add a task"; color: Theme.subtext; font.pixelSize: Theme.fs + 1 }
                            }
                            Label { id: enterHint; anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                                text: "↵"; color: Theme.subtext; opacity: newTask.text ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Theme.dur(150) } } }
                        }
                        Rectangle { Layout.fillWidth: true; Layout.leftMargin: 10; Layout.rightMargin: 10; implicitHeight: 1; color: Theme.stroke; visible: Todo.tasks.count > 0 }
                        // The tasks. Keys: ↓ from the field comes here, ↑ ↓ move, Space ticks, Enter changes
                        // the text, Delete removes, ↑ at the top goes back to the field.
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.topMargin: 4
                            ListView {
                                id: list
                                anchors.fill: parent
                                clip: true
                                spacing: 2
                                currentIndex: -1
                                keyNavigationEnabled: true
                                highlightMoveDuration: 0
                                Keys.onUpPressed: e => { if (currentIndex <= 0) newTask.forceActiveFocus(); else decrementCurrentIndex(); }
                                // The ticked task moves; the selection stays where it was, on the next one
                                Keys.onSpacePressed: { const i = currentIndex; Todo.toggle(i); currentIndex = i; }
                                Keys.onReturnPressed: currentItem?.startEdit()
                                Keys.onEnterPressed: currentItem?.startEdit()
                                Keys.onDeletePressed: { const i = currentIndex; Todo.remove(i); currentIndex = Math.min(i, count - 1); if (count === 0) newTask.forceActiveFocus(); }
                                onActiveFocusChanged: if (!activeFocus && !(currentItem?.editing)) currentIndex = -1
                                model: Todo.tasks
                                boundsBehavior: Flickable.StopAtBounds
                                section.property: "done"
                                section.delegate: Item {
                                    required property string section
                                    width: ListView.view.width
                                    height: section === "true" ? 30 : 0
                                    visible: section === "true"
                                    Label { anchors { left: parent.left; leftMargin: 6; bottom: parent.bottom; bottomMargin: 6 }
                                        text: "DONE"; color: Theme.subtext; font { pixelSize: Theme.fs - 3; weight: Font.DemiBold; letterSpacing: 2 } }
                                }
                                add: Transition {
                                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.dur(220) }
                                    NumberAnimation { property: "scale"; from: 0.9; to: 1; duration: Theme.dur(380); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring }
                                }
                                remove: Transition {
                                    NumberAnimation { property: "opacity"; to: 0; duration: Theme.dur(160) }
                                    NumberAnimation { property: "x"; to: 30; duration: Theme.dur(160) }
                                }
                                displaced: Transition { NumberAnimation { properties: "y"; duration: Theme.dur(380); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                                move: Transition { NumberAnimation { properties: "y"; duration: Theme.dur(420); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                                delegate: Item {
                                    id: task
                                    required property int index
                                    required property string text
                                    required property bool done
                                    required property real added
                                    width: ListView.view.width
                                    height: 40
                                    property bool editing: false
                                    readonly property bool picked: ListView.isCurrentItem && list.activeFocus
                                    function startEdit() { editing = true; field.forceActiveFocus(); field.cursorPosition = field.text.length; }
                                    Shaped {
                                        anchors.fill: parent
                                        radius: Theme.radius - 2
                                        color: hover.hovered || task.editing || task.picked ? Theme.tint : "transparent"
                                        border { width: task.picked ? 1 : 0; color: Qt.alpha(Theme.accent, 0.5) }
                                        Behavior on color { ColorAnimation { duration: Theme.dur(120) } }
                                    }
                                    HoverHandler { id: hover }
                                    // The tick
                                    Rectangle {
                                        id: box
                                        x: 10; anchors.verticalCenter: parent.verticalCenter
                                        width: 20; height: 20; radius: 10
                                        color: task.done ? Theme.accent : "transparent"
                                        border { width: 2; color: task.done ? Theme.accent : boxArea.containsMouse ? Theme.accent : Qt.alpha(Theme.subtext, 0.8) }
                                        Behavior on color { ColorAnimation { duration: Theme.dur(160) } }
                                        Icon {
                                            anchors.centerIn: parent
                                            text: "check"; size: 15; color: Theme.onAccent
                                            font.variableAxes: ({ "wght": 700 })
                                            scale: task.done ? 1 : 0
                                            Behavior on scale { NumberAnimation { duration: Theme.dur(360); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } }
                                        }
                                        MouseArea { id: boxArea; anchors { fill: parent; margins: -8 } hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Todo.toggle(task.index) }
                                    }
                                    // The text: click it to change it, Enter to keep, Esc to undo, empty to delete
                                    TextInput {
                                        id: field
                                        anchors { left: box.right; leftMargin: 12; right: side.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                                        text: task.text
                                        readOnly: !task.editing
                                        color: task.done ? Theme.subtext : Theme.text
                                        Behavior on color { ColorAnimation { duration: Theme.dur(160) } }
                                        selectionColor: Theme.accent; selectedTextColor: Theme.onAccent
                                        font { family: Config.appearance.font; pixelSize: Theme.fs + 1 }
                                        clip: true
                                        onActiveFocusChanged: if (!activeFocus && task.editing) finish()
                                        function finish() { task.editing = false; Todo.edit(task.index, text); text = Qt.binding(() => task.text); list.forceActiveFocus(); }
                                        Keys.onReturnPressed: finish()
                                        Keys.onEnterPressed: finish()
                                        Keys.onEscapePressed: e => { text = Qt.binding(() => task.text); task.editing = false; list.forceActiveFocus(); e.accepted = true; }
                                        MouseArea {
                                            anchors.fill: parent
                                            enabled: !task.editing
                                            cursorShape: Qt.IBeamCursor
                                            onClicked: { list.currentIndex = task.index; task.startEdit(); }
                                        }
                                        // A line drawn across, when done
                                        Rectangle {
                                            anchors.verticalCenter: parent.verticalCenter
                                            height: 1.5; radius: 1
                                            color: Theme.subtext
                                            width: task.done ? Math.min(field.contentWidth, field.width) : 0
                                            Behavior on width { NumberAnimation { duration: Theme.dur(260); easing.type: Easing.OutCubic } }
                                        }
                                    }
                                    // How old it is, or the delete button when pointed at
                                    Item {
                                        id: side
                                        anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                                        width: 32; height: 32
                                        Label {
                                            anchors.centerIn: parent
                                            visible: !hover.hovered && !task.done
                                            text: {
                                                const m = (Date.now() - task.added) / 60000;
                                                return m < 60 ? "" : m < 1440 ? Math.floor(m / 60) + "h" : Math.floor(m / 1440) + "d";
                                            }
                                            color: Theme.subtext; opacity: 0.7; font.pixelSize: Theme.fs - 2
                                        }
                                        Button {
                                            anchors.fill: parent
                                            visible: hover.hovered
                                            icon: "close"; tint: Theme.error
                                            tip: "Delete"
                                            onClicked: Todo.remove(task.index)
                                        }
                                    }
                                }
                            }
                            // Nothing yet
                            Column {
                                anchors.centerIn: parent
                                visible: Todo.tasks.count === 0
                                spacing: 6
                                Icon { anchors.horizontalCenter: parent.horizontalCenter; text: "task_alt"; size: 38; color: Theme.subtext; opacity: 0.5 }
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Nothing to do"; color: Theme.subtext }
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Type above and press Enter"; color: Theme.subtext; opacity: 0.6; font.pixelSize: Theme.fs - 2 }
                            }
                        }
                    }
                }
            }

            // ---- The handle: drag to give the list or the notes more room
            Item {
                id: handle
                Layout.fillWidth: true
                implicitHeight: 22
                Rectangle {
                    anchors.centerIn: parent
                    width: drag.containsMouse || drag.pressed ? 56 : 36; height: 4; radius: 2
                    color: drag.pressed ? Theme.accent : drag.containsMouse ? Theme.subtext : Qt.alpha(Theme.subtext, 0.4)
                    Behavior on width { NumberAnimation { duration: Theme.dur(200); easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: Theme.dur(150) } }
                }
                MouseArea {
                    id: drag
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.SizeVerCursor
                    onPositionChanged: m => { if (pressed) Todo.setSplit(mapToItem(notesColumn, 0, m.y).y / notesColumn.room); }
                    onDoubleClicked: Todo.setSplit(0.45)
                }
            }

            // ---- Notes
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8
                RowLayout {
                    spacing: 8
                    Icon { text: "edit_note"; color: Theme.accent; size: Theme.fs + 8 }
                    Heading { Layout.fillWidth: true; text: "Notes" }
                    Label { text: Notes.saved ? "Saved" : "Saving…"; color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
                    Button { icon: "content_copy"; implicitWidth: 34; implicitHeight: 30; tip: "Copy"; onClicked: Quickshell.execDetached(["wl-copy", "--", Notes.text]) }
                    Button {
                        icon: notesColumn.armed ? "delete_forever" : "delete"
                        tint: Theme.error
                        implicitWidth: 34; implicitHeight: 30
                        tip: notesColumn.armed ? "Click again to delete the notes" : "Delete the notes"
                        onClicked: { if (notesColumn.armed) { Notes.set(""); editor.text = ""; } notesColumn.armed = !notesColumn.armed; }
                    }
                }
                Shaped {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radius
                    color: Theme.card
                    Flickable {
                        id: flick
                        anchors { fill: parent; margins: 14 }
                        contentHeight: editor.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        TextEdit {
                            id: editor
                            width: flick.width
                            text: Notes.text
                            wrapMode: TextEdit.Wrap
                            color: Theme.text
                            selectionColor: Theme.accent
                            selectedTextColor: Theme.onAccent
                            font { family: Config.appearance.font; pixelSize: Theme.fs + 1 }
                            selectByMouse: true
                            onTextChanged: Notes.set(text)
                            onCursorRectangleChanged: {
                                if (cursorRectangle.y < flick.contentY) flick.contentY = cursorRectangle.y;
                                else if (cursorRectangle.y + cursorRectangle.height > flick.contentY + flick.height)
                                    flick.contentY = cursorRectangle.y + cursorRectangle.height - flick.height;
                            }
                            Label { visible: !parent.text; text: "Write anything. It's kept until you delete it."; color: Theme.subtext; font.pixelSize: Theme.fs + 1 }
                        }
                    }
                }
                Label { text: Notes.text.length + " characters  ·  " + Notes.text.split(/\s+/).filter(w => w).length + " words"; color: Theme.subtext; font.pixelSize: Theme.fs - 2 }
            }
        }
    }

    // ---- Focus timer
    Component {
        id: focusPage
        ColumnLayout {
            spacing: 18
            Heading { text: "Focus" }
            Item {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 230; implicitHeight: 230
                Ring { anchors.fill: parent; value: Focus.progress; smooth: false; thickness: 10; tint: Focus.paused ? Theme.subtext : Theme.accent }
                Column {
                    anchors.centerIn: parent
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: Focus.text; font { family: Theme.mono; pixelSize: 46; weight: Font.Light } }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Focus.running ? "focusing" : Focus.paused ? "paused" : Math.round(Focus.length / 60) + " minutes"
                        color: Theme.subtext
                        font { family: Theme.mono; letterSpacing: 3; pixelSize: Theme.fs - 2 }
                    }
                }
            }
            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10
                Button { icon: "remove"; base: Theme.card; implicitWidth: 46; implicitHeight: 46; onClicked: Focus.add(-5) }
                Button { icon: Focus.running ? "pause" : "play_arrow"; active: true; implicitWidth: 64; implicitHeight: 64; onClicked: Focus.toggle() }
                Button { icon: "restart_alt"; base: Theme.card; implicitWidth: 46; implicitHeight: 46; onClicked: Focus.reset() }
                Button { icon: "add"; base: Theme.card; implicitWidth: 46; implicitHeight: 46; onClicked: Focus.add(5) }
            }
            Flow {
                Layout.fillWidth: true
                Layout.leftMargin: 10
                spacing: 6
                Repeater {
                    model: [5, 15, 25, 45, 60, 90]
                    Button { required property int modelData; text: modelData + " min"; base: Theme.card; active: Math.round(Focus.length / 60) === modelData; onClicked: Focus.start(modelData) }
                }
            }
            Item { Layout.fillHeight: true }
            Label { Layout.fillWidth: true; text: "Super + Shift + T starts or pauses it from anywhere. A notification tells you when time is up."; color: Theme.subtext; wrapMode: Text.Wrap; font.pixelSize: Theme.fs - 2 }
        }
    }

    // ---- The computer
    Component {
        id: systemPage
        ColumnLayout {
            spacing: 12
            Component.onCompleted: { SysInfo.users++; SysInfo.topUsers++; }
            Component.onDestruction: { SysInfo.users--; SysInfo.topUsers--; }
            Column {
                Heading { text: SysInfo.host || "This computer" }
                Label { text: "Linux " + SysInfo.kernel + "  ·  up " + SysInfo.uptime; color: Theme.subtext; font.pixelSize: Theme.fs - 1 }
            }
            component Tile: Shaped {
                id: tile
                property string title
                property real value
                property var history: []
                property string detail: Math.round(value * 100) + "%"
                property color tint: Theme.accent
                Layout.fillWidth: true
                implicitHeight: 96
                radius: Theme.radius
                color: Theme.card
                Graph { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 2 } height: 46; values: tile.history; tint: tile.tint; visible: tile.history.length > 1 }
                Ring { visible: tile.history.length < 2; anchors { right: parent.right; bottom: parent.bottom; margins: 12 } width: 40; height: 40; value: tile.value; tint: tile.tint; thickness: 4 }
                Column {
                    x: 14; y: 12
                    Label { text: tile.title; color: Theme.subtext; font.pixelSize: Theme.fs - 1 }
                    Label { text: tile.detail; font { pixelSize: Theme.fs + 8; weight: Font.DemiBold; family: Theme.mono } color: tile.tint }
                }
            }
            GridLayout {
                Layout.fillWidth: true
                columns: 2; columnSpacing: 10; rowSpacing: 10
                Tile { title: "Processor"; value: SysInfo.cpu; history: SysInfo.cpuHistory }
                Tile { title: "Memory"; value: SysInfo.ram; history: SysInfo.ramHistory; tint: Theme.secondary }
                Tile { title: "Temperature"; value: SysInfo.temp / 100; detail: SysInfo.temp ? Math.round(SysInfo.temp) + "°" : "—"; tint: SysInfo.temp > 80 ? Theme.error : Theme.accent }
                Tile { title: "Disk"; value: SysInfo.disk; tint: Theme.secondary }
            }
            InfoRow { Layout.fillWidth: true; icon: "download"; label: "Download"; value: SysInfo.speed(SysInfo.down) }
            InfoRow { Layout.fillWidth: true; icon: "upload"; label: "Upload"; value: SysInfo.speed(SysInfo.up); tint: Theme.secondary }
            Label { text: "Busiest programs"; font.weight: Font.DemiBold; topPadding: 4 }
            Repeater {
                model: SysInfo.top
                RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    Label { Layout.fillWidth: true; text: modelData.name }
                    Label { text: modelData.cpu.toFixed(1) + "%"; font.family: Theme.mono; color: Theme.accent; Layout.preferredWidth: 60; horizontalAlignment: Text.AlignRight }
                    Label { text: modelData.mem.toFixed(1) + "%"; font.family: Theme.mono; color: Theme.secondary; Layout.preferredWidth: 60; horizontalAlignment: Text.AlignRight }
                }
            }
            Item { Layout.fillHeight: true }
            Button { Layout.fillWidth: true; icon: "monitoring"; text: "Open the system monitor"; base: Theme.card; onClicked: { Panels.close(); Quickshell.execDetached(["sh", "-c", Config.apps.terminal + " -a btop btop"]); } }
        }
    }
}
