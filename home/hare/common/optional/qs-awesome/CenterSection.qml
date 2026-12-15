import QtQuick
import QtQuick.Layouts
import qs.modules

Rectangle {
    Layout.fillWidth: true
    Layout.fillHeight: true
    color: "transparent"

    TaskList {
        anchors.fill: parent
    }
}
