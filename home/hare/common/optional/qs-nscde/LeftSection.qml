import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import qs.modules
import qs.shared

RowLayout {
    Layout.fillHeight: true
    spacing: 8

    // Maze speaker grid:
    // SpeakerGrid {
    //     Layout.alignment: Qt.AlignVCenter
    // }

    // Dense horizontal line speaker grid:
    // SpeakerGridLines {
    //     Layout.alignment: Qt.AlignVCenter
    // }

    // RecessedPanel {
    //     id: logoButton
    //
    //     Layout.preferredWidth: 46
    //     Layout.preferredHeight: 56
    //     Layout.alignment: Qt.AlignVCenter
    //
    //     Image {
    //         id: nixLogo
    //         anchors.centerIn: parent
    //         width: 30
    //         height: 30
    //         source: "assets/nix-snowflake.svg"
    //         sourceSize: Qt.size(30, 30)
    //         fillMode: Image.PreserveAspectFit
    //     }
    //
    //     MultiEffect {
    //         anchors.fill: nixLogo
    //         source: nixLogo
    //         colorization: 1.0
    //         colorizationColor: Colors.logoColor
    //     }
    //
    //     MouseArea {
    //         anchors.fill: parent
    //         hoverEnabled: true
    //         cursorShape: Qt.PointingHandCursor
    //
    //         onClicked: Quickshell.execDetached(["rofi", "-show", "drun"])
    //     }
    // }

    Separator {
        Layout.alignment: Qt.AlignVCenter
    }

    Workspaces {
        Layout.alignment: Qt.AlignVCenter
    }

    Separator {
        Layout.alignment: Qt.AlignVCenter
    }

    SysTray {
        Layout.alignment: Qt.AlignVCenter
    }

    Separator {
        Layout.alignment: Qt.AlignVCenter
    }

    NetworkStatus {
        Layout.alignment: Qt.AlignVCenter
    }

    Separator {
        Layout.alignment: Qt.AlignVCenter
    }

    SystemMonitor {
        Layout.alignment: Qt.AlignVCenter
    }

    Volume {
        Layout.alignment: Qt.AlignVCenter
    }
}
