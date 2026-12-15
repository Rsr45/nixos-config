import QtQuick
import QtQuick.Layouts
import qs.shared

Item {
    id: root

    clip: true

    property string label: ""
    property bool available: false
    property bool muted: false
    property real volume: 0

    readonly property real visualVolume: Math.max(0, Math.min(volume, 1))

    signal toggled()
    signal adjusted(real delta)

    implicitHeight: content.implicitHeight

    ColumnLayout {
        id: content
        anchors.fill: parent
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            spacing: 3

            Text {
                text: root.label
                color: Colors.panelLight
                font.family: Typography.family
                font.pointSize: Typography.label
                font.bold: true
            }

            Item {
                Layout.fillWidth: true
            }

            Text {
                text: !root.available ? "--" : (root.muted ? "MUTE" : Math.round(root.volume * 100) + "%")
                color: root.muted ? Colors.secondHandColor : Colors.textColor
                font.family: Typography.family
                font.pointSize: Typography.label
                font.bold: root.muted
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 6
            color: Colors.panelShadow
            clip: true

            Rectangle {
                anchors {
                    left: parent.left
                    top: parent.top
                    bottom: parent.bottom
                    margins: 1
                }
                width: Math.max(0, (parent.width - 2) * root.visualVolume)
                color: root.muted ? Colors.secondHandColor : Colors.accentColor
                opacity: root.muted ? 0.55 : 1.0

                Behavior on width {
                    NumberAnimation {
                        duration: 120
                        easing.type: Easing.OutCubic
                    }
                }
            }

            InnerBorder {
                anchors.fill: parent
                thickness: 1
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: root.toggled()

        onWheel: wheel => {
            const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            root.adjusted(delta);
            wheel.accepted = true;
        }
    }
}
