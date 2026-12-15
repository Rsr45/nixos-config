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
        anchors.left: parent.left

        spacing: 0

        Workspaces {}
        Submapimproved {}
    }
}
