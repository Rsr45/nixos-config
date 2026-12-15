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
                color: Colors.bg
                border.width: 1
                border.color: Colors.border

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: "VOL"
                            color: Colors.fg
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
                            color: root.muted ? Colors.secondHandColor : Colors.fg
                            font.family: Typography.family
                            font.pointSize: Typography.heading
                            font.bold: root.muted
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 12
                        color: Colors.bgDarker
                        border.width: 1
                        border.color: Colors.border

                        Rectangle {
                            anchors {
                                left: parent.left
                                top: parent.top
                                bottom: parent.bottom
                                margins: 2
                            }
                            width: Math.max(0, (parent.width - 4) * root.visualVolume)
                            color: root.muted ? Colors.secondHandColor : Colors.accentColor
                            opacity: root.muted ? 0.5 : 1.0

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
