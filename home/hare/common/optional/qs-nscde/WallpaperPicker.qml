import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.modules
import qs.shared

Scope {
    id: pickerRoot

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property bool wayland: {
        const session = (Quickshell.env("XDG_SESSION_TYPE") || "").toLowerCase();
        return session === "wayland"
            || (Quickshell.env("WAYLAND_DISPLAY") || "").length > 0;
    }

    property var wallpapers: []
    property int index: 0
    property string currentWallpaper: ""
    property bool searchOpen: false
    property string searchQuery: ""

    readonly property string normalizedQuery: searchQuery.trim().toLowerCase()
    readonly property var visibleWallpapers: {
        if (normalizedQuery.length === 0)
            return wallpapers;

        return wallpapers.filter(path => path.split("/").pop().toLowerCase().includes(normalizedQuery));
    }
    readonly property int count: visibleWallpapers.length
    readonly property int safeIndex: count > 0
        ? Math.max(0, Math.min(index, count - 1))
        : 0
    readonly property string currentPath: count > 0 ? visibleWallpapers[safeIndex] : ""
    readonly property string previousPath: count > 0
        ? visibleWallpapers[(safeIndex - 1 + count) % count]
        : ""
    readonly property string nextPath: count > 0
        ? visibleWallpapers[(safeIndex + 1) % count]
        : ""

    onSearchQueryChanged: {
        if (searchQuery.length > 0)
            index = 0;
        else
            syncSelection();
    }

    function refresh() {
        searchOpen = false;
        searchQuery = "";
        listProcess.running = true;
        currentProcess.running = true;
    }

    function syncSelection() {
        if (count === 0) {
            index = 0;
            return;
        }

        const found = visibleWallpapers.indexOf(currentWallpaper);
        if (found >= 0)
            index = found;
        else if (index < 0 || index >= count)
            index = 0;
    }

    function openSearch() {
        searchOpen = true;
        searchQuery = "";
    }

    function closeSearch() {
        searchOpen = false;
        searchQuery = "";
    }

    function step(delta) {
        if (count > 0)
            index = (index + delta + count) % count;
    }

    function apply() {
        if (currentPath.length === 0)
            return;

        const path = currentPath;
        if (wayland)
            Quickshell.execDetached(["awww", "img", "-t", "none", path]);
        else
            Quickshell.execDetached(["feh", "--bg-fill", path]);

        Quickshell.execDetached(["ln", "-sf", path, home + "/.current_wallpaper"]);
        currentWallpaper = path;
        searchOpen = false;
        searchQuery = "";
        UiState.wallpaperPickerOpen = false;
    }

    function close() {
        searchOpen = false;
        searchQuery = "";
        UiState.wallpaperPickerOpen = false;
    }

    Connections {
        target: UiState

        function onWallpaperPickerOpenChanged() {
            if (UiState.wallpaperPickerOpen)
                pickerRoot.refresh();
        }
    }

    Process {
        id: listProcess

        command: ["sh", "-c", "find \"$HOME/Pictures/Wallpapers\" -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.bmp' -o -iname '*.gif' \\) -print | sort"]

        stdout: StdioCollector {
            onStreamFinished: {
                const list = text.split("\n")
                    .map(path => path.trim())
                    .filter(path => path.length > 0);

                pickerRoot.wallpapers = list;
                pickerRoot.syncSelection();
            }
        }
    }

    Process {
        id: currentProcess

        command: ["sh", "-c", "target=$(readlink -f \"$HOME/.current_wallpaper\" 2>/dev/null || true); [ -f \"$target\" ] || target=\"\"; if [ -z \"$target\" ] && [ -n \"$WAYLAND_DISPLAY\" ] && command -v awww >/dev/null 2>&1; then target=$(awww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | head -n 1); fi; printf '%s\\n' \"$target\""]

        stdout: StdioCollector {
            onStreamFinished: {
                pickerRoot.currentWallpaper = text.trim();
                pickerRoot.syncSelection();
            }
        }
    }

    IpcHandler {
        target: "wallpaper"

        function toggle() {
            if (UiState.wallpaperPickerOpen)
                pickerRoot.close();
            else
                UiState.wallpaperPickerOpen = true;
        }

        function open() {
            UiState.wallpaperPickerOpen = true;
        }

        function close() {
            pickerRoot.close();
        }

        function next() {
            pickerRoot.step(1);
        }

        function previous() {
            pickerRoot.step(-1);
        }

        function apply() {
            pickerRoot.apply();
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData

            screen: modelData
            visible: UiState.wallpaperPickerOpen
            anchors {
                top: true
                left: true
                right: true
            }
            margins.top: Math.round((modelData.height - pickerHeight) / 2)
            implicitHeight: pickerHeight
            exclusiveZone: -1
            color: "transparent"

            WlrLayershell.keyboardFocus: UiState.wallpaperPickerOpen
                ? WlrKeyboardFocus.Exclusive
                : WlrKeyboardFocus.None

            readonly property real pickerHeight: Math.round(modelData.height * 0.56)

            Rectangle {
                anchors.fill: parent
                color: Colors.panelDark
                focus: !pickerRoot.searchOpen

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Slash || event.text === "/") {
                        pickerRoot.openSearch();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Left) {
                        pickerRoot.step(-1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Right) {
                        pickerRoot.step(1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        pickerRoot.apply();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Escape) {
                        pickerRoot.close();
                        event.accepted = true;
                    }
                }

                // Raised outer bevel.
                Rectangle {
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    height: 2
                    color: Colors.panelLight
                }

                Rectangle {
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        left: parent.left
                    }
                    width: 2
                    color: Colors.panelLight
                }

                Rectangle {
                    anchors {
                        bottom: parent.bottom
                        left: parent.left
                        right: parent.right
                    }
                    height: 2
                    color: Colors.panelShadow
                }

                Rectangle {
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        right: parent.right
                    }
                    width: 2
                    color: Colors.panelShadow
                }

                // Recessed inner bevel.
                Rectangle {
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        margins: 4
                    }
                    height: 1
                    color: Colors.panelShadow
                }

                Rectangle {
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        left: parent.left
                        margins: 4
                    }
                    width: 1
                    color: Colors.panelShadow
                }

                Rectangle {
                    anchors {
                        bottom: parent.bottom
                        left: parent.left
                        right: parent.right
                        margins: 4
                    }
                    height: 1
                    color: Colors.panelLight
                }

                Rectangle {
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        right: parent.right
                        margins: 4
                    }
                    width: 1
                    color: Colors.panelLight
                }

                // Panoramic strip: 20% previous, 60% current, 20% next.
                Row {
                    id: stage

                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 0

                    WallpaperPreview {
                        width: stage.width * 0.2
                        height: stage.height
                        // Decode every slot at the current-preview size so a
                        // frame moved between slots reuses the same cache entry.
                        decodeWidth: Math.max(1, Math.round(stage.width * 0.6))
                        decodeHeight: Math.max(1, Math.round(stage.height))
                        path: UiState.wallpaperPickerOpen ? pickerRoot.previousPath : ""
                        highlightQuery: pickerRoot.normalizedQuery
                        showLabel: pickerRoot.searchOpen && pickerRoot.count > 0

                        onActivated: pickerRoot.step(-1)
                        onStepped: delta => pickerRoot.step(delta)
                    }

                    WallpaperPreview {
                        width: stage.width * 0.6
                        height: stage.height
                        decodeWidth: Math.max(1, Math.round(stage.width * 0.6))
                        decodeHeight: Math.max(1, Math.round(stage.height))
                        path: UiState.wallpaperPickerOpen ? pickerRoot.currentPath : ""
                        highlightQuery: pickerRoot.normalizedQuery
                        selected: true

                        onActivated: pickerRoot.apply()
                        onStepped: delta => pickerRoot.step(delta)
                    }

                    WallpaperPreview {
                        width: stage.width * 0.2
                        height: stage.height
                        decodeWidth: Math.max(1, Math.round(stage.width * 0.6))
                        decodeHeight: Math.max(1, Math.round(stage.height))
                        path: UiState.wallpaperPickerOpen ? pickerRoot.nextPath : ""
                        highlightQuery: pickerRoot.normalizedQuery
                        showLabel: pickerRoot.searchOpen && pickerRoot.count > 0

                        onActivated: pickerRoot.step(1)
                        onStepped: delta => pickerRoot.step(delta)
                    }
                }

                Rectangle {
                    visible: pickerRoot.count > 0
                    anchors {
                        left: parent.left
                        top: parent.top
                        margins: 12
                    }
                    height: 24
                    width: statusText.implicitWidth + 18
                    color: "#cc1d2021"
                    border.width: 1
                    border.color: Colors.panelRecess

                    Text {
                        id: statusText
                        anchors.centerIn: parent
                        text: pickerRoot.count > 0
                            ? (pickerRoot.normalizedQuery.length > 0 ? "MATCH " : "WALLPAPER ")
                                + (pickerRoot.safeIndex + 1) + " / " + pickerRoot.count
                            : ""
                        color: Colors.panelLight
                        font.family: Typography.family
                        font.pointSize: Typography.small
                        font.bold: true
                    }
                }

                Text {
                    visible: !pickerRoot.searchOpen
                    anchors {
                        top: parent.top
                        right: parent.right
                        topMargin: 16
                        rightMargin: 14
                    }
                    text: "/ SEARCH"
                    color: Colors.accentColor
                    font.family: Typography.family
                    font.pointSize: Typography.small
                    font.bold: true
                }

                RecessedPanel {
                    id: searchBar
                    visible: pickerRoot.searchOpen
                    anchors {
                        top: parent.top
                        horizontalCenter: parent.horizontalCenter
                        topMargin: 10
                    }
                    implicitWidth: 520
                    implicitHeight: 30
                    color: Colors.panelRecess

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        spacing: 8

                        Text {
                            text: "FIND:"
                            color: Colors.panelLight
                            font.family: Typography.family
                            font.pointSize: Typography.small
                            font.bold: true
                            Layout.alignment: Qt.AlignVCenter
                        }

                        TextInput {
                            id: searchField
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            focus: pickerRoot.searchOpen
                            text: pickerRoot.searchQuery
                            color: Colors.textColor
                            selectionColor: Colors.accentColor
                            selectedTextColor: Colors.panelShadow
                            font.family: Typography.family
                            font.pointSize: Typography.body
                            clip: true

                            onTextEdited: pickerRoot.searchQuery = text

                            Keys.onPressed: event => {
                                if (event.key === Qt.Key_Escape) {
                                    pickerRoot.closeSearch();
                                    event.accepted = true;
                                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                    pickerRoot.apply();
                                    event.accepted = true;
                                } else if (event.key === Qt.Key_Down) {
                                    pickerRoot.step(1);
                                    event.accepted = true;
                                } else if (event.key === Qt.Key_Up) {
                                    pickerRoot.step(-1);
                                    event.accepted = true;
                                }
                            }
                        }

                        Text {
                            text: pickerRoot.count + (pickerRoot.count === 1 ? " MATCH" : " MATCHES")
                            color: Colors.panelLight
                            font.family: Typography.family
                            font.pointSize: Typography.tiny
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: pickerRoot.count === 0
                    text: listProcess.running
                        ? "LOADING WALLPAPERS..."
                        : pickerRoot.normalizedQuery.length > 0
                            ? "NO MATCHES"
                            : "NO WALLPAPERS FOUND"
                    color: Colors.panelLight
                    font.family: Typography.family
                    font.pointSize: Typography.heading
                    font.bold: true
                }
            }
        }
    }
}
