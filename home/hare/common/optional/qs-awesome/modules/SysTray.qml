import QtQuick
import Quickshell
import Quickshell.Widgets
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import qs.shared

RowLayout {
    // id: root
    id: trayRoot

    spacing: 6

    TrayMenu {
        id: trayMenu
    }

    Repeater {
        model: SystemTray.items

        delegate: Rectangle {
            id: trayItem

            required property var modelData

            width: 18
            height: 18
            color: "transparent"

            Image {
                anchors.centerIn: parent
                width: 18
                height: 18

                source: modelData.icon ?? ""
                fillMode: Image.PreserveAspectFit
            }

            MouseArea {
                anchors.fill: parent

                // onClicked: modelData.activate()
                acceptedButtons: Qt.LeftButton | Qt.RightButton

                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        if (modelData.hasMenu) {
                            trayMenu.menuHandle = modelData.menu;
                            trayMenu.showAt(trayItem, 0, 0);
                        } else {
                            modelData.secondaryActivate();
                        }
                    } else {
                        modelData.activate();
                    }
                }
            }
        }
    }
}
