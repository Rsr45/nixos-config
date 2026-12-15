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

                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: Colors.panelTop
                    }
                    GradientStop {
                        position: 0.45
                        color: Colors.panelColor
                    }
                    GradientStop {
                        position: 1.0
                        color: Colors.panelBottom
                    }
                }
            }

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

            Rectangle {
                anchors.fill: parent
                anchors.margins: 4
                color: "transparent"
                border.width: 1
                border.color: Colors.panelRecess
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 4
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
