import QtQuick
import QtQuick.Layouts
import qs.shared

RecessedPanel {
    id: root

    Layout.alignment: Qt.AlignVCenter
    implicitWidth: 40
    implicitHeight: 46

    property bool hovered: false

    color: hovered ? Qt.lighter(Colors.bgAlt, 1.06) : Colors.bgAlt

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - 10
        spacing: 2

        Text {
            Layout.fillWidth: true
            text: "NOTI"
            horizontalAlignment: Text.AlignHCenter
            color: Colors.fg
            font.family: Typography.family
            font.pointSize: Typography.tiny
            font.bold: true
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Colors.border
        }

        Text {
            Layout.fillWidth: true
            text: NotificationState.dnd
                ? "DND"
                : NotificationState.unread > 99
                    ? "99+"
                    : NotificationState.unread
            horizontalAlignment: Text.AlignHCenter
            color: NotificationState.dnd
                ? Colors.secondHandColor
                : NotificationState.unread > 0
                    ? Colors.accentColor
                    : Colors.fg
            font.family: Typography.family
            font.pointSize: Typography.label
            font.bold: NotificationState.unread > 0 || NotificationState.dnd
        }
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
