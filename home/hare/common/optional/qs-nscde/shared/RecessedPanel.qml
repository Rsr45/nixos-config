import QtQuick
import qs.shared

Rectangle {
    id: root

    property bool raised: false

    color: Colors.panelRecess

    InnerBorder {
        anchors.fill: parent
        raised: root.raised
    }
}
