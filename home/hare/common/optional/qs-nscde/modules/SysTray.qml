import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import qs.shared

// RecessedPanel {
Rectangle {
    id: trayRoot
    Layout.alignment: Qt.AlignVCenter
    implicitWidth: Math.max(trayTopRow.implicitWidth, trayBottomRow.implicitWidth) + 16
    implicitHeight: 56
    visible: trayTopItems.count > 0
    color: "transparent"

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: 6
            rightMargin: 6
        }
        height: 2
        color: Colors.panelShadow

        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: 1
            color: Colors.panelLight
        }
    }

    RowLayout {
        id: trayTopRow

        anchors {
            top: parent.top
            topMargin: 4
            horizontalCenter: parent.horizontalCenter
        }
        spacing: 6

        Repeater {
            id: trayTopItems
            model: SystemTray.items
            delegate: TrayItem {
                parity: 0
            }
        }
    }

    RowLayout {
        id: trayBottomRow

        anchors {
            bottom: parent.bottom
            bottomMargin: 4
            horizontalCenter: parent.horizontalCenter
        }
        spacing: 6

        Repeater {
            model: SystemTray.items
            delegate: TrayItem {
                parity: 1
            }
        }
    }
}
