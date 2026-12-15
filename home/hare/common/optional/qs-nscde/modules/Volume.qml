import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.shared

RecessedPanel {
    id: root

    Layout.alignment: Qt.AlignVCenter
    implicitWidth: 80
    implicitHeight: 46

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property bool sinkAvailable: sink !== null
    readonly property bool sourceAvailable: source !== null
    property bool sinkMuted: sink?.audio?.muted ?? false
    property real sinkVolume: sink?.audio?.volume ?? 0.0
    property bool sourceMuted: source?.audio?.muted ?? false
    property real sourceVolume: source?.audio?.volume ?? 0.0

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - 12
        spacing: 1

        VolumeRow {
            Layout.fillWidth: true
            label: "VOL:"
            available: root.sinkAvailable
            muted: root.sinkMuted
            volume: root.sinkVolume

            onToggled: {
                if (root.sink?.audio)
                    root.sink.audio.muted = !root.sinkMuted;
            }

            onAdjusted: delta => {
                if (!root.sink?.audio || root.sinkMuted)
                    return;

                root.sink.audio.volume = Math.max(0, Math.min(1, root.sinkVolume + delta));
            }
        }

        Rectangle {
            Layout.fillWidth: true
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

        VolumeRow {
            Layout.fillWidth: true
            label: "MIC:"
            available: root.sourceAvailable
            muted: root.sourceMuted
            volume: root.sourceVolume

            onToggled: {
                if (root.source?.audio)
                    root.source.audio.muted = !root.sourceMuted;
            }

            onAdjusted: delta => {
                if (!root.source?.audio || root.sourceMuted)
                    return;

                root.source.audio.volume = Math.max(0, Math.min(1, root.sourceVolume + delta));
            }
        }
    }
}
