import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.shared

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            implicitHeight: Common.barHeight

            anchors {
                // top: true
                bottom: true
                left: true
                right: true
            }

            color: Colors.bg

            RowLayout {
                anchors.fill: parent
                spacing: 0

                LeftSection {}

                CenterSection {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }

                RightSection {}
            }
        }
    }
}
