import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import qs.shared

Scope {
    id: root

    // Bind the pipewire node so its volume will be tracked
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    // Connections {
    //     target: Pipewire.defaultAudioSink?.audio
    //
    //     function onVolumeChanged() {
    //         root.shouldShowOsd = true;
    //         hideTimer.restart();
    //     }
    // }

    // Resolve to null until the default sink exists, so Connections does not
    // warn about an undefined target during startup.
    readonly property var audioSink: Pipewire.defaultAudioSink
        ? Pipewire.defaultAudioSink.audio
        : null

    Connections {
        // Old: target was undefined at startup and warned about every handler.
        // target: Pipewire.defaultAudioSink?.audio
        target: root.audioSink

        // PwNodeAudio exposes volumesChanged, not volumeChanged.
        // function onVolumeChanged() {
        //     root.shouldShowOsd = true;
        //     hideTimer.restart();
        // }

        function onVolumesChanged() {
            root.shouldShowOsd = true;
            hideTimer.restart();
        }

        function onMutedChanged() {
            root.shouldShowOsd = true;
            hideTimer.restart();
        }
    }

    property bool shouldShowOsd: false

    Timer {
        id: hideTimer
        interval: 1000
        onTriggered: root.shouldShowOsd = false
    }

    // The OSD window will be created and destroyed based on shouldShowOsd.
    // PanelWindow.visible could be set instead of using a loader, but using
    // a loader will reduce the memory overhead when the window isn't open.
    LazyLoader {
        active: root.shouldShowOsd

        PanelWindow {
            // Since the panel's screen is unset, it will be picked by the compositor
            // when the window is created. Most compositors pick the current active monitor.

            anchors.bottom: true
            margins.bottom: screen.height / 5
            exclusiveZone: 0

            implicitWidth: 400
            implicitHeight: 20
            color: "transparent"

            // An empty click mask prevents the window from blocking mouse events.
            mask: Region {}

            Rectangle {
                anchors.fill: parent
                radius: 0
                // color: "#80000000"
                // color: Colors.bgDarker
                // color: Qt.alpha(Colors.bg, 0.50)
                color: Colors.bg
                border.width: 2
                border.color: Colors.border

                RowLayout {
                    anchors {
                        fill: parent
                        leftMargin: 10
                        rightMargin: 10
                    }

                    // IconImage {
                    //     implicitSize: 30
                    //     source: Quickshell.iconPath("audio-volume-high-symbolic")
                    // }

                    Rectangle {
                        // Stretches to fill all left-over space
                        Layout.fillWidth: true

                        implicitHeight: 5
                        radius: 0
                        color: Colors.bgAlt

                        Rectangle {
                            anchors {
                                left: parent.left
                                top: parent.top
                                bottom: parent.bottom
                            }

                            color: Colors.accent

                            implicitWidth: parent.width * (Pipewire.defaultAudioSink?.audio.volume ?? 0)
                            // implicitWidth: Pipewire.defaultAudioSink?.audio.muted ? 0 : parent.width * (Pipewire.defaultAudioSink?.audio.volume ?? 0)
                            opacity: Pipewire.defaultAudioSink?.audio.muted ? 0.4 : 1.0

                            radius: parent.radius
                        }
                    }
                }
            }
        }
    }
}
