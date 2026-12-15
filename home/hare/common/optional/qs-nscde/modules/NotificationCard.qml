import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.shared

Rectangle {
    id: root

    property var notification: null
    property string time: ""
    signal dismissed()

    readonly property bool critical: notification !== null
        && notification.urgency === NotificationUrgency.Critical
    readonly property string iconSource: {
        if (!notification || !notification.appIcon)
            return "";
        return notification.appIcon.startsWith("/")
            ? notification.appIcon
            : Quickshell.iconPath(notification.appIcon);
    }

    width: 340
    implicitHeight: cardContent.implicitHeight + 12
    height: implicitHeight
    color: Colors.panelRecess

    InnerBorder {
        anchors.fill: parent
    }

    Rectangle {
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
            margins: 2
        }
        width: root.critical ? 3 : 2
        color: root.critical ? Colors.secondHandColor : Colors.accentColor
    }

    ColumnLayout {
        id: cardContent

        anchors.fill: parent
        anchors.margins: 6
        anchors.leftMargin: 9
        spacing: 2

        RowLayout {
            Layout.fillWidth: true
            spacing: 5

            Image {
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                visible: root.iconSource !== ""
                source: root.iconSource
                sourceSize: Qt.size(16, 16)
                fillMode: Image.PreserveAspectFit
            }

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: root.notification?.appName ?? ""
                color: root.critical ? Colors.secondHandColor : Colors.panelLight
                font.family: Typography.family
                font.pointSize: Typography.small
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                visible: root.time !== ""
                text: root.time
                color: Colors.panelLight
                font.family: Typography.family
                font.pointSize: Typography.small
            }

            RecessedPanel {
                implicitWidth: 16
                implicitHeight: 16

                Text {
                    anchors.centerIn: parent
                    text: "X"
                    color: closeArea.containsMouse ? Colors.matchColor : Colors.textColor
                    font.family: Typography.family
                    font.pointSize: Typography.tiny
                    font.bold: true
                }

                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.dismissed()
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: root.notification?.summary ?? ""
            color: Colors.textColor
            font.family: Typography.family
            font.pointSize: Typography.label
            font.bold: true
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            visible: text !== ""
            text: root.notification?.body ?? ""
            color: Colors.textColor
            font.family: Typography.family
            font.pointSize: Typography.body
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            visible: (root.notification?.actions?.length ?? 0) > 0

            Repeater {
                model: root.notification?.actions ?? []

                delegate: RecessedPanel {
                    required property var modelData
                    raised: true

                    implicitWidth: actionText.implicitWidth + 10
                    implicitHeight: 18

                    Text {
                        id: actionText
                        anchors.centerIn: parent
                        text: modelData.text
                        color: Colors.textColor
                        font.family: Typography.family
                        font.pointSize: Typography.small
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: modelData.invoke()
                    }
                }
            }

            Item {
                Layout.fillWidth: true
            }
        }
    }
}
