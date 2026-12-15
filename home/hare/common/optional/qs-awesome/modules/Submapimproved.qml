import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.shared

Rectangle {
    id: root

    visible: submap !== "default"

    implicitHeight: 20
    implicitWidth: label.implicitWidth + 6

    color: Colors.bg
    border.width: 0
    border.color: Colors.border

    radius: 0

    property string submap: "default"

    // Initial value. After this one-shot request, Hyprland's `submap` event
    // keeps the value current, so no fast polling is needed.
    Process {
        id: submapProc

        running: true
        command: ["sh", "-c", "hyprctl submap"]
        environment: ({
                LANG: "C",
                LC_ALL: "C"
            })

        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim();
                if (value.length > 0)
                    root.submap = value;
            }
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name === "submap")
                root.submap = event.data.trim() || "default";
        }
    }

    // Low-frequency safety net in case the event socket was reconnected and an
    // event was missed. (The old Submap.qml polled every 200 ms.)
    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: submapProc.running = true
    }

    Text {
        id: label

        anchors.centerIn: parent

        text: root.submap.toUpperCase()

        font.family: Config.fontMono
        font.pointSize: Config.fontSize

        color: Colors.fg
    }
}
