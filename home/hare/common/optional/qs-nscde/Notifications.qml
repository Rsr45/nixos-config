import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.modules
import qs.shared

// Quickshell's NotificationServer replaces dunst/mako. Only one process can own
// org.freedesktop.Notifications, so keep other notification daemons disabled.
Scope {
    id: notificationsRoot

    property var popups: []
    property var history: []
    property var notificationTimes: ({})
    property int timeTick: 0

    function handleNotification(notification) {
        notification.tracked = true;
        notificationTimes[notification.id] = Date.now();
        history = [notification]
            .concat(history.filter(item => item.id !== notification.id));

        if (notification.lastGeneration)
            return;

        if (!NotificationState.centerOpen)
            NotificationState.unread += 1;

        if (!NotificationState.dnd && !NotificationState.centerOpen) {
            popups = [notification]
                .concat(popups.filter(item => item.id !== notification.id))
                .slice(0, 5);
        }
    }

    function removePopup(notification) {
        popups = popups.filter(item => item !== notification);
    }

    function dismiss(notification) {
        removePopup(notification);
        history = history.filter(item => item !== notification);
        notification.dismiss();
    }

    function pruneHistory() {
        const tracked = server.trackedNotifications.values;
        history = history.filter(item => tracked.indexOf(item) >= 0);
    }

    function clearAll() {
        const items = server.trackedNotifications.values.slice();
        popups = [];
        history = [];
        for (let i = 0; i < items.length; i++)
            items[i].dismiss();
        NotificationState.unread = 0;
    }

    function timeFor(id) {
        notificationsRoot.timeTick;

        const timestamp = notificationTimes[id];
        if (!timestamp)
            return "";

        const seconds = Math.round((Date.now() - timestamp) / 1000);
        if (seconds < 60)
            return "now";

        const minutes = Math.round(seconds / 60);
        if (minutes < 60)
            return minutes + "m";

        const hours = Math.round(minutes / 60);
        if (hours < 24)
            return hours + "h";

        return Math.round(hours / 24) + "d";
    }

    NotificationServer {
        id: server

        keepOnReload: true
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        bodyHyperlinksSupported: false
        bodyImagesSupported: false
        actionsSupported: true
        actionIconsSupported: false
        imageSupported: false
        inlineReplySupported: false

        onNotification: notification => notificationsRoot.handleNotification(notification)
    }

    Connections {
        target: NotificationState

        function onCenterOpenChanged() {
            if (NotificationState.centerOpen)
                notificationsRoot.popups = [];
        }
    }

    Connections {
        target: server.trackedNotifications

        function onValuesChanged() {
            notificationsRoot.pruneHistory();
        }
    }

    Timer {
        interval: 30000
        repeat: true
        running: true
        onTriggered: notificationsRoot.timeTick += 1
    }

    // Popup notifications, styled like a small raised CDE window.
    LazyLoader {
        active: notificationsRoot.popups.length > 0

        PanelWindow {
            anchors.top: true
            anchors.right: true
            margins.top: 12
            margins.right: 12
            exclusiveZone: 0

            implicitWidth: 350
            implicitHeight: popupColumn.implicitHeight
            color: "transparent"

            Column {
                id: popupColumn
                width: parent.width
                spacing: 8

                Repeater {
                    model: notificationsRoot.popups

                    delegate: NotificationPopup {
                        required property var modelData

                        width: popupColumn.width
                        notification: modelData

                        // Active by default: every on-screen popup disappears
                        // after the 4 second timeout, ignoring libnotify's
                        // requested timeout. Comment this line out to honor
                        // libnotify's timeout instead.
                        overrideTimeout: true

                        onClosed: notificationsRoot.removePopup(modelData)
                        onDismissed: notificationsRoot.dismiss(modelData)
                    }
                }
            }
        }
    }

    // Notification center / history.
    LazyLoader {
        active: NotificationState.centerOpen

        PanelWindow {
            anchors.top: true
            anchors.right: true
            anchors.bottom: true
            margins.top: 12
            margins.right: 12
            margins.bottom: 12
            exclusiveZone: 0

            implicitWidth: 380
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

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        Layout.fillWidth: true
                        text: "NOTIFICATIONS"
                        color: Colors.panelLight
                        font.family: Typography.family
                        font.pointSize: Typography.heading
                        font.bold: true
                    }

                    RecessedPanel {
                        implicitWidth: 20
                        implicitHeight: 20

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
                            onClicked: NotificationState.centerOpen = false
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    RecessedPanel {
                        implicitWidth: 52
                        implicitHeight: 22

                        property color baseColor: NotificationState.dnd
                            ? Colors.panelDark
                            : Colors.panelRecess

                        color: dndArea.containsMouse ? Qt.lighter(baseColor, 1.06) : baseColor

                        Text {
                            anchors.centerIn: parent
                            text: "DND"
                            color: NotificationState.dnd ? Colors.secondHandColor : Colors.textColor
                            font.family: Typography.family
                            font.pointSize: Typography.body
                            font.bold: NotificationState.dnd
                        }

                        MouseArea {
                            id: dndArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: NotificationState.dnd = !NotificationState.dnd
                        }
                    }

                    RecessedPanel {
                        implicitWidth: 52
                        implicitHeight: 22
                        color: clearArea.containsMouse
                            ? Qt.lighter(Colors.panelRecess, 1.06)
                            : Colors.panelRecess

                        Text {
                            anchors.centerIn: parent
                            text: "CLEAR"
                            color: Colors.textColor
                            font.family: Typography.family
                            font.pointSize: Typography.body
                        }

                        MouseArea {
                            id: clearArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: notificationsRoot.clearAll()
                        }
                    }

                    Text {
                        visible: NotificationState.dnd
                        text: "DO NOT DISTURB"
                        color: Colors.secondHandColor
                        font.family: Typography.family
                        font.pointSize: Typography.small
                        font.bold: true
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: notificationsRoot.history.length + " ITEMS"
                        color: Colors.panelLight
                        font.family: Typography.family
                        font.pointSize: Typography.small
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

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Flickable {
                        id: historyFlick
                        anchors.fill: parent
                        contentWidth: width
                        contentHeight: historyColumn.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: historyColumn
                            width: historyFlick.width
                            spacing: 6

                            Repeater {
                                model: notificationsRoot.history

                                delegate: NotificationCard {
                                    required property var modelData

                                    width: historyColumn.width
                                    notification: modelData
                                    time: notificationsRoot.timeFor(modelData.id)

                                    onDismissed: notificationsRoot.dismiss(modelData)
                                }
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: notificationsRoot.history.length === 0
                        text: "NO NOTIFICATIONS"
                        color: Colors.panelLight
                        font.family: Typography.family
                        font.pointSize: Typography.label
                    }
                }
            }
        }
    }
}
