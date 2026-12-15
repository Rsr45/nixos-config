import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.shared

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData
            implicitHeight: 64

            anchors {
                bottom: true
                left: true
                right: true
            }

            margins {
                left: modelData.width * 0.25
                right: modelData.width * 0.25
            }

            color: "transparent"

            Rectangle {
                anchors.fill: parent
                color: Colors.bg
                border.width: 1
                border.color: Colors.border
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 0

                LeftSection {
                    Layout.fillHeight: true
                }

                CenterSection {
                    Layout.fillHeight: true
                }

                RightSection {
                    Layout.fillHeight: true
                }
            }
        }
    }
}
