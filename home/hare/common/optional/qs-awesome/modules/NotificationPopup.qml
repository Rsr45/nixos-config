import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.shared

Rectangle {
    id: root

    property var notification: null
    signal closed()

    // When true, popups use the timeout for their urgency instead of
    // libnotify's requested expireTimeout. Notifications.qml turns this on by
    // default.
    property bool overrideTimeout: false

    // Urgency-based popup timeouts. Set criticalTimeout to 0 to keep critical
    // notifications on screen until they are dismissed.
    property int lowTimeout: 3000
    property int normalTimeout: 4000
    property int criticalTimeout: 1000

    readonly property int urgencyTimeout: {
        if (!notification)
            return normalTimeout;

        if (notification.urgency === NotificationUrgency.Low)
            return lowTimeout;

        if (notification.urgency === NotificationUrgency.Critical)
            return criticalTimeout;

        return normalTimeout;
    }

    readonly property int effectiveTimeout: overrideTimeout
        ? urgencyTimeout
        : (notification?.expireTimeout > 0
            ? notification.expireTimeout * 1000
            : urgencyTimeout)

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

    implicitWidth: 350
    implicitHeight: content.implicitHeight + 16
    color: Colors.bg
    border.width: 1
    border.color: Colors.border

    // Clicking anywhere on the popup dismisses the popup only; the
    // notification stays in the notification center history. Action buttons
    // sit above this and consume their own clicks.
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.closed()
    }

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
                color: root.critical ? Colors.secondHandColor : Colors.fg
                font.family: Config.fontMono
                font.pointSize: Config.fontSize
                font.bold: true
                elide: Text.ElideRight
            }
        }

        Text {
            Layout.fillWidth: true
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
            visible: text !== ""
            text: root.notification?.body ?? ""
            color: Colors.fg
            font.family: Config.fontMono
            font.pointSize: Config.fontSize
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            visible: root.actionTexts.length > 0

            Repeater {
                model: root.actionTexts

                delegate: RecessedPanel {
                    required property var modelData
                    required property int index

                    implicitWidth: actionText.implicitWidth + 12
                    implicitHeight: 20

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

    Timer {
        interval: root.effectiveTimeout
        running: root.notification !== null && root.effectiveTimeout > 0
        onTriggered: root.closed()
    }
}
