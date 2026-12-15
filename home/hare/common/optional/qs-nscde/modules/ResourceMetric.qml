import QtQuick
import QtQuick.Layouts
import qs.shared

Item {
    id: root

    property string label: ""
    property string value: ""
    property string detail: ""
    property bool warn: false

    implicitWidth: metricRow.implicitWidth
    implicitHeight: metricRow.implicitHeight

    RowLayout {
        id: metricRow
        anchors.centerIn: parent
        spacing: 3

        Text {
            text: root.label
            color: Colors.panelLight
            font.family: Typography.family
            font.pointSize: Typography.label
            font.bold: true
        }

        Text {
            text: root.value
            color: root.warn ? Colors.secondHandColor : Colors.textColor
            font.family: Typography.family
            font.pointSize: Typography.label
            font.bold: root.warn
        }

        Text {
            text: root.detail
            visible: text !== ""
            color: Colors.accentColor
            font.family: Typography.family
            font.pointSize: Typography.label
        }
    }
}
