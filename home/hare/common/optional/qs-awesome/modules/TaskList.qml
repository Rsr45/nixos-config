import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.shared

Rectangle {
    id: root

    Layout.fillWidth: true
    Layout.fillHeight: true

    color: "transparent"
    clip: true

    property color focusedColor: Colors.accentColor
    property color unfocusedColor: Colors.bg
    property color focusedTextColor: Colors.bg
    property color unfocusedTextColor: Colors.fg

    // Bumped when the desktop entry database finishes loading so task icons
    // re-evaluate without materializing DesktopEntries.applications.values.
    property int desktopEntriesVersion: 0

    Connections {
        target: DesktopEntries

        function onApplicationsChanged() {
            root.desktopEntriesVersion += 1;
        }
    }

    // Hyprland's lastIpcObject is only refreshed when explicitly requested.
    // Old: polled every 500ms, which sent a Hyprland `j/clients` request twice
    // per second.
    // Timer {
    //     interval: 500
    //     running: true
    //     repeat: true
    //     onTriggered: Hyprland.refreshToplevels()
    // }

    // Refresh only when something that can change a task's indicators happens.
    Connections {
        target: Hyprland

        function onActiveToplevelChanged() {
            Hyprland.refreshToplevels();
        }

        function onRawEvent(event) {
            switch (event.name) {
            case "openwindow":
            case "closewindow":
            case "movewindow":
            case "windowtitle":
            case "fullscreen":
            case "changefloatingmode":
            case "pin":
            case "minimize":
            case "urgent":
            case "workspace":
            case "focusedmon":
                Hyprland.refreshToplevels();
                break;
            }
        }
    }

    // Safety net for events that do not emit an IPC event we listen to.
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: Hyprland.refreshToplevels()
    }

    readonly property var windows: Hyprland.focusedWorkspace
        ? Hyprland.focusedWorkspace.toplevels.values
        : []

    RowLayout {
        anchors.fill: parent
        spacing: 1

        Repeater {
            model: root.windows

            delegate: Rectangle {
                id: task

                required property var modelData

                readonly property var win: modelData
                readonly property var ipc: win.lastIpcObject

                readonly property bool focused: {
                    if (Hyprland.activeToplevel)
                        return win.address === Hyprland.activeToplevel.address;
                    // Newer Hyprland builds can expose activeToplevel as null even
                    // while a window is focused. focusHistoryID 0 is the most
                    // recently focused window, which is the focused window on the
                    // active workspace.
                    return ipc ? ipc.focusHistoryID === 0 : false;
                }
                readonly property string appClass: ipc && ipc["class"] ? ipc["class"] : (ipc && ipc.initialClass ? ipc.initialClass : "")
                readonly property string title: win.title ?? ""

                readonly property bool isMaximized: !!ipc && (
                    ipc.maximized === true
                    || ipc.maximized === 1
                    || ipc.fullscreen === true
                    || ipc.fullscreen === 1
                    || ipc.fullscreen === 2
                    || ipc.fullscreen === 3
                )
                readonly property bool isPinned: !!ipc && ipc.pinned === true
                readonly property bool isFloating: !!ipc && (ipc.floating === true || ipc.floating === 1)
                readonly property string stateText: (isMaximized ? "+" : "")
                    + (isPinned ? "^" : "")
                    + (isFloating ? "\u2708\uFE0E" : "")
                    + (win.urgent ? "!" : "")

                readonly property string iconName: {
                    // Old: materialized every desktop entry on each lookup.
                    // Touch the model so this binding is re-evaluated once the
                    // desktop entries have finished loading.
                    // const applications = DesktopEntries.applications.values;
                    // if (applications.length === 0)
                    //     return appClass;

                    // Depend on the load counter instead of the full entry list.
                    root.desktopEntriesVersion;

                    const entry = DesktopEntries.heuristicLookup(appClass);
                    if (entry && entry.icon)
                        return entry.icon;
                    return appClass;
                }
                readonly property string iconSource: iconName.length > 0
                    ? Quickshell.iconPath(iconName, true)
                    : ""

                Layout.fillWidth: true
                Layout.fillHeight: true
		Layout.rightMargin: 4
                Layout.minimumWidth: 24

                color: focused ? root.focusedColor : root.unfocusedColor

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    spacing: 4

                    Text {
                        visible: task.stateText.length > 0

                        Layout.alignment: Qt.AlignVCenter

                        text: task.stateText
                        color: task.focused ? root.focusedTextColor : root.unfocusedTextColor
                        font.family: Config.fontMono
                        font.pointSize: Config.fontSize
                        font.bold: true
                    }

                    Image {
                        visible: task.iconSource.length > 0
                        source: task.iconSource

                        Layout.preferredWidth: 14
                        Layout.preferredHeight: 14
                        Layout.alignment: Qt.AlignVCenter

                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter

                        text: task.title.length > 0
                            ? task.title
                            : (task.appClass.length > 0 ? task.appClass : "Window")

                        color: task.focused ? root.focusedTextColor : root.unfocusedTextColor
                        font.family: Config.fontMono
                        font.pointSize: Config.fontSize

                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        // Quickshell exposes the Hyprland address as bare hex
                        // (e.g. "5b1772267e90"), but dispatchers expect the
                        // "0x" prefix (e.g. "address:0x5b1772267e90").
                        const address = task.win.address.startsWith("0x")
                            ? task.win.address
                            : `0x${task.win.address}`;
                        Hyprland.dispatch(`hl.dsp.focus({ window = "address:${address}" })`);
                    }
                }
            }
        }
    }
}
