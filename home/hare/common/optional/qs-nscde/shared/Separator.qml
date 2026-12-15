import QtQuick
import qs.shared

Rectangle {
    id: root

    implicitWidth: 2
    implicitHeight: 40
    color: Colors.panelShadow

    Rectangle {
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
        }
        width: 1
        color: Colors.panelLight
    }
}
