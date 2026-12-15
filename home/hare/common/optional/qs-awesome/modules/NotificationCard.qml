import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.shared

Rectangle {
    id: root

    property var notification: null
    property string time: ""
    property int stackCount: 0
    property bool expanded: false
    property bool groupHeaderOnly: false
    property bool confirmingClear: false
    signal dismissed()
    signal closed()
    signal toggleExpanded()
    signal clearGroupRequested()

    readonly property bool critical: notification !== null
        && notification.urgency === NotificationUrgency.Critical
    readonly property string iconSource: {
        if (!notification || !notification.appIcon)
            return "";
        return notification.appIcon.startsWith("/")
            ? notification.appIcon
            : Quickshell.iconPath(notification.appIcon);
    }

    // Action QObjects must not be used as Repeater rows. Snapshot their text
    // and invoke the live action by index instead.
    readonly property var actionTexts: {
        const actions = notification ? notification.actions : null;
        const texts = [];
        if (actions) {
            for (let i = 0; i < actions.length; i++) {
                const action = actions[i];
                texts.push(action ? String(action.text ?? "") : "");
            }
        }
        return texts;
    }

    function invokeAction(index) {
        const actions = notification ? notification.actions : null;
        if (!actions || index < 0 || index >= actions.length)
            return;

        const action = actions[index];
        if (action && typeof action.invoke === "function")
            action.invoke();
    }

    width: 340
    implicitHeight: cardContent.implicitHeight + 12
    color: Colors.bgAlt
    border.width: 1
    border.color: Colors.border

    Rectangle {
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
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
                color: root.critical ? Colors.secondHandColor : Colors.fg
                font.family: Config.fontMono
                font.pointSize: Config.fontSize
                // font.bold: true
                elide: Text.ElideRight
            }

            Text {
                visible: root.time !== "" && !root.groupHeaderOnly
                text: root.time
                color: Colors.fg
                font.family: Config.fontMono
                font.pointSize: Config.fontSize
            }

            RecessedPanel {
                implicitWidth: 16
                implicitHeight: 16

                Text {
                    anchors.centerIn: parent
                    text: "X"
                    color: closeArea.containsMouse ? Colors.matchColor : Colors.fg
                    font.family: Config.fontMono
                    font.pointSize: Config.fontSize
                    font.bold: true
                }

                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.stackCount > 1)
                            root.confirmingClear = true;
                        else
                            root.closed();
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: !root.groupHeaderOnly
            text: root.notification?.summary ?? ""
            color: Colors.fg
            font.family: Config.fontMono
            font.pointSize: Config.fontSize
            font.bold: true
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            visible: !root.groupHeaderOnly && text !== ""
            text: root.notification?.body ?? ""
            color: Colors.fg
            font.family: Config.fontMono
            font.pointSize: Config.fontSize
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            visible: root.stackCount > 1
            text: (root.expanded ? "-" : "+") + root.stackCount + " notifications"
            color: Colors.mutedText
            font.family: Config.fontMono
            font.pointSize: Config.fontSize

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggleExpanded()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            visible: root.confirmingClear
            implicitHeight: 24
            color: Colors.bg
            border.width: 1
            border.color: Colors.border

            RowLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4

                Text {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: "Clear all " + root.stackCount + " notifications?"
                    color: Colors.fg
                    font.family: Config.fontMono
                    font.pointSize: Config.fontSize
                    elide: Text.ElideRight
                }

                Rectangle {
                    implicitWidth: yesText.implicitWidth + 10
                    implicitHeight: 16
                    color: yesArea.containsMouse ? Colors.accentColor : Colors.bg
                    border.width: 1
                    border.color: Colors.border

                    Text {
                        id: yesText
                        anchors.centerIn: parent
                        text: "YES"
                        color: yesArea.containsMouse ? Colors.bg : Colors.fg
                        font.family: Config.fontMono
                        font.pointSize: Config.fontSize
                        font.bold: true
                    }

                    MouseArea {
                        id: yesArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.confirmingClear = false;
                            root.clearGroupRequested();
                        }
                    }
                }

                Rectangle {
                    implicitWidth: noText.implicitWidth + 10
                    implicitHeight: 16
                    color: noArea.containsMouse ? Colors.accentColor : Colors.bg
                    border.width: 1
                    border.color: Colors.border

                    Text {
                        id: noText
                        anchors.centerIn: parent
                        text: "NO"
                        color: noArea.containsMouse ? Colors.bg : Colors.fg
                        font.family: Config.fontMono
                        font.pointSize: Config.fontSize
                        font.bold: true
                    }

                    MouseArea {
                        id: noArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.confirmingClear = false
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            visible: !root.groupHeaderOnly && root.actionTexts.length > 0

            Repeater {
                model: root.actionTexts

                delegate: RecessedPanel {
                    required property var modelData
                    required property int index
                    raised: true

                    implicitWidth: actionText.implicitWidth + 10
                    implicitHeight: 18

                    Text {
                        id: actionText
                        anchors.centerIn: parent
                        text: modelData
                        color: Colors.fg
                        font.family: Config.fontMono
                        font.pointSize: Config.fontSize
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.invokeAction(index)
                    }
                }
            }

            Item {
                Layout.fillWidth: true
            }
        }
    }
}
