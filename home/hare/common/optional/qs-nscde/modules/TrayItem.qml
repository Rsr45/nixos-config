import QtQuick
import Quickshell
import Quickshell.Widgets

Rectangle {
    id: root

    required property var modelData
    required property int index
    property int parity: 0

    visible: index % 2 === parity
    implicitWidth: 18
    implicitHeight: 18
    color: "transparent"

    Image {
        anchors.fill: parent
        source: root.modelData.icon ?? ""
        fillMode: Image.PreserveAspectFit
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                if (root.modelData.hasMenu) {
                    let windowPos = mapToItem(null, mouse.x, mouse.y);
                    root.modelData.display(root.QsWindow.window, Math.round(windowPos.x), Math.round(windowPos.y));
                } else {
                    root.modelData.secondaryActivate();
                }
            } else {
                root.modelData.activate();
            }
        }
    }
}
