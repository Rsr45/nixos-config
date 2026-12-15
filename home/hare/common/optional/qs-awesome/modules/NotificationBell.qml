import QtQuick
import QtQuick.Layouts
import qs.shared

Rectangle {
    id: root

    property bool hovered: false

    implicitWidth: content.implicitWidth + 6
    implicitHeight: 20
    Layout.rightMargin: 4

    color: Colors.bg
    // color: hovered ? Qt.lighter(Colors.bg, 1.12) : Colors.bg

    RowLayout {
        id: content

        anchors.centerIn: parent
        spacing: 4

        // Notification state icon:
        //   󰂚 no unread notifications
        //   󱅫 unread notifications
        //   󰪓 Do Not Disturb, no unread notifications
        //   󰂠 Do Not Disturb with unread notifications
        Text {
            Layout.alignment: Qt.AlignVCenter
            text: NotificationState.dnd
                ? (NotificationState.unread > 0 ? "󰂠" : "󰪓")
                : (NotificationState.unread > 0 ? "󱅫" : "󰂚")
            font.family: Config.fontIcon
            font.pointSize: Config.fontSize
            color: Colors.fg
        }

        // Previous Windows 11-style notification state icons:
        //   bell outline / bell filled for normal mode, moon outline / moon
        //   filled for Do Not Disturb. The filled variant means unread
        //   notifications are present.
        /*
        FluentBellIcon {
            visible: !NotificationState.dnd
            Layout.alignment: Qt.AlignVCenter
            iconSize: 20
            filled: NotificationState.unread > 0
            // Keep both bell variants in the foreground color.
            color: Colors.fg
        }

        FluentMoonIcon {
            visible: NotificationState.dnd
            Layout.alignment: Qt.AlignVCenter
            iconSize: 20
            filled: NotificationState.unread > 0
            // The moon always uses the foreground color.
            color: Colors.fg
        }
        */

        // Disabled: the four-state icon now conveys notification/DND state.
        // Uncomment this block to restore the previous count/DND label.
        /*
        Rectangle {
            implicitWidth: 1
            implicitHeight: 12
            color: Colors.border
        }

        Text {
            text: NotificationState.dnd
                ? "DND"
                : NotificationState.unread > 99
                    ? "99+"
                    : NotificationState.unread

            color: NotificationState.dnd || NotificationState.unread > 0
                ? Colors.accentColor
                : Colors.fg

            font.family: Config.fontMono
            font.pointSize: Config.fontSize
            font.bold: NotificationState.dnd || NotificationState.unread > 0
        }
        */
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: NotificationState.centerOpen = !NotificationState.centerOpen
    }
}
