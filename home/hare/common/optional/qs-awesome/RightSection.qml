import QtQuick
import QtQuick.Layouts
import qs.modules
import qs.shared

Rectangle {
    implicitWidth: content.implicitWidth
    color: "transparent"

    RowLayout {
        id: content
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right

        spacing: 0

        SysTray {}
        BarSeparator {}
        Weather {}
        BarSeparator {}
        Volume {}
        BarSeparator {}
        Mem {}
        BarSeparator {}
        Cpu {}
        BarSeparator {}
        Gpu {}
        BarSeparator {}
        Disk {}
        BarSeparator {}
        Namaz {}
        BarSeparator {}
        TimeDate {}
        NotificationBell {}
    }
}
