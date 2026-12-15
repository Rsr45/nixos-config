import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.shared

Rectangle {
    id: root

    property var notification: null
    signal closed()
    signal dismissed()

    // When true, popups always use popupTimeout instead of libnotify's
    // requested expireTimeout. Notifications.qml turns this on by default.
    property bool overrideTimeout: false
    property int popupTimeout: 4000

    readonly property bool critical: notification !== null
        && notification.urgency === NotificationUrgency.Critical
    readonly property string iconSource: {
        if (!notification || !notification.appIcon)
            return "";
        return notification.appIcon.startsWith("/")
            ? notification.appIcon
            : Quickshell.iconPath(notification.appIcon);
    }

    implicitWidth: 350
    implicitHeight: content.implicitHeight + 16
    height: implicitHeight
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

    Rectangle {
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
            margins: 4
        }
        width: root.critical ? 3 : 2
        color: root.critical ? Colors.secondHandColor : Colors.accentColor
    }

    ColumnLayout {
        id: content

        anchors.fill: parent
        anchors.margins: 8
        anchors.leftMargin: 12
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Image {
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
                visible: root.iconSource !== ""
                source: root.iconSource
                sourceSize: Qt.size(20, 20)
                fillMode: Image.PreserveAspectFit
            }

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: root.notification?.appName ?? ""
                color: root.critical ? Colors.secondHandColor : Colors.panelLight
                font.family: Typography.family
                font.pointSize: Typography.body
                font.bold: true
                elide: Text.ElideRight
            }

            RecessedPanel {
                implicitWidth: 18
                implicitHeight: 18

                Text {
                    anchors.centerIn: parent
                    text: "X"
                    color: closeArea.containsMouse ? Colors.matchColor : Colors.textColor
                    font.family: Typography.family
                    font.pointSize: Typography.small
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
            font.pointSize: Typography.heading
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
            font.pointSize: Typography.label
            wrapMode: Text.Wrap
            maximumLineCount: 4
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

                    implicitWidth: actionText.implicitWidth + 12
                    implicitHeight: 20

                    Text {
                        id: actionText
                        anchors.centerIn: parent
                        text: modelData.text
                        color: Colors.textColor
                        font.family: Typography.family
                        font.pointSize: Typography.body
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

    Timer {
        interval: root.overrideTimeout
            ? root.popupTimeout
            : (root.notification?.expireTimeout > 0
                ? root.notification.expireTimeout * 1000
                : root.popupTimeout)
        running: root.notification !== null
        onTriggered: root.closed()
    }
}
