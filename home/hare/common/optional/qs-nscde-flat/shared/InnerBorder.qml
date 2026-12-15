import QtQuick
import qs.shared

Rectangle {
    id: root

    property color innerBorderColor: Colors.border
    property real thickness: 1
    property bool raised: false

    color: "transparent"
    border.width: Math.max(1, Math.round(thickness))
    border.color: innerBorderColor
}
