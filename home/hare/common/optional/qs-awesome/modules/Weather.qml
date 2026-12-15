import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import qs.shared

Rectangle {
    id: root

    Layout.alignment: Qt.AlignVCenter

    implicitHeight: 20
    implicitWidth: content.implicitWidth + 6

    radius: 0

    color: Colors.bg
    border.width: 0
    border.color: Colors.border

    property real temperature: 0
    property string icon: ""

    Process {
        id: weatherProcess

        running: true
        command: ["weather"]

        stdout: SplitParser {
            onRead: out => {
                try {
                    const data = JSON.parse(out)

                    const match = data.text.match(
                        /([\uE000-\uF8FF])\s*<span>(-?[\d.]+)°C<\/span>/
                    )

                    if (match) {
                        icon = match[1]
                        temperature = parseFloat(match[2])
                    }
                } catch (e) {
                    temperature = 0
                    icon = ""
                }
            }
        }
    }

    Timer {
        interval: 900000
        running: true
        repeat: true

        onTriggered: weatherProcess.running = true
    }

    RowLayout {
        id: content

        anchors.centerIn: parent
        spacing: 6

        Text {
            text: icon
            color: Colors.fg
            font.family: Config.fontIcon
            font.pointSize: Config.fontSize
        }

        Text {
            text: `${temperature}°C`
            color: Colors.fg
            font.family: Config.fontMono
            font.pointSize: Config.fontSize
        }
    }
}
