import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import qs.shared

Scope {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool available: sink !== null
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real volume: sink?.audio?.volume ?? 0.0
    readonly property real visualVolume: Math.max(0, Math.min(volume, 1))

    property bool shouldShowOsd: false

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    Connections {
        target: root.sink?.audio ?? null

        function onVolumeChanged() {
            root.shouldShowOsd = true;
            hideTimer.restart();
        }

        function onMutedChanged() {
            root.shouldShowOsd = true;
            hideTimer.restart();
        }
    }

    Timer {
        id: hideTimer
        interval: 1000
        onTriggered: root.shouldShowOsd = false
    }

    LazyLoader {
        active: root.shouldShowOsd

        PanelWindow {
            anchors.bottom: true
            margins.bottom: screen.height / 5
            exclusiveZone: 0

            implicitWidth: 240
            implicitHeight: 48
            color: "transparent"

            mask: Region {}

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

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    color: "transparent"
                    border.width: 1
                    border.color: Colors.panelRecess
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: "VOL"
                            color: Colors.panelLight
                            font.family: Typography.family
                            font.pointSize: Typography.heading
                            font.bold: true
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Text {
                            text: !root.available
                                ? "--"
                                : root.muted ? "MUTE" : Math.round(root.volume * 100) + "%"
                            color: root.muted ? Colors.secondHandColor : Colors.textColor
                            font.family: Typography.family
                            font.pointSize: Typography.heading
                            font.bold: root.muted
                        }
                    }

                    RecessedPanel {
                        Layout.fillWidth: true
                        height: 12

                        Rectangle {
                            anchors {
                                left: parent.left
                                top: parent.top
                                bottom: parent.bottom
                                margins: 3
                            }
                            width: Math.max(0, (parent.width - 6) * root.visualVolume)
                            color: root.muted ? Colors.secondHandColor : Colors.accentColor
                            opacity: root.muted ? 0.4 : 1.0

                            Behavior on width {
                                NumberAnimation {
                                    duration: 120
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
